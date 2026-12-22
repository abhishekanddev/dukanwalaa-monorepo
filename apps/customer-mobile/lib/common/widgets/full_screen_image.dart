import 'package:dukannwalaa/utility/custom_image_widgets.dart';
import 'package:flutter/material.dart';

class FullScreenImageView extends StatelessWidget {
  final String imageUrl;

  const FullScreenImageView({super.key, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: InteractiveViewer(
          panAxis: PanAxis.free,
          panEnabled: true,
          // Enable dragging
          scaleEnabled: true,
          // Enable pinch zoom
          minScale: .5,
          maxScale: 4.0,
          child: loadNetworkImage(url: imageUrl),
        ),
      ),
    );
  }
}
