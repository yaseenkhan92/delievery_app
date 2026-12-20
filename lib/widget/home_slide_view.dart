import 'package:deleivery_app/api/home_slider.dart';
import 'package:deleivery_app/services/servicegate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

const Color _sliderRed = Color(0xFFD33220); // same as kBrandRed

/// Shows the banners saved by ServiceAvailability. Hidden when there are none.
class HomeSliderView extends StatefulWidget {
  const HomeSliderView({super.key});

  @override
  State<HomeSliderView> createState() => _HomeSliderViewState();
}

class _HomeSliderViewState extends State<HomeSliderView> {
  // 1.0 = one slide fills the width, no neighbours visible
  final PageController _controller = PageController(viewportFraction: 1.0);
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Decode images at screen size, not full size (smoother scrolling)
    final int cacheWidth =
        (MediaQuery.sizeOf(context).width *
                MediaQuery.devicePixelRatioOf(context))
            .round();

    return ValueListenableBuilder<List<Map<String, dynamic>>>(
      valueListenable: ServiceAvailability.instance.banners,
      builder: (context, banners, _) {
        if (banners.isEmpty) return const SizedBox.shrink();

        return Column(
          children: [
            SizedBox(
              height: 160.h,
              child: PageView.builder(
                controller: _controller,
                itemCount: banners.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, i) => ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: Image.network(
                    HomeSliderApi.imageOf(banners[i]),
                    fit: BoxFit.cover,
                    width: double.infinity,
                    cacheWidth: cacheWidth,
                    gaplessPlayback: true,
                    loadingBuilder: (c, child, p) => p == null
                        ? child
                        : Container(color: Colors.grey.shade200),
                    errorBuilder: (_, __, ___) => Container(
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.broken_image),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 8.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                banners.length,
                (i) => AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: EdgeInsets.symmetric(horizontal: 3.w),
                  width: i == _page ? 18.w : 6.w,
                  height: 6.h,
                  decoration: BoxDecoration(
                    color: i == _page ? _sliderRed : Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(3.r),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
