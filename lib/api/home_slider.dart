import 'package:deleivery_app/api/apiget.dart';
import 'package:deleivery_app/api/baseapi.dart'; // ApiException, kBaseUrl
import 'package:flutter/foundation.dart';

/// GET /consumer/home-slider?zone_id=..   (same zone ids as the restaurants)
class HomeSliderApi {
  HomeSliderApi._();

  /// Returns the banners for those zones. [] means "no banners".
  static Future<List<Map<String, dynamic>>> fetchAll({
    required List<int> zoneIds,
  }) async {
    if (zoneIds.isEmpty) return <Map<String, dynamic>>[];

    try {
      final body = await apiGet(
        '/consumer/home-slider',
        query: {'zone_id': zoneIds.join(',')}, // "3" or "1,2"
      );

      final list = _findList(body, 0);
      if (list == null) {
        debugPrint('HomeSliderApi: could not find a list in the response');
        return <Map<String, dynamic>>[];
      }

      final banners = list
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      if (kDebugMode) {
        debugPrint(
          'HomeSliderApi: zone_id=${zoneIds.join(',')} banners=${banners.length}',
        );
        if (banners.isNotEmpty) {
          debugPrint('HomeSliderApi: first item keys = ${banners.first.keys}');
        }
      }

      return banners;
    } on ApiException catch (e) {
      if (e.statusCode == 404) return <Map<String, dynamic>>[];
      rethrow;
    }
  }

  /// Finds the image link in one banner and makes it a full URL.
  static String imageOf(Map<String, dynamic> banner) {
    final raw =
        (banner['image'] ??
                banner['image_url'] ??
                banner['image_full_url'] ??
                banner['banner'] ??
                banner['banner_image'] ??
                banner['photo'] ??
                '')
            .toString();

    if (raw.isEmpty || raw.startsWith('http')) return raw;

    final origin = Uri.parse(kBaseUrl).origin;
    return raw.startsWith('/') ? '$origin$raw' : '$origin/$raw';
  }

  static List? _findList(dynamic node, int depth) {
    if (node is List) return node;
    if (node is Map && depth < 4) {
      for (final key in const [
        'banners',
        'sliders',
        'data',
        'list',
        'items',
        'results',
      ]) {
        if (node.containsKey(key)) {
          final found = _findList(node[key], depth + 1);
          if (found != null) return found;
        }
      }
    }
    return null;
  }
}
