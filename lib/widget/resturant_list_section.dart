import 'package:deleivery_app/home/resturantScreen.dart';
import 'package:deleivery_app/services/servicegate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const Color _red = Color(0xFFD33220);

/// Foodpanda-style list of restaurants from GET /consumer/restaurants/all.
/// It reads the list that ServiceAvailability already loaded.
class RestaurantListSection extends StatelessWidget {
  const RestaurantListSection({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<List<Map<String, dynamic>>>(
      valueListenable: ServiceAvailability.instance.restaurants,
      builder: (context, list, _) {
        if (list.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Text(
                '${list.length} restaurants',
                style: TextStyle(
                  fontSize: 19.sp,
                  fontWeight: FontWeight.w800,
                  color: Colors.black87,
                ),
              ),
            ),
            SizedBox(height: 10.h),
            ...list.map(
              (r) => Padding(
                padding: EdgeInsets.fromLTRB(12.w, 0, 12.w, 16.h),
                child: _RestaurantCard(data: r),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _RestaurantCard extends StatelessWidget {
  final Map<String, dynamic> data;
  const _RestaurantCard({required this.data});

  String? _url(String fullKey, String plainKey) {
    final v = (data[fullKey] ?? data[plainKey])?.toString();
    return (v == null || v.isEmpty || v == 'null') ? null : v;
  }

  @override
  Widget build(BuildContext context) {
    final String name = (data['name'] ?? '').toString();
    final String? cover = _url('cover_photo_full_url', 'cover_photo');
    final String? logo = _url('logo_full_url', 'logo');
    final double rating = double.tryParse('${data['rating']}') ?? 0;
    final String time = (data['delivery_time'] ?? '').toString().replaceAll(
      '-min',
      ' min',
    );
    final String? distance = data['distance_text']?.toString();
    final String minOrder = '${data['minimum_order'] ?? ''}';
    final bool closed = data['can_order'] == false;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => RestaurantScreen(
              restaurantName: name,
              heroImage: cover ?? logo ?? '',
              rating: rating == 0 ? 'New' : rating.toStringAsFixed(1),
              reviewCount: '${data['order_count'] ?? 0}',
              deliveryTime: time,
              deliveryFee: 'Min. order $minOrder',
              categories: (data['address'] ?? '').toString(),
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12.r),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------- cover photo ----------
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _NetImage(url: cover, icon: Icons.restaurant),
                  if (closed)
                    Container(
                      color: Colors.black.withOpacity(0.5),
                      alignment: Alignment.center,
                      child: Text(
                        'Closed',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18.sp,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  if (time.isNotEmpty && !closed)
                    Positioned(
                      left: 10.w,
                      bottom: 10.h,
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 10.w,
                          vertical: 5.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20.r),
                        ),
                        child: Text(
                          time,
                          style: TextStyle(
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 10.h,
                    right: 10.w,
                    child: Container(
                      width: 30.w,
                      height: 30.w,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.favorite_border_rounded,
                        color: _red,
                        size: 18.sp,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ---------- details ----------
            Padding(
              padding: EdgeInsets.all(12.w),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipOval(
                    child: SizedBox(
                      width: 46.w,
                      height: 46.w,
                      child: _NetImage(url: logo, icon: Icons.storefront),
                    ),
                  ),
                  SizedBox(width: 10.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w800,
                                  color: closed ? Colors.grey : Colors.black87,
                                ),
                              ),
                            ),
                            Icon(Icons.star_rounded, color: _red, size: 16.sp),
                            SizedBox(width: 2.w),
                            Text(
                              rating == 0 ? 'New' : rating.toStringAsFixed(1),
                              style: TextStyle(
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          (data['address'] ?? '').toString(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        SizedBox(height: 3.h),
                        Text(
                          [
                            if (minOrder.isNotEmpty) 'Min. order $minOrder',
                            if (distance != null && distance != 'null')
                              distance,
                          ].join('  •  '),
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Network picture with a grey placeholder when the link is missing or broken.
class _NetImage extends StatelessWidget {
  final String? url;
  final IconData icon;
  const _NetImage({required this.url, required this.icon});

  @override
  Widget build(BuildContext context) {
    Widget placeholder() => Container(
      color: Colors.grey.shade200,
      alignment: Alignment.center,
      child: Icon(icon, color: Colors.grey.shade500, size: 32.sp),
    );

    if (url == null) return placeholder();

    return Image.network(
      url!,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => placeholder(),
      loadingBuilder: (context, child, progress) =>
          progress == null ? child : placeholder(),
    );
  }
}
