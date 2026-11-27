import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'full_screen_image_page.dart';
import 'gallery_common.dart';
import 'share_gallery_page.dart';

/// صفحة مشروع / طريقة تركيب / خامة رخام: شبكة masonry + زرار الطلب.
class ProjectDetailPage extends StatelessWidget {
  final String name;
  final List<String> images;
  final bool isMarble;
  final ProjectInfo info;

  const ProjectDetailPage({
    super.key,
    required this.name,
    required this.images,
    this.isMarble = false,
    this.info = const ProjectInfo(),
  });

  String get _orderMessage => isMarble
      ? 'السلام عليكم، عايز أطلب رخام زي ده: $name'
      : 'السلام عليكم، عايز أطلب مشروع زي ده: $name';

  String get _orderLabel => isMarble ? 'اطلب الخامة دي' : 'اطلب مشروع زي ده';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kGalBg,
      appBar: AppBar(
        backgroundColor: kGalNavy,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        title: Column(
          children: [
            Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.cairo(
                  fontWeight: FontWeight.bold, fontSize: 17),
            ),
            Text(
              '${images.length} صورة',
              style: GoogleFonts.cairo(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'مشاركة الصور',
            onPressed: images.isEmpty
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ShareGalleryPage(name: name, images: images),
                      ),
                    );
                  },
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: images.isEmpty
          ? const GalleryStateMessage(
              icon: Icons.image_not_supported_outlined,
              title: 'لا توجد صور',
              subtitle: 'لم تتم إضافة صور هنا بعد',
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(14, 14, 14, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!info.isEmpty) _InfoCard(info: info),
                      MasonryImages(
                    images: images,
                    heroPrefix: 'd_$name',
                    onTap: (i) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => FullScreenImagePage(
                            name: name,
                            images: images,
                            initialIndex: i,
                            orderMessage: _orderMessage,
                            orderLabel: _orderLabel,
                          ),
                        ),
                      );
                    },
                  ),
                    ],
                  ),
                ),
              ),
            ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(15, 10, 15, 12),
          color: Colors.white,
          child: SizedBox(
            height: 52,
            child: ElevatedButton.icon(
              onPressed: () => openWhatsAppOrder(context, _orderMessage),
              style: ElevatedButton.styleFrom(
                backgroundColor: kGalGold,
                foregroundColor: kGalNavy,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.chat_rounded),
              label: Text(
                _orderLabel,
                style: GoogleFonts.cairo(
                    fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
          ),
        ),
      ),
    );
  }
}


class _InfoCard extends StatelessWidget {
  final ProjectInfo info;
  const _InfoCard({required this.info});

  Widget _row(IconData icon, String label, String value) => Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 20, color: kGalGold),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: GoogleFonts.cairo(
                          fontSize: 11, color: Colors.grey.shade600)),
                  Text(value,
                      style: GoogleFonts.cairo(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: kGalNavy,
                          height: 1.4)),
                ],
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: kGalNavy.withOpacity(.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (info.description != null)
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(info.description!,
                  style: GoogleFonts.cairo(
                      fontSize: 14, color: Colors.grey.shade800, height: 1.6)),
            ),
          if (info.location != null)
            _row(Icons.location_on_outlined, 'الموقع', info.location!),
          if (info.work != null)
            _row(Icons.construction_outlined, 'الأعمال المنفذة', info.work!),
          if (info.materials != null)
            _row(Icons.layers_outlined, 'الخامات', info.materials!),
          if (info.date != null)
            _row(Icons.calendar_today_outlined, 'التاريخ', info.date!),
        ],
      ),
    );
  }
}
