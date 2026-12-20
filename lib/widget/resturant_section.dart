import 'package:deleivery_app/widget/resturant_data.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const Color _red = Color(0xFFD33220);

/// Horizontal list of restaurant cards, built for API data
/// (works with no image, long addresses and empty distance).
class PopularSection extends StatelessWidget {
  final String title;
  final List<Restaurant> items;

  const PopularSection({super.key, required this.title, required this.items});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 19.sp,
              fontWeight: FontWeight.w800,
              color: Colors.black87,
            ),
          ),
        ),
        SizedBox(height: 12.h),
        SizedBox(
          height: 215.h,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            physics: const BouncingScrollPhysics(),
            itemCount: items.length,
            separatorBuilder: (_, __) => SizedBox(width: 12.w),
            itemBuilder: (_, i) => _PopularCard(item: items[i]),
          ),
        ),
      ],
    );
  }
}

class _PopularCard extends StatelessWidget {
  final Restaurant item;
  const _PopularCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      color: _red.withOpacity(0.08),
      alignment: Alignment.center,
      child: Icon(
        Icons.restaurant_rounded,
        size: 36.sp,
        color: _red.withOpacity(0.5),
      ),
    );

    Widget photo;
    if (item.image.isEmpty) {
      photo = placeholder;
    } else if (item.image.startsWith('assets/')) {
      photo = Image.asset(item.image, fit: BoxFit.cover);
    } else {
      photo = Image.network(
        item.image,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder,
      );
    }

    return Container(
      width: 240.w,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12.r),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: 120.h, width: double.infinity, child: photo),
          Padding(
            padding: EdgeInsets.fromLTRB(12.w, 10.h, 12.w, 0),
            child: Text(
              item.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 15.sp,
                fontWeight: FontWeight.w800,
                color: Colors.black87,
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(12.w, 3.h, 12.w, 0),
            child: Text(
              item.cuisine,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.sp, color: Colors.grey.shade600),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 0),
            child: Row(
              children: [
                Icon(Icons.star_rounded, size: 16.sp, color: _red),
                SizedBox(width: 3.w),
                Text(
                  item.rating.toStringAsFixed(1),
                  style: TextStyle(
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (item.time.isNotEmpty) ...[
                  SizedBox(width: 10.w),
                  Icon(
                    Icons.access_time_rounded,
                    size: 14.sp,
                    color: Colors.grey.shade600,
                  ),
                  SizedBox(width: 3.w),
                  Flexible(
                    child: Text(
                      item.time,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
