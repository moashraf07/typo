import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

class SafeNetworkImage extends StatelessWidget {
  final String? imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget Function(BuildContext, String)? errorBuilder;
  final Widget Function(BuildContext, String, DownloadProgress)? progressIndicatorBuilder;

  const SafeNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.errorBuilder,
    this.progressIndicatorBuilder,
  });

  String _getFullImageUrl(String? url) {
    if (url == null || url.isEmpty) {
      debugPrint('SafeNetworkImage: URL is null or empty');
      return '';
    }
    if (url.startsWith('http')) {
      debugPrint('SafeNetworkImage: Using full URL: $url');
      return url;
    }
    
    // Remove any leading slashes
    final cleanUrl = url.startsWith('/') ? url.substring(1) : url;
    
    // Try different URL structures
    final List<String> possibleUrls = [
      'https://estates.arabcomputeresa.com/storage/$cleanUrl',
      'https://estates.arabcomputeresa.com/$cleanUrl',
      'https://estates.arabcomputeresa.com/public/storage/$cleanUrl',
      'https://estates.arabcomputeresa.com/api/storage/$cleanUrl'
    ];
    
    // Use the first URL structure for now, but log all attempts
    for (var possibleUrl in possibleUrls) {
      debugPrint('SafeNetworkImage: Trying URL structure: $possibleUrl');
    }
    
    final fullUrl = possibleUrls[0];
    debugPrint('SafeNetworkImage: Using URL: $fullUrl');
    return fullUrl;
  }

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return _buildPlaceholder(context);
    }

    final fullUrl = _getFullImageUrl(imageUrl);
    
    Widget image = CachedNetworkImage(
      imageUrl: fullUrl,
      width: width,
      height: height,
      fit: fit,
      errorWidget: (context, url, error) {
        debugPrint('SafeNetworkImage: Error loading image $url - Error: $error');
        return errorBuilder?.call(context, url) ?? _buildErrorWidget(context);
      },
      progressIndicatorBuilder: progressIndicatorBuilder ?? (context, url, progress) {
        return Center(
          child: CircularProgressIndicator(
            value: progress.progress,
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
          ),
        );
      },
    );

    if (borderRadius != null) {
      image = ClipRRect(
        borderRadius: borderRadius!,
        child: image,
      );
    }

    return image;
  }

  Widget _buildPlaceholder(BuildContext context) {
    Widget content = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.image_not_supported_outlined, size: 24, color: Colors.grey[400]),
        const SizedBox(height: 4),
        Text(
          'No image',
          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
        ),
      ],
    );

    if (borderRadius != null) {
      content = ClipRRect(
        borderRadius: borderRadius!,
        child: Container(
          width: width,
          height: height,
          color: Colors.grey[200],
          child: content,
        ),
      );
    }

    return content;
  }

  Widget _buildErrorWidget(BuildContext context) {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[200],
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.broken_image_outlined, size: 24, color: Colors.grey[400]),
          const SizedBox(height: 4),
          Text(
            'Failed to load',
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}