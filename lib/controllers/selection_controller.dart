import 'package:flutter/material.dart';
import '../widgets/generic_selection_dialog.dart';
import '../services/expertise_service.dart';

enum SelectionType {
  skills,
  interests,
}

class SelectionController {
  static List<String>? _cachedItems;

  // Static method to show selection dialog
  static Future<List<String>?> showSelectionDialog({
    required BuildContext context,
    required SelectionType type,
    required List<String> selectedItems,
    String? customTitle,
  }) async {
    final title = customTitle ?? _getDefaultTitle(type);

    // Fetch expertise from API only if cache is empty
    _cachedItems ??= await ExpertiseService.instance.getExpertiseWithFallback();

    if (!context.mounted) return null;

    return await showDialog<List<String>>(
      context: context,
      builder: (context) => GenericSelectionDialog(
        title: title,
        predefinedItems: _cachedItems!,
        selectedItems: selectedItems,
      ),
    );
  }

  // Static method to handle selection with callback
  static Future<void> handleSelection({
    required BuildContext context,
    required SelectionType type,
    required String currentSelection,
    required Function(String) onSelectionChanged,
    String? customTitle,
  }) async {
    // Convert string to list
    List<String> currentItems = currentSelection.isEmpty
        ? []
        : currentSelection
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();

    // Show dialog
    final selectedItems = await showSelectionDialog(
      context: context,
      type: type,
      selectedItems: currentItems,
      customTitle: customTitle,
    );

    // If user made a selection, call the callback
    if (selectedItems != null) {
      final newSelection = selectedItems.join(',');
      onSelectionChanged(newSelection);
    }
  }

  // Static method to get selected items as a list
  static List<String> getSelectedList(String selectionString) {
    if (selectionString.isEmpty) return [];
    return selectionString
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  // Static method to convert list back to string
  static String getSelectionString(List<String> items) {
    return items.join(',');
  }

  // Helper methods
  static String _getDefaultTitle(SelectionType type) {
    switch (type) {
      case SelectionType.skills:
        return 'Select Skills';
      case SelectionType.interests:
        return 'Select Interests';
    }
  }

  // Static method to get predefined options for a type
  static Future<List<String>> getPredefinedOptions(SelectionType type) async {
    // Fetch from API for all types, using cache if available
    _cachedItems ??= await ExpertiseService.instance.getExpertiseWithFallback();
    return _cachedItems!;
  }
}
