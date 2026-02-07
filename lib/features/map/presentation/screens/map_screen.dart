import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../../../lobby/providers/lobby_provider.dart';
import '../../data/models/marker_model.dart';
import '../../data/models/marker_type.dart';
import '../../providers/map_provider.dart';
import '../../providers/markers_provider.dart';
import '../widgets/add_marker_dialog.dart';
import '../widgets/map_view.dart';
import '../widgets/marker_bottom_sheet.dart';
import '../widgets/radius_slider.dart';

class MapScreen extends ConsumerStatefulWidget {
  const MapScreen({super.key});

  @override
  ConsumerState<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends ConsumerState<MapScreen> {
  bool _isLoadingLocation = false;

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLoadingLocation = true);

    try {
      // Check permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            context.showSnackBar('Location permission denied', isError: true);
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          context.showSnackBar(
            'Location permissions are permanently denied',
            isError: true,
          );
        }
        return;
      }

      // Get current position
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      ref.read(mapStateProvider.notifier).setCurrentLocation(
            LatLng(position.latitude, position.longitude),
          );

      // Animate camera to current location
      final controller = ref.read(mapControllerProvider);
      controller?.animateCamera(
        CameraUpdate.newCameraPosition(
          CameraPosition(
            target: LatLng(position.latitude, position.longitude),
            zoom: 14,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        context.showSnackBar('Failed to get location: $e', isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _isLoadingLocation = false);
      }
    }
  }

  void _handleLongPress(LatLng position) {
    showDialog(
      context: context,
      builder: (context) => AddMarkerDialog(location: position),
    );
  }

  void _handleMarkerTap(MarkerModel marker) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => MarkerBottomSheet(marker: marker),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentLobby = ref.watch(currentLobbyProvider);
    final markers = ref.watch(lobbyMarkersProvider);

    return Scaffold(
      body: currentLobby.when(
        data: (lobby) {
          if (lobby == null) {
            return EmptyStateWidget(
              title: 'No Lobby Selected',
              message: 'Join or create a lobby to start adding markers',
              icon: Icons.groups_outlined,
            );
          }

          return Stack(
            children: [
              // Map
              MapView(
                onLongPress: _handleLongPress,
                onMarkerTap: _handleMarkerTap,
              ),

              // Top bar with lobby info
              Positioned(
                top: context.padding.top + 8,
                left: 16,
                right: 16,
                child: Row(
                  children: [
                    // Lobby indicator
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.groups,
                            size: 20,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 8),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 150),
                            child: Text(
                              lobby.name,
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),

                    // Filter button
                    _buildFilterButton(context, ref),
                  ],
                ),
              ),

              // Radius slider
              Positioned(
                bottom: 100,
                left: 16,
                right: 16,
                child: const RadiusSlider(),
              ),

              // Location button
              Positioned(
                bottom: 220,
                right: 16,
                child: FloatingActionButton(
                  heroTag: 'location',
                  mini: true,
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                  onPressed: _isLoadingLocation ? null : _getCurrentLocation,
                  child: _isLoadingLocation
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.my_location),
                ),
              ),

              // Markers count indicator
              if (markers.hasValue)
                Positioned(
                  bottom: 220,
                  left: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.place,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${markers.value?.length ?? 0} markers',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w500,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
        loading: () => const Center(child: LoadingIndicator()),
        error: (error, _) => AppErrorWidget(
          message: error.toString(),
          onRetry: () => ref.invalidate(currentLobbyProvider),
        ),
      ),
      floatingActionButton: currentLobby.hasValue && currentLobby.value != null
          ? FloatingActionButton.extended(
              onPressed: () {
                final location = ref.read(mapStateProvider).currentLocation;
                if (location != null) {
                  showDialog(
                    context: context,
                    builder: (context) => AddMarkerDialog(location: location),
                  );
                } else {
                  context.showSnackBar(
                    'Enable location to add a marker here',
                    isError: true,
                  );
                }
              },
              icon: const Icon(Icons.add_location),
              label: const Text('Add Here'),
            )
          : null,
    );
  }

  Widget _buildFilterButton(BuildContext context, WidgetRef ref) {
    final currentFilter = ref.watch(markerFilterProvider);

    return PopupMenuButton<MarkerType?>(
      onSelected: (type) {
        ref.read(markerFilterProvider.notifier).state = type;
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: null,
          child: Row(
            children: [
              Icon(
                Icons.filter_alt_off,
                color: currentFilter == null ? AppColors.primary : null,
              ),
              const SizedBox(width: 8),
              Text(
                'All Markers',
                style: TextStyle(
                  fontWeight:
                      currentFilter == null ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(),
        ...MarkerType.values.map((type) {
          final isSelected = currentFilter == type;
          return PopupMenuItem(
            value: type,
            child: Row(
              children: [
                Icon(
                  type.icon,
                  color: isSelected ? type.color : null,
                ),
                const SizedBox(width: 8),
                Text(
                  type.displayName,
                  style: TextStyle(
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Icon(
          currentFilter != null ? Icons.filter_alt : Icons.filter_alt_outlined,
          color: currentFilter != null ? AppColors.primary : AppColors.textSecondary,
        ),
      ),
    );
  }
}
