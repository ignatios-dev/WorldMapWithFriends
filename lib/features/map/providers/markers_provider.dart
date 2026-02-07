import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/providers/auth_provider.dart';
import '../../lobby/providers/lobby_provider.dart';
import '../data/models/marker_model.dart';
import '../data/models/marker_type.dart';
import '../data/repositories/marker_repository.dart';

final markerRepositoryProvider = Provider<MarkerRepository>((ref) {
  return MarkerRepository();
});

final lobbyMarkersProvider = StreamProvider<List<MarkerModel>>((ref) {
  final currentLobby = ref.watch(currentLobbyProvider).valueOrNull;
  if (currentLobby == null) return Stream.value([]);

  final markerRepository = ref.watch(markerRepositoryProvider);
  return markerRepository.markersStream(currentLobby.id);
});

final markerProvider =
    StreamProvider.family<MarkerModel?, (String, String)>((ref, params) {
  final (lobbyId, markerId) = params;
  final markerRepository = ref.watch(markerRepositoryProvider);
  return markerRepository.markerStream(lobbyId, markerId);
});

final filteredMarkersProvider = Provider<List<MarkerModel>>((ref) {
  final markers = ref.watch(lobbyMarkersProvider).valueOrNull ?? [];
  final filter = ref.watch(markerFilterProvider);

  if (filter == null) return markers;

  return markers.where((marker) => marker.type == filter).toList();
});

final markerFilterProvider = StateProvider<MarkerType?>((ref) => null);

final markerControllerProvider =
    StateNotifierProvider<MarkerController, AsyncValue<void>>((ref) {
  return MarkerController(ref);
});

class MarkerController extends StateNotifier<AsyncValue<void>> {
  final Ref _ref;

  MarkerController(this._ref) : super(const AsyncValue.data(null));

  MarkerRepository get _markerRepository => _ref.read(markerRepositoryProvider);

  Future<MarkerModel> createMarker({
    required double latitude,
    required double longitude,
    required String title,
    String description = '',
    MarkerType type = MarkerType.visited,
    String? markerTypeId,
    int? rating,
    Map<String, dynamic>? customFields,
    String? placeId,
  }) async {
    final currentLobby = _ref.read(currentLobbyProvider).valueOrNull;
    final currentUser = _ref.read(currentUserProvider).valueOrNull;

    if (currentLobby == null) {
      throw Exception('No lobby selected');
    }
    if (currentUser == null) {
      throw Exception('User not logged in');
    }

    state = const AsyncValue.loading();

    try {
      final marker = await _markerRepository.createMarker(
        lobbyId: currentLobby.id,
        createdBy: currentUser.id,
        createdByName: currentUser.displayName,
        latitude: latitude,
        longitude: longitude,
        title: title,
        description: description,
        type: type.name,
        markerTypeId: markerTypeId,
        rating: rating,
        customFields: customFields,
        placeId: placeId,
      );

      state = const AsyncValue.data(null);
      return marker;
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> updateMarker(MarkerModel marker) async {
    state = const AsyncValue.loading();

    try {
      await _markerRepository.updateMarker(marker);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> deleteMarker(String lobbyId, String markerId) async {
    state = const AsyncValue.loading();

    try {
      await _markerRepository.deleteMarker(lobbyId, markerId);
      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  Future<void> addReaction({
    required String lobbyId,
    required String markerId,
    required String emoji,
  }) async {
    final currentUser = _ref.read(currentUserProvider).valueOrNull;
    if (currentUser == null) return;

    try {
      await _markerRepository.addReaction(
        lobbyId: lobbyId,
        markerId: markerId,
        odinguserId: currentUser.id,
        emoji: emoji,
      );
    } catch (e) {
      // Silently fail for reactions
    }
  }

  Future<void> removeReaction({
    required String lobbyId,
    required String markerId,
  }) async {
    final currentUser = _ref.read(currentUserProvider).valueOrNull;
    if (currentUser == null) return;

    try {
      await _markerRepository.removeReaction(
        lobbyId: lobbyId,
        markerId: markerId,
        odinguserId: currentUser.id,
      );
    } catch (e) {
      // Silently fail for reactions
    }
  }

  Future<void> addComment({
    required String lobbyId,
    required String markerId,
    required String text,
  }) async {
    final currentUser = _ref.read(currentUserProvider).valueOrNull;
    if (currentUser == null) return;

    state = const AsyncValue.loading();

    try {
      final comment = MarkerComment(
        userId: currentUser.id,
        userName: currentUser.displayName,
        text: text,
        createdAt: DateTime.now(),
      );

      await _markerRepository.addComment(
        lobbyId: lobbyId,
        markerId: markerId,
        comment: comment,
      );

      state = const AsyncValue.data(null);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
      rethrow;
    }
  }

  void clearError() {
    state = const AsyncValue.data(null);
  }
}
