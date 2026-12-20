import 'package:deleivery_app/api/apiget.dart';
import 'package:deleivery_app/api/baseapi.dart'; // ApiException
import 'package:flutter/foundation.dart';

class NearbyPage {
  final List<Map<String, dynamic>> items;
  final int? total;
  const NearbyPage(this.items, this.total);
}

/// GET /consumer/restaurants/nearby
///   required: zone_id, latitude, longitude
///   optional: page, limit (max 50), top_rated, veg, non_veg, discounted
class NearbyApi {
  NearbyApi._();

  static Future<NearbyPage> fetch({
    required List<int> zoneIds,
    required double lat,
    required double lng,
    int page = 1,
    int limit = 10,
    bool topRated = false,
    bool veg = false,
    bool nonVeg = false,
    bool discounted = false,
    String? name,
  }) async {
    final query = <String, String>{
      'zone_id': zoneIds.join(','),
      'latitude': '$lat',
      'longitude': '$lng',
      'page': '$page',
      'limit': '$limit',
      if (topRated) 'top_rated': '1',
      if (veg) 'veg': '1',
      if (nonVeg) 'non_veg': '1',
      if (discounted) 'discounted': '1',
      if (name != null && name.trim().isNotEmpty) 'name': name.trim(),
    };

    try {
      final body = await apiGet('/consumer/restaurants/nearby', query: query);

      final list = _findList(body, 0);
      final items = (list ?? const [])
          .whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList();

      final total = _readInt(body, const ['total_size', 'total']);

      if (kDebugMode) {
        debugPrint(
          'NearbyApi: page=$page got=${items.length} total=$total query=$query',
        );
      }
      return NearbyPage(items, total);
    } on ApiException catch (e) {
      if (e.statusCode == 404) return const NearbyPage([], 0);
      rethrow;
    }
  }

  static int? _readInt(dynamic body, List<String> keys) {
    if (body is! Map) return null;
    final containers = <Map>[body];
    if (body['data'] is Map) containers.add(body['data'] as Map);
    if (body['meta'] is Map) containers.add(body['meta'] as Map);
    for (final c in containers) {
      for (final k in keys) {
        final v = int.tryParse('${c[k]}');
        if (v != null) return v;
      }
    }
    return null;
  }

  static List? _findList(dynamic node, int depth) {
    if (node is List) return node;
    if (node is Map && depth < 4) {
      for (final key in const [
        'restaurants',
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
