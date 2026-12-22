import 'dart:io';
import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:lottie/lottie.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:cached_network_image/cached_network_image.dart';

Widget loadSvgAsset({fileName, width, height, subFolder}) {
  return SvgPicture.asset(
    getAssetFile(name: fileName, subFolder: subFolder),
    height: height ?? 20.h,
    width: width ?? 20.w,
  );
}

Widget loadPngAsset({fileName, width, height}) {
  return Image.asset(
    getAssetFile(name: fileName, type: 'png'),
    height: height ?? 20.h,
    width: width ?? 20.w,
  );
}

Widget loadSvgAssetTint({file, tintColor = MyColor.black}) {
  return SvgPicture.asset(
    file,
    colorFilter: ColorFilter.mode(tintColor, BlendMode.srcIn),
  );
}

Widget _buildSkeletonLoader({required double width, required double height}) {
  return Container(
    height: height,
    width: width,
    decoration: BoxDecoration(
      color: Colors.grey[300],
      borderRadius: BorderRadius.circular(8),
    ),
    child: Stack(
      alignment: Alignment.center,
      children: [
        // Shimmer effect
        ShaderMask(
          blendMode: BlendMode.srcATop,
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: [
                Colors.grey[300]!,
                Colors.grey[100]!,
                Colors.grey[300]!,
              ],
              stops: const [0.0, 0.5, 1.0],
              begin: const Alignment(-1.0, -0.5),
              end: const Alignment(1.0, 0.5),
              tileMode: TileMode.mirror,
            ).createShader(bounds);
          },
          child: Container(
            color: Colors.white,
          ),
        ),
        // Placeholder SVG
        SvgPicture.asset(
          getAssetFile(name: 'ic_place_holder', type: 'svg'),
          fit: BoxFit.contain,
          height: height * 0.5,
          width: width * 0.5,
        ),
      ],
    ),
  );
}

Widget loadNetworkImage({
  required String url,
  BoxFit? boxFit,
  width,
  height,
}) {
  // Check if URL is empty or invalid
  if (url.isEmpty || url.startsWith('file:///')) {
    return Container(
      height: height,
      padding: EdgeInsets.all(2.w),
      width: width,
      child:  loadSvgAsset(fileName: 'ic_place_holder',
      ),
    );
  }

  return CachedNetworkImage(
    imageUrl: url,
    height: height,
    width: width,
    fit: boxFit,
    fadeInDuration: const Duration(milliseconds: 300),
    placeholder: (context, url) => _buildSkeletonLoader(
      width: width?.toDouble() ?? 100,
      height: height?.toDouble() ?? 100,
    ),
    errorWidget: (context, url, error) => SizedBox(
      height: height,
      width: width,
      child: const Icon(Icons.error),
    ),
    // Cache configuration
    memCacheWidth: 800, // Adjust based on your needs
    memCacheHeight: 800, // Adjust based on your needs
    maxWidthDiskCache: 1024, // Max width to cache on disk
    maxHeightDiskCache: 1024, // Max height to cache on disk
  );
}

Widget loadImageFromFile({
  required String filePath,
  BoxFit? boxFit,
  width,
  height,
}) {
  return FutureBuilder<bool>(
    future: File(filePath).exists(),
    builder: (context, snapshot) {
      if (snapshot.hasData && snapshot.data == true) {
        return Image.file(
          File(filePath),
          height: height,
          width: width,
          fit: boxFit,
          errorBuilder: (context, error, stackTrace) => SizedBox(
            height: height,
            width: width,
            child: const Icon(Icons.error),
          ),
        );
      }
      // Show skeleton loader with placeholder SVG while checking file
      return _buildSkeletonLoader(
        width: width?.toDouble() ?? 100,
        height: height?.toDouble() ?? 100,
      );
    },
  );
}

Widget loadLottieAsset(fileName, {double? width, double? height,repeat}) {
  return SizedBox(
      width: width,
      height: height,
      child: Lottie.asset(getAssetFile(name: fileName, type: 'json'),repeat: repeat));
}
