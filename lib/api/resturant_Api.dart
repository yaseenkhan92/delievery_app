import 'dart:convert';

import 'package:deleivery_app/api/apiget.dart';
import 'package:deleivery_app/api/baseapi.dart'; // ApiException
import 'package:flutter/foundation.dart';

/// GET /consumer/restaurants/all?zone_id=..   (public, no token)
/// Now loads EVERY page, not just the first one.
class RestaurantApi {
  RestaurantApi._();

  // Change these two if your API docs use other names
  // (for example 'limit' and 'offset').
  static const String _pageParam = 'page';
  static const String _sizeParam = 'per_page';
  static const int _pageSize = 50;
  static const int _maxPages = 40; // safety stop

  static Future<List<Map<String, dynamic>>?> fetchAll({
    required List<int> zoneIds,
  }) async {
    if (zoneIds.isEmpty) return <Map<String, dynamic>>[];

    final all = <Map<String, dynamic>>[];
    final seen = <String>{};

    try {
      for (int page = 1; page <= _maxPages; page++) {
        final body = await apiGet(
          '/consumer/restaurants/all',
          query: {
            'zone_id': zoneIds.join(','),
            _pageParam: '$page',
            _sizeParam: '$_pageSize',
          },
        );

        final list = _findList(body, 0);

        if (list == null) {
          debugPrint('RestaurantApi: could not find a list (page $page)');
          // First page unknown shape -> don't block the user.
          return page == 1 ? null : all;
        }

        final items = list
            .whereType<Map>()
            .map((e) => Map<String, dynamic>.from(e))
            .toList();

        // Add only restaurants we have not seen yet. This also stops an
        // endless loop if the server ignores the page parameter.
        int added = 0;
        for (final r in items) {
          final key = (r['id'] ?? jsonEncode(r)).toString();
          if (seen.add(key)) {
            all.add(r);
            added++;
          }
        }

        final total = _readInt(body, const ['total_size', 'total']);
        final lastPage = _readInt(body, const ['last_page']);

        if (kDebugMode) {
          debugPrint(
            'RestaurantApi: page=$page got=${items.length} new=$added '
            'loaded=${all.length} total=$total lastPage=$lastPage',
          );
        }

        if (items.isEmpty || added == 0) break;
        if (total != null && all.length >= total) break;
        if (lastPage != null && page >= lastPage) break;
        if (total == null && lastPage == null && items.length < _pageSize) {
          break;
        }
      }

      if (kDebugMode) {
        debugPrint(
          'RestaurantApi: zone_id=${zoneIds.join(',')} '
          'restaurants=${all.length}',
        );
      }

      return all;
    } on ApiException catch (e) {
      if (e.statusCode == 404) return all;
      rethrow;
    }
  }

  static int? _readInt(dynamic body, List<String> keys) {
    if (body is! Map) return null;
    for (final k in keys) {
      final v = int.tryParse('${body[k]}');
      if (v != null) return v;
    }
    final meta = body['meta'];
    if (meta is Map) {
      for (final k in keys) {
        final v = int.tryParse('${meta[k]}');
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
