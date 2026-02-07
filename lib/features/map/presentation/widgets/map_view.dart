import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../data/models/marker_model.dart';
import '../../data/models/marker_type.dart';
import '../../providers/map_provider.dart';
import '../../providers/markers_provider.dart';

class MapView extends ConsumerStatefulWidget {
  final void Function(LatLng)? onTap;
  final void Function(LatLng)? onLongPress;
  final void Function(MarkerModel)? onMarkerTap;

  const MapView({
    super.key,
    this.onTap,
    this.onLongPress,
    this.onMarkerTap,
  });

  @override
  ConsumerState<MapView> createState() => _MapViewState();
}

class _MapViewState extends ConsumerState<MapView> {
  GoogleMapController? _mapController;

  @override
  Widget build(BuildContext context) {
    final mapState = ref.watch(mapStateProvider);
    final markers = ref.watch(filteredMarkersProvider);
    final selectedMarkerId = ref.watch(selectedMarkerIdProvider);

    return GoogleMap(
      initialCameraPosition: CameraPosition(
        target: mapState.currentLocation ?? const LatLng(48.2082, 16.3738),
        zoom: 14,
      ),
      onMapCreated: (controller) {
        _mapController = controller;
        ref.read(mapControllerProvider.notifier).state = controller;
      },
      onTap: widget.onTap,
      onLongPress: widget.onLongPress,
      myLocationEnabled: true,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      markers: _buildMarkers(markers, selectedMarkerId),
      circles: _buildRadiusCircle(mapState),
    );
  }

  Set<Marker> _buildMarkers(
    List<MarkerModel> markers,
    String? selectedMarkerId,
  ) {
    return markers.map((marker) {
      return Marker(
        markerId: MarkerId(marker.id),
        position: LatLng(marker.latitude, marker.longitude),
        icon: BitmapDescriptor.defaultMarkerWithHue(
          _getMarkerHue(marker.type),
        ),
        onTap: () {
          ref.read(selectedMarkerIdProvider.notifier).state = marker.id;
          widget.onMarkerTap?.call(marker);
        },
        infoWindow: InfoWindow(
          title: marker.title,
          snippet: marker.createdByName,
        ),
      );
    }).toSet();
  }

  double _getMarkerHue(MarkerType type) {
    switch (type) {
      case MarkerType.visited:
        return BitmapDescriptor.hueGreen;
      case MarkerType.request:
        return BitmapDescriptor.hueOrange;
      case MarkerType.custom:
        return BitmapDescriptor.hueViolet;
    }
  }

  Set<Circle> _buildRadiusCircle(MapState mapState) {
    if (mapState.currentLocation == null) return {};

    return {
      Circle(
        circleId: const CircleId('radius'),
        center: mapState.currentLocation!,
        radius: mapState.radius,
        fillColor: AppColors.primary.withValues(alpha: 0.1),
        strokeColor: AppColors.primary,
        strokeWidth: 2,
      ),
    };
  }

  void animateToLocation(LatLng location, {double? zoom}) {
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: location,
          zoom: zoom ?? 14,
        ),
      ),
    );
  }
}
