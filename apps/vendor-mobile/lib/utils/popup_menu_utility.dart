import 'package:flutter/material.dart';

class PopupMenuUtility {
  /// Creates a customizable PopupMenuButton.
  static Widget buildPopupMenuButton({
    required Function(String) onSelected, // Callback for menu selection
    required List<PopupMenuItem<String>> menuItems, // Menu items
    IconData? icon, // Optional icon for the button
    double? iconSize, // Icon size
    Color? iconColor, // Icon color
  }) {
    return PopupMenuButton<String>(
      icon: Icon(
        icon ?? Icons.more_vert, // Default icon if none is provided
        size: iconSize ?? 24.0, // Default size
        color: iconColor ?? Colors.black, // Default color
      ),
      onSelected: onSelected,
      itemBuilder: (BuildContext context) => menuItems,
    );
  }

  /// Predefined menu items for common usage.
  static List<PopupMenuItem<String>> defaultMenuItems = [
    const PopupMenuItem<String>(
      value: 'Delete',
      child: Text('Delete'),
    ),
    const PopupMenuItem<String>(
      value: 'Edit',
      child: Text('Edit'),
    ),
  ];

  static List<PopupMenuItem<String>> categoryMenuItems = [
    const PopupMenuItem<String>(
      value: 'Delete',
      child: Text('Delete'),
    ),
    const PopupMenuItem<String>(
      value: 'Edit',
      child: Text('Edit'),
    ),
  ];
}
