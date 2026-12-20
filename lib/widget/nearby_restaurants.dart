import 'dart:async';

import 'package:deleivery_app/api/nearbyapi.dart';
import 'package:deleivery_app/services/servicegate.dart';
import 'package:deleivery_app/widget/resturant_data.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

const Color _orange = Color(0xFFE5732F);
const Color _textDark = Color(0xFF1E1E1E);
const Color _textGrey = Color(0xFF8A8A8A);

/// Opens when the user taps "See Location" on the Find Nearby banner.
/// Only the map: centred on the location the user saved, with the nearby
/// restaurants pinned around it. The search bar searches restaurants by name
/// (GET /consumer/restaurants/nearby?name=..) and shows the matches as pins.
class NearbyRestaurantsScreen extends StatefulWidget {
  const NearbyRestaurantsScreen({super.key});

  @override
  State<NearbyRestaurantsScreen> createState() =>
      _NearbyRestaurantsScreenState();
}

class _NearbyRestaurantsScreenState extends State<NearbyRestaurantsScreen> {
  static const int _limit = 50; // API maximum
  static const double _startZoom = 15;

  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _focus = FocusNode();
  GoogleMapController? _map;
  Timer? _debounce;

  List<Restaurant> _items = [];
  String _query = '';
  bool _loading = false;
  String? _error;
  int? _selected;
  int _loadId = 0; // ignores answers from an older search

  LatLng? get _user {
    final s = ServiceAvailability.instance;
    if (s.userLat == null || s.userLng == null) return null;
    return LatLng(s.userLat!, s.userLng!);
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _searchCtrl.dispose();
    _focus.dispose();
    _map?.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------------- data
  Future<void> _load() async {
    final user = _user;
    final zones = ServiceAvailability.instance.currentZoneIds;
    if (user == null || zones.isEmpty) return;

    final int id = ++_loadId;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await NearbyApi.fetch(
        zoneIds: zones,
        lat: user.latitude,
        lng: user.longitude,
        page: 1,
        limit: _limit,
        name: _query,
      );

      if (!mounted || id != _loadId) return;

      setState(() {
        _items = result.items.map(Restaurant.fromJson).toList();
        _selected = null;
        _loading = false;
      });

      if (_query.isNotEmpty) _showResultsOnMap();
    } catch (e) {
      debugPrint('NearbyRestaurantsScreen: load failed: $e');
      if (!mounted || id != _loadId) return;
      setState(() {
        _error = 'Could not search. Please try again.';
        _loading = false;
      });
    }
  }

  void _onSearchChanged(String text) {
    setState(() {}); // refresh the clear (X) button
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 450), () {
      final q = text.trim();
      if (q == _query) return;
      _query = q;
      _load();
      if (q.isEmpty) _backToUser();
    });
  }

  void _clearSearch() {
    _searchCtrl.clear();
    _debounce?.cancel();
    _focus.unfocus();
    if (_query.isNotEmpty) {
      _query = '';
      _load();
    }
    setState(() {});
    _backToUser();
  }

  // ---------------------------------------------------------------- map
  List<Restaurant> get _withCoords =>
      _items.where((r) => r.lat != null && r.lng != null).toList();

  void _showResultsOnMap() {
    final pts = _withCoords;
    if (pts.isEmpty || _map == null) return;

    if (pts.length == 1) {
      _map!.animateCamera(
        CameraUpdate.newLatLngZoom(LatLng(pts.first.lat!, pts.first.lng!), 16),
      );
      return;
    }

    double minLat = pts.first.lat!, maxLat = minLat;
    double minLng = pts.first.lng!, maxLng = minLng;
    for (final r in pts) {
      if (r.lat! < minLat) minLat = r.lat!;
      if (r.lat! > maxLat) maxLat = r.lat!;
      if (r.lng! < minLng) minLng = r.lng!;
      if (r.lng! > maxLng) maxLng = r.lng!;
    }
    _map!.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(minLat, minLng),
          northeast: LatLng(maxLat, maxLng),
        ),
        90,
      ),
    );
  }

  void _backToUser() {
    final u = _user;
    if (u == null) return;
    _map?.animateCamera(CameraUpdate.newLatLngZoom(u, _startZoom));
  }

  void _pick(Restaurant r) {
    _focus.unfocus();
    setState(() => _selected = _items.indexOf(r));
    if (r.lat == null || r.lng == null) return;
    _map?.animateCamera(CameraUpdate.newLatLngZoom(LatLng(r.lat!, r.lng!), 17));
  }

  Set<Marker> _markers(LatLng user) {
    final markers = <Marker>{
      // The spot the user chose before.
      Marker(
        markerId: const MarkerId('user'),
        position: user,
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
        zIndexInt: 2,
      ),
    };

    for (int i = 0; i < _items.length; i++) {
      final r = _items[i];
      if (r.lat == null || r.lng == null) continue;
      markers.add(
        Marker(
          markerId: MarkerId('r_${r.id}'),
          position: LatLng(r.lat!, r.lng!),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            i == _selected
                ? BitmapDescriptor.hueRed
                : BitmapDescriptor.hueOrange,
          ),
          onTap: () => setState(() => _selected = i),
        ),
      );
    }
    return markers;
  }

  // ---------------------------------------------------------------- UI
  @override
  Widget build(BuildContext context) {
    final user = _user;
    final topPad = MediaQuery.of(context).padding.top;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(backgroundColor: Colors.white, elevation: 0),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(32.w),
            child: Text(
              'Location not set. Please choose your location first.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14.sp, color: _textGrey),
            ),
          ),
        ),
      );
    }

    final bool showDropdown = _query.isNotEmpty && _focus.hasFocus;

    return Scaffold(
      body: Stack(
        children: [
          // ------------------------------------------------------- real map
          Positioned.fill(
            child: GoogleMap(
              initialCameraPosition: CameraPosition(
                target: user,
                zoom: _startZoom,
              ),
              onMapCreated: (c) => _map = c,
              onTap: (_) => _focus.unfocus(),
              markers: _markers(user),
              myLocationButtonEnabled: false,
              zoomControlsEnabled: false,
              mapToolbarEnabled: false,
              compassEnabled: false,
            ),
          ),

          // ------------------------------------------------------- top bar
          Positioned(
            left: 20.w,
            right: 20.w,
            top: topPad + 10.h,
            child: Column(
              children: [
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.maybePop(context),
                      child: _RoundButton(
                        icon: Icons.arrow_back_ios_new_rounded,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(child: _searchBar()),
                  ],
                ),
                if (showDropdown) _dropdown(),
              ],
            ),
          ),

          // back to the saved location
          Positioned(
            right: 20.w,
            bottom: 28.h,
            child: GestureDetector(
              onTap: _backToUser,
              child: _RoundButton(
                icon: Icons.my_location_rounded,
                orange: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _searchBar() {
    return Container(
      height: 46.h,
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(23.r),
        boxShadow: _softShadow,
      ),
      child: Row(
        children: [
          Icon(Icons.search, color: _textGrey, size: 21.sp),
          SizedBox(width: 8.w),
          Expanded(
            child: TextField(
              controller: _searchCtrl,
              focusNode: _focus,
              onChanged: _onSearchChanged,
              onTap: () => setState(() {}),
              textInputAction: TextInputAction.search,
              onSubmitted: (v) {
                _debounce?.cancel();
                _query = v.trim();
                _load();
              },
              decoration: InputDecoration(
                hintText: 'Search nearby restaurants',
                hintStyle: TextStyle(fontSize: 13.sp, color: _textGrey),
                border: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
              style: TextStyle(fontSize: 13.sp, color: _textDark),
            ),
          ),
          if (_loading)
            SizedBox(
              width: 16.r,
              height: 16.r,
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                color: _orange,
              ),
            )
          else if (_searchCtrl.text.isNotEmpty)
            GestureDetector(
              onTap: _clearSearch,
              behavior: HitTestBehavior.opaque,
              child: Icon(Icons.close_rounded, color: _textGrey, size: 20.sp),
            ),
        ],
      ),
    );
  }

  /// Small list of matches under the search bar while the user types.
  Widget _dropdown() {
    Widget message(String text) => Padding(
      padding: EdgeInsets.all(16.r),
      child: Text(
        text,
        style: TextStyle(fontSize: 13.sp, color: _textGrey),
      ),
    );

    Widget body;
    if (_error != null) {
      body = message(_error!);
    } else if (_loading && _items.isEmpty) {
      body = message('Searching...');
    } else if (_items.isEmpty) {
      body = message('No restaurants found');
    } else {
      body = ListView.separated(
        shrinkWrap: true,
        padding: EdgeInsets.symmetric(vertical: 6.h),
        itemCount: _items.length,
        separatorBuilder: (_, __) =>
            Divider(height: 1, color: Colors.grey.shade200),
        itemBuilder: (_, i) {
          final r = _items[i];
          return InkWell(
            onTap: () => _pick(r),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
              child: Row(
                children: [
                  Icon(Icons.restaurant_rounded, color: _orange, size: 20.sp),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w700,
                            color: _textDark,
                          ),
                        ),
                        if (r.cuisine.isNotEmpty)
                          Text(
                            r.cuisine,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 12.sp, color: _textGrey),
                          ),
                      ],
                    ),
                  ),
                  if (r.distance.isNotEmpty)
                    Text(
                      r.distance,
                      style: TextStyle(
                        fontSize: 12.sp,
                        fontWeight: FontWeight.w700,
                        color: _orange,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );
    }

    return Container(
      margin: EdgeInsets.only(top: 8.h, left: 58.w),
      constraints: BoxConstraints(maxHeight: 260.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18.r),
        boxShadow: _softShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: body,
    );
  }
}

final List<BoxShadow> _softShadow = [
  BoxShadow(
    color: Colors.black.withOpacity(0.10),
    blurRadius: 12,
    offset: const Offset(0, 4),
  ),
];

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final bool orange;
  const _RoundButton({required this.icon, this.orange = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46.r,
      height: 46.r,
      decoration: BoxDecoration(
        color: orange ? _orange : Colors.white,
        shape: BoxShape.circle,
        boxShadow: _softShadow,
      ),
      child: Icon(icon, size: 20.sp, color: orange ? Colors.white : _textDark),
    );
  }
}
