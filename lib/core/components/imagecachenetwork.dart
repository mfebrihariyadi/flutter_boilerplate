import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:shimmer/shimmer.dart';

import 'skeleton.dart';

class ImageCacheNetwork extends StatelessWidget {
  final String url;
  final String? name;
  final BoxShape? shape;
  const ImageCacheNetwork({
    super.key,
    required this.url,
    this.shape,
    this.name,
  });

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      imageBuilder: (context, imageProvider) => Container(
        decoration: BoxDecoration(
          image: DecorationImage(image: imageProvider, fit: BoxFit.cover),
        ),
      ),
      errorWidget: (context, url, error) => errorWidget(),
      placeholder: (context, url) {
        return SizedBox(
          child: Shimmer.fromColors(
            baseColor: Colors.grey[200]!,
            highlightColor: Colors.grey[100]!,
            child: const Skeleton(),
          ),
        );
      },
      // cacheKey: url,
      cacheManager: CustomCacheManager.instance,
      alignment: Alignment.center,
    );
  }

  Widget errorWidget() {
    return Container(
      color: Colors.grey[200],
      child: const Center(
        child: Icon(Icons.error, color: Colors.white, size: 50.0),
      ),
    );
  }
}

class ImageCacheNetworkProvider {
  ImageCacheNetworkProvider._();

  /// Gambar jaringan ber-cache, atau [fallbackAsset] bila [url] kosong.
  static ImageProvider<Object> image({
    required String? url,
    required String fallbackAsset,
  }) {
    if (url == null || url.trim().isEmpty) {
      return AssetImage(fallbackAsset);
    }
    return CachedNetworkImageProvider(
      url,
      cacheManager: CustomCacheManager.instance,
    );
  }
}

class CustomCacheManager {
  static const key = 'appImageCache';

  // Repo dan file system default dipilih per platform (termasuk web).
  static final CacheManager instance = CacheManager(
    Config(key, stalePeriod: const Duration(days: 7), maxNrOfCacheObjects: 100),
  );
}
