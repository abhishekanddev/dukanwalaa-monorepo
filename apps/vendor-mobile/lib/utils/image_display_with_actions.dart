import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'custom_image_widgets.dart'; // Ensure this imports your `loadNetworkImage` function.

class ImageDisplayWithActions extends StatelessWidget {
  final String imageUrl;
  final double? height;
  final double? width;
  final BoxFit boxFit;
  final void Function(String imageUrl)? onDelete;
  final void Function(String imageUrl)? onEdit;

  const ImageDisplayWithActions({
    super.key,
    required this.imageUrl,
    this.height,
    this.width,
    this.boxFit = BoxFit.cover,
    this.onDelete,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showImagePreview(context, imageUrl),
      child: Stack(
        children: [
          // Display the network image
          loadNetworkImage(
            url: imageUrl,
            width: width,
            height: height,
            boxFit: boxFit,
          ),
          // Action buttons
          Positioned(
            top: 8,
            right: 8,
            child: Column(
              children: [
                if (onEdit != null)
                  _buildActionButton(
                    size: width != null ? (width! * .1) : 3.w,
                    icon: Icons.edit,
                    color: Colors.blue,
                    onPressed: () => onEdit!(imageUrl), // Pass the imageUrl to onEdit
                  ),
                const SizedBox(height: 8),
                if (onDelete != null)
                  _buildActionButton(
                    size: width != null ? (width! * .1) : 3.w,
                    icon: Icons.delete,
                    color: Colors.red,
                    onPressed: () => onDelete!(imageUrl), // Pass the imageUrl to onDelete
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    required double size,
  }) {
    return GestureDetector(
      onTap: onPressed,
      child: CircleAvatar(
        backgroundColor: color.withOpacity(0.8),
        radius: size,
        child: Icon(
          icon,
          size: size,
          color: Colors.white,
        ),
      ),
    );
  }

  void _showImagePreview(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: GestureDetector(
            onTap: () => Navigator.of(context).pop(), // Close on tap
            child: InteractiveViewer(
              child: loadNetworkImage(
                url: imageUrl,
                boxFit: BoxFit.contain,
              ),
            ),
          ),
        );
      },
    );
  }
}
