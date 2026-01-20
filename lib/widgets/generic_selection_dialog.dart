import 'package:flutter/material.dart';
import '../constants/theme.dart';

class GenericSelectionDialog extends StatefulWidget {
  final String title;
  final List<String> predefinedItems;
  final List<String> selectedItems;

  const GenericSelectionDialog({
    Key? key,
    required this.title,
    required this.predefinedItems,
    required this.selectedItems,
  }) : super(key: key);

  @override
  State<GenericSelectionDialog> createState() => _GenericSelectionDialogState();
}

class _GenericSelectionDialogState extends State<GenericSelectionDialog> {
  late List<String> selectedTags;

  @override
  void initState() {
    super.initState();
    selectedTags = List.from(widget.selectedItems);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.card,
      surfaceTintColor: AppColors.card,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: AppColors.accent.withOpacity(0.3),
          width: 1,
        ),
      ),
      title: Text(
        widget.title,
        style: TextStyle(
          color: AppColors.text,
          fontWeight: FontWeight.w600,
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Predefined options
            if (widget.predefinedItems.isNotEmpty) ...[
              Text(
                'Choose from options:',
                style: TextStyle(
                  color: AppColors.description,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: widget.predefinedItems.map((tag) {
                  final selected = selectedTags.contains(tag);
                  return FilterChip(
                    label: Text(
                      tag,
                      style: TextStyle(
                        color: selected ? AppColors.card : AppColors.text,
                        fontSize: 13,
                      ),
                    ),
                    selected: selected,
                    selectedColor: AppColors.accent,
                    backgroundColor: AppColors.background,
                    checkmarkColor: AppColors.card,
                    onSelected: (val) {
                      setState(() {
                        if (val) {
                          if (!selectedTags.contains(tag))
                            selectedTags.add(tag);
                        } else {
                          selectedTags.remove(tag);
                        }
                      });
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: selected ? AppColors.accent : AppColors.border,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
            ] else
              Text(
                'No options available',
                style: TextStyle(color: AppColors.text),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.text,
          ),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(selectedTags),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accent,
            foregroundColor: AppColors.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: const Text('Done'),
        ),
      ],
    );
  }
}
