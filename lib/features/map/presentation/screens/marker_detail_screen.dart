import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../shared/widgets/error_widget.dart';
import '../../../../shared/widgets/loading_indicator.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../../lobby/providers/lobby_provider.dart';
import '../../data/models/marker_model.dart';
import '../../providers/markers_provider.dart';

class MarkerDetailScreen extends ConsumerStatefulWidget {
  final String markerId;

  const MarkerDetailScreen({super.key, required this.markerId});

  @override
  ConsumerState<MarkerDetailScreen> createState() => _MarkerDetailScreenState();
}

class _MarkerDetailScreenState extends ConsumerState<MarkerDetailScreen> {
  final _commentController = TextEditingController();
  bool _isSubmittingComment = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _handleAddComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    final currentLobby = ref.read(currentLobbyProvider).valueOrNull;
    if (currentLobby == null) return;

    setState(() => _isSubmittingComment = true);

    try {
      await ref.read(markerControllerProvider.notifier).addComment(
            lobbyId: currentLobby.id,
            markerId: widget.markerId,
            text: text,
          );
      _commentController.clear();
    } catch (e) {
      if (mounted) {
        context.showSnackBar(e.toString(), isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmittingComment = false);
      }
    }
  }

  Future<void> _handleDeleteMarker(MarkerModel marker) async {
    final confirmed = await context.showConfirmDialog(
      title: AppStrings.deleteMarker,
      message: 'Are you sure you want to delete this marker?',
      confirmText: 'Delete',
      isDestructive: true,
    );

    if (confirmed == true && mounted) {
      try {
        await ref
            .read(markerControllerProvider.notifier)
            .deleteMarker(marker.lobbyId, marker.id);
        if (mounted) {
          context.pop();
          context.showSnackBar(AppStrings.markerDeleted);
        }
      } catch (e) {
        if (mounted) {
          context.showSnackBar(e.toString(), isError: true);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentLobby = ref.watch(currentLobbyProvider).valueOrNull;
    final currentUser = ref.watch(currentUserProvider).valueOrNull;

    if (currentLobby == null) {
      return const Scaffold(
        body: Center(child: Text('No lobby selected')),
      );
    }

    final markerAsync = ref.watch(markerProvider((currentLobby.id, widget.markerId)));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Marker Details'),
        actions: [
          markerAsync.whenOrNull(
                data: (marker) {
                  if (marker == null) return null;
                  final isOwner = currentUser?.id == marker.createdBy;
                  final isAdmin = currentLobby.isAdmin(currentUser?.id ?? '');

                  if (!isOwner && !isAdmin) return null;

                  return IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => _handleDeleteMarker(marker),
                  );
                },
              ) ??
              const SizedBox.shrink(),
        ],
      ),
      body: markerAsync.when(
        data: (marker) {
          if (marker == null) {
            return const AppErrorWidget(
              message: 'Marker not found',
            );
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Photos gallery
                if (marker.photos.isNotEmpty)
                  SizedBox(
                    height: 250,
                    child: PageView.builder(
                      itemCount: marker.photos.length,
                      itemBuilder: (context, index) {
                        return CachedNetworkImage(
                          imageUrl: marker.photos[index],
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: AppColors.surfaceVariant,
                            child: const Center(
                              child: CircularProgressIndicator(),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: AppColors.surfaceVariant,
                            child: const Icon(Icons.error),
                          ),
                        );
                      },
                    ),
                  ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: marker.type.color.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(
                              marker.type.icon,
                              color: marker.type.color,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  marker.title,
                                  style: context.textTheme.headlineSmall?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Added by ${marker.createdByName}',
                                  style: context.textTheme.bodyMedium?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      // Rating
                      if (marker.rating != null) ...[
                        const SizedBox(height: 16),
                        Row(
                          children: List.generate(5, (index) {
                            return Icon(
                              index < marker.rating!
                                  ? Icons.star
                                  : Icons.star_border,
                              color: AppColors.accent,
                              size: 28,
                            );
                          }),
                        ),
                      ],

                      // Description
                      if (marker.description.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Text(
                          marker.description,
                          style: context.textTheme.bodyLarge,
                        ),
                      ],

                      // Location info
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.location_on,
                              color: AppColors.textSecondary,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '${marker.latitude.toStringAsFixed(6)}, ${marker.longitude.toStringAsFixed(6)}',
                                style: context.textTheme.bodyMedium?.copyWith(
                                  fontFamily: 'monospace',
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                      // Reactions
                      if (marker.reactions.isNotEmpty) ...[
                        const SizedBox(height: 20),
                        Text(
                          'Reactions',
                          style: context.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: _buildReactionChips(marker.reactions),
                        ),
                      ],

                      // Comments
                      const SizedBox(height: 24),
                      Text(
                        'Comments (${marker.comments.length})',
                        style: context.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Add comment
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _commentController,
                              decoration: InputDecoration(
                                hintText: 'Add a comment...',
                                filled: true,
                                fillColor: AppColors.surfaceVariant,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(24),
                                  borderSide: BorderSide.none,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton.filled(
                            onPressed:
                                _isSubmittingComment ? null : _handleAddComment,
                            icon: _isSubmittingComment
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.send),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Comments list
                      if (marker.comments.isEmpty)
                        Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              'No comments yet',
                              style: context.textTheme.bodyMedium?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                        )
                      else
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: marker.comments.length,
                          itemBuilder: (context, index) {
                            final comment = marker.comments[index];
                            return _CommentTile(comment: comment);
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
        loading: () => const Center(child: LoadingIndicator()),
        error: (error, _) => AppErrorWidget(
          message: error.toString(),
          onRetry: () =>
              ref.invalidate(markerProvider((currentLobby.id, widget.markerId))),
        ),
      ),
    );
  }

  List<Widget> _buildReactionChips(Map<String, String> reactions) {
    final reactionCounts = <String, int>{};
    for (final emoji in reactions.values) {
      reactionCounts[emoji] = (reactionCounts[emoji] ?? 0) + 1;
    }

    return reactionCounts.entries.map((entry) {
      return Chip(
        label: Text(
          '${entry.key} ${entry.value}',
          style: const TextStyle(fontSize: 16),
        ),
        backgroundColor: AppColors.surfaceVariant,
      );
    }).toList();
  }
}

class _CommentTile extends StatelessWidget {
  final MarkerComment comment;

  const _CommentTile({required this.comment});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: AppColors.primary.withValues(alpha: 0.1),
            child: Text(
              comment.userName.isNotEmpty
                  ? comment.userName[0].toUpperCase()
                  : '?',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      comment.userName,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      comment.createdAt.timeAgo,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textTertiary,
                          ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  comment.text,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
