import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

final mapControllerProvider = StateProvider<GoogleMapController?>((ref) => null);

final currentLocationProvider = StateProvider<LatLng?>((ref) => null);

final mapRadiusProvider = StateProvider<double>((ref) => 5000); // meters

final selectedMarkerIdProvider = StateProvider<String?>((ref) => null);

final mapCameraPositionProvider = StateProvider<CameraPosition>((ref) {
  final currentLocation = ref.watch(currentLocationProvider);
  return CameraPosition(
    target: currentLocation ?? const LatLng(48.2082, 16.3738), // Default: Vienna
    zoom: 14,
  );
});

class MapState {
  final LatLng? currentLocation;
  final double radius;
  final bool isLoadingLocation;
  final String? error;

  const MapState({
    this.currentLocation,
    this.radius = 5000,
    this.isLoadingLocation = false,
    this.error,
  });

  MapState copyWith({
    LatLng? currentLocation,
    double? radius,
    bool? isLoadingLocation,
    String? error,
  }) {
    return MapState(
      currentLocation: currentLocation ?? this.currentLocation,
      radius: radius ?? this.radius,
      isLoadingLocation: isLoadingLocation ?? this.isLoadingLocation,
      error: error,
    );
  }
}

final mapStateProvider = StateNotifierProvider<MapStateNotifier, MapState>((ref) {
  return MapStateNotifier();
});

class MapStateNotifier extends StateNotifier<MapState> {
  MapStateNotifier() : super(const MapState());

  void setCurrentLocation(LatLng location) {
    state = state.copyWith(currentLocation: location, isLoadingLocation: false);
  }

  void setRadius(double radius) {
    state = state.copyWith(radius: radius);
  }

  void setLoadingLocation(bool isLoading) {
    state = state.copyWith(isLoadingLocation: isLoading);
  }

  void setError(String? error) {
    state = state.copyWith(error: error);
  }
}
