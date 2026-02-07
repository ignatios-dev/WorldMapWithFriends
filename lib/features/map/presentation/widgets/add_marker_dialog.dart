import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../data/models/marker_type.dart';
import '../../providers/markers_provider.dart';

class AddMarkerDialog extends ConsumerStatefulWidget {
  final LatLng location;

  const AddMarkerDialog({super.key, required this.location});

  @override
  ConsumerState<AddMarkerDialog> createState() => _AddMarkerDialogState();
}

class _AddMarkerDialogState extends ConsumerState<AddMarkerDialog> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  MarkerType _selectedType = MarkerType.visited;
  int? _rating;
  bool _isCreating = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _handleCreate() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isCreating = true);

    try {
      await ref.read(markerControllerProvider.notifier).createMarker(
            latitude: widget.location.latitude,
            longitude: widget.location.longitude,
            title: _titleController.text.trim(),
            description: _descriptionController.text.trim(),
            type: _selectedType,
            rating: _rating,
          );

      if (mounted) {
        Navigator.pop(context, true);
        context.showSnackBar(AppStrings.markerAdded);
      }
    } catch (e) {
      if (mounted) {
        context.showSnackBar(e.toString(), isError: true);
      }
    } finally {
      if (mounted) {
        setState(() => _isCreating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.add_location_alt,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppStrings.addMarker,
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        Text(
                          '${widget.location.latitude.toStringAsFixed(4)}, ${widget.location.longitude.toStringAsFixed(4)}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: AppColors.textSecondary,
                              ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Marker type selection
              Text(
                'Marker Type',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w500,
                    ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: MarkerType.values
                    .where((type) => type != MarkerType.custom)
                    .map((type) {
                  final isSelected = _selectedType == type;
                  return ChoiceChip(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          type.icon,
                          size: 18,
                          color: isSelected ? Colors.white : type.color,
                        ),
                        const SizedBox(width: 4),
                        Text(type.displayName),
                      ],
                    ),
                    selected: isSelected,
                    selectedColor: type.color,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() => _selectedType = type);
                      }
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Title field
              AppTextField(
                controller: _titleController,
                label: AppStrings.markerTitle,
                hint: 'e.g., Amazing Coffee Shop',
                prefixIcon: Icons.title,
                validator: Validators.markerTitle,
                enabled: !_isCreating,
              ),
              const SizedBox(height: 16),

              // Description field
              AppTextField(
                controller: _descriptionController,
                label: AppStrings.markerDescription,
                hint: 'Tell us about this place...',
                prefixIcon: Icons.description,
                maxLines: 3,
                validator: Validators.markerDescription,
                enabled: !_isCreating,
              ),
              const SizedBox(height: 16),

              // Rating (only for visited)
              if (_selectedType == MarkerType.visited) ...[
                Text(
                  AppStrings.rating,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final rating = index + 1;
                    final isSelected = _rating != null && rating <= _rating!;
                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          _rating = _rating == rating ? null : rating;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(
                          isSelected ? Icons.star : Icons.star_border,
                          size: 36,
                          color: isSelected
                              ? AppColors.accent
                              : AppColors.textSecondary,
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 16),
              ],

              // Actions
              Row(
                children: [
                  Expanded(
                    child: AppButton(
                      onPressed: () => Navigator.pop(context),
                      label: AppStrings.cancel,
                      variant: AppButtonVariant.outlined,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: AppButton(
                      onPressed: _handleCreate,
                      label: AppStrings.save,
                      isLoading: _isCreating,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
