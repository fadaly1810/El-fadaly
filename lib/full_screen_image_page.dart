import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:share_plus/share_plus.dart';

import 'gallery_common.dart';

const Color _kGold = Color(0xFFC9A45C);

class FullScreenImagePage extends StatefulWidget {
  final List<dynamic> images;
  final int initialIndex;
  final String name;
  final bool showOrderButton;
  final String? orderMessage;
  final String orderLabel;

  const FullScreenImagePage({
    super.key,
    required this.images,
    required this.initialIndex,
    required this.name,
    this.showOrderButton = true,
    this.orderMessage,
    this.orderLabel = 'اطلب مشروع زي ده',
  });

  @override
  State<FullScreenImagePage> createState() => _FullScreenImagePageState();
}

class _FullScreenImagePageState extends State<FullScreenImagePage> {
  late PageController controller;
  late int currentIndex;

  bool isSharing = false;
  final Map<int, int> _attempts = {};

  @override
  void initState() {
    super.initState();

    currentIndex = widget.initialIndex;

    controller = PageController(
      initialPage: widget.initialIndex,
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  // ============================================================
  // SHARE CURRENT IMAGE (بدون أي نص مع الصورة)
  // ============================================================

  Future<void> _shareCurrentImage() async {
    if (isSharing) return;

    setState(() {
      isSharing = true;
    });

    try {
      final String imageUrl =
          cloudinaryJpg(cleanUrl(widget.images[currentIndex].toString()));

      // تحميل الصورة
      final response = await http.get(Uri.parse(imageUrl));

      if (response.statusCode != 200) {
        throw Exception('فشل تحميل الصورة');
      }

      final Uint8List bytes = response.bodyBytes;

      final XFile imageFile = XFile.fromData(
        bytes,
        mimeType: 'image/jpeg',
        name: 'El_Fadaly_${currentIndex + 1}.jpg',
      );

      await Share.shareXFiles([imageFile]);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('حدث خطأ أثناء مشاركة الصورة'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSharing = false;
        });
      }
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,

      // ========================================================
      // APP BAR
      // ========================================================

      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,

        title: Column(
          children: [
            Text(
              widget.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 2),

            Text(
              '${currentIndex + 1} / ${widget.images.length}',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
          ],
        ),

        // ======================================================
        // SHARE BUTTON
        // ======================================================

        actions: [
          IconButton(
            tooltip: 'مشاركة الصورة',
            onPressed: isSharing ? null : _shareCurrentImage,

            icon: isSharing
                ? const SizedBox(
                    width: 21,
                    height: 21,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(
                    Icons.share_outlined,
                    color: Colors.white,
                  ),
          ),

          const SizedBox(width: 5),
        ],
      ),

      // ========================================================
      // IMAGES + PAGE INDICATOR
      // ========================================================

      body: Stack(
        children: [
          PhotoViewGallery.builder(
            itemCount: widget.images.length,
            pageController: controller,

            onPageChanged: (index) {
              setState(() {
                currentIndex = index;
              });
            },

            scrollPhysics: const BouncingScrollPhysics(),

            loadingBuilder: (context, event) => const Center(
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            ),

            backgroundDecoration: const BoxDecoration(
              color: Colors.black,
            ),

            builder: (context, index) {
              final cands = imageCandidates(
                widget.images[index].toString(),
                width: 1600,
              );
              final int n = _attempts[index] ?? 0;
              final String url = cands[n % cands.length] +
                  (n >= cands.length ? '#r$n' : '');

              return PhotoViewGalleryPageOptions(
                imageProvider: CachedNetworkImageProvider(url),

                errorBuilder: (context, error, stackTrace) {
                  if (n < cands.length - 1) {
                    // جرّب الرابط الأصلي تلقائيا
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        setState(() => _attempts[index] = n + 1);
                      }
                    });
                    return const Center(
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2),
                    );
                  }
                  return GestureDetector(
                    onTap: () => setState(() => _attempts[index] = n + 1),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.refresh_rounded,
                              color: Colors.white54, size: 56),
                          SizedBox(height: 6),
                          Text('اضغط لإعادة المحاولة',
                              style: TextStyle(color: Colors.white54)),
                        ],
                      ),
                    ),
                  );
                },

                minScale: PhotoViewComputedScale.contained,
                maxScale: PhotoViewComputedScale.covered * 3,

                heroAttributes: PhotoViewHeroAttributes(
                  tag: '${widget.name}_$index',
                ),
              );
            },
          ),

          // ======================================================
          // PAGE INDICATOR (نقاط ذهبية)
          // ======================================================

          if (widget.images.length > 1)
            Positioned(
              bottom: widget.showOrderButton ? 84 : 20,
              left: 0,
              right: 0,

              child: SafeArea(
                child: Center(
                  child: widget.images.length <= 12
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            widget.images.length,
                            (index) => AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              margin:
                                  const EdgeInsets.symmetric(horizontal: 3),
                              width: currentIndex == index ? 22 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: currentIndex == index
                                    ? _kGold
                                    : Colors.white38,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                          ),
                        )
                      : Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(.55),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${currentIndex + 1} / ${widget.images.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                ),
              ),
            ),

          if (widget.showOrderButton)
            Positioned(
              left: 16,
              right: 16,
              bottom: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: () => openWhatsAppOrder(
                        context,
                        widget.orderMessage ??
                            'السلام عليكم، عايز أطلب مشروع زي ده: ${widget.name}',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _kGold,
                        foregroundColor: const Color(0xFF0B1F3A),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.chat_rounded),
                      label: Text(
                        widget.orderLabel,
                        style: GoogleFonts.cairo(
                            fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
