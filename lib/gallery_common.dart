import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

const Color kGalNavy = Color(0xFF0B1F3A);
const Color kGalGold = Color(0xFFC9A45C);
const Color kGalBg = Color(0xFFF4F5F7);

/// رقم الواتساب بالصيغة الدولية (مصر). مؤقت: نفس kMainPhone = 01099657323.
/// لو غيرت kMainPhone غيّر هنا كمان.
const String kGalleryWhatsappPhone = '201099657323';

// ============================================================
// URL HELPERS
// ============================================================

/// يحوّل عناصر القائمة (نص أو Map فيه url) إلى روابط نظيفة.
List<String> cleanImages(List<dynamic> raw) {
  final List<String> out = [];
  for (final item in raw) {
    String? s;
    if (item is String) {
      s = item;
    } else if (item is Map) {
      final v = item['url'] ?? item['secure_url'] ?? item['src'];
      if (v != null) s = v.toString();
    } else if (item != null) {
      s = item.toString();
    }
    if (s == null) continue;
    final c = cleanUrl(s);
    if (c.isNotEmpty) out.add(c);
  }
  return out;
}

/// تنظيف: مسافات، http -> https، ترميز المسافات.
String cleanUrl(String url) {
  var u = url.trim();
  if (u.startsWith('http://')) u = 'https://${u.substring(7)}';
  u = u.replaceAll(' ', '%20');
  return u;
}

/// Cloudinary: يطلب نسخة بصيغة يقدر المتصفح يفكها (webp/jpg) وبحجم معقول.
/// لو الصورة الأصلية HEIC/TIFF/كبيرة جدا المتصفح مش بيعرضها حتى لو الرابط بيرد 200.
String cloudinaryOptimized(String url, {int width = 800}) {
  const marker = '/upload/';
  if (!url.contains('res.cloudinary.com') || !url.contains(marker)) return url;
  final i = url.indexOf(marker) + marker.length;
  final rest = url.substring(i);
  if (rest.startsWith('f_') || rest.contains('f_auto')) return url;
  return '${url.substring(0, i)}f_auto,q_auto,w_$width,c_limit/$rest';
}

/// نسخة JPEG للمشاركة.
String cloudinaryJpg(String url, {int width = 2000}) {
  const marker = '/upload/';
  if (!url.contains('res.cloudinary.com') || !url.contains(marker)) return url;
  final i = url.indexOf(marker) + marker.length;
  return '${url.substring(0, i)}f_jpg,q_90,w_$width,c_limit/${url.substring(i)}';
}

/// يرتب المحاولات: الرابط المحسّن أولا ثم الأصلي.
List<String> imageCandidates(String url, {int width = 800}) {
  final c = cleanUrl(url);
  final o = cloudinaryOptimized(c, width: width);
  return o == c ? [c] : [o, c];
}

// ============================================================
// WHATSAPP
// ============================================================

Future<void> openWhatsAppOrder(BuildContext context, String message) async {
  final uri = Uri.parse(
    'https://wa.me/$kGalleryWhatsappPhone?text=${Uri.encodeComponent(message)}',
  );
  bool ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    ok = false;
  }
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تعذر فتح واتساب')),
    );
  }
}

// ============================================================
// SAFE IMAGE (fallback + retry)
// ============================================================

class SafeNetworkImage extends StatefulWidget {
  final String url;
  final BoxFit fit;
  final int width; // عرض الطلب من Cloudinary
  final int? memCacheWidth;
  final double iconSize;

  const SafeNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.width = 800,
    this.memCacheWidth,
    this.iconSize = 32,
  });

  @override
  State<SafeNetworkImage> createState() => _SafeNetworkImageState();
}

class _SafeNetworkImageState extends State<SafeNetworkImage> {
  int _stage = 0;
  int _attempt = 0;

  Widget _spinner() => Container(
        color: kGalNavy.withOpacity(.05),
        child: const Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2, color: kGalNavy),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final cands = imageCandidates(widget.url, width: widget.width);
    final stage = _stage < cands.length ? _stage : cands.length - 1;

    return CachedNetworkImage(
      key: ValueKey('$_attempt-$stage'),
      imageUrl: cands[stage],
      fit: widget.fit,
      width: double.infinity,
      height: double.infinity,
      memCacheWidth: widget.memCacheWidth,
      placeholder: (context, url) => _spinner(),
      errorWidget: (context, url, error) {
        if (stage < cands.length - 1) {
          // جرّب الرابط الأصلي تلقائيا
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) {
              setState(() {
                if (_stage < cands.length - 1) _stage++;
              });
            }
          });
          return _spinner();
        }
        return GestureDetector(
          onTap: () => setState(() {
            _stage = 0;
            _attempt++;
          }),
          child: Container(
            color: kGalNavy.withOpacity(.06),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.refresh_rounded,
                      color: kGalNavy.withOpacity(.55), size: widget.iconSize),
                  const SizedBox(height: 2),
                  Text(
                    'إعادة المحاولة',
                    style: GoogleFonts.cairo(
                      fontSize: 10,
                      color: kGalNavy.withOpacity(.55),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

// ============================================================
// MASONRY GRID (عمودين/3/4 بأطوال متفاوتة، بدون باكدج)
// ============================================================

class MasonryImages extends StatelessWidget {
  final List<String> images;
  final String heroPrefix;
  final void Function(int index) onTap;

  const MasonryImages({
    super.key,
    required this.images,
    required this.heroPrefix,
    required this.onTap,
  });

  static const List<double> _ratios = [
    1.0, 1.3, 0.8, 1.15, 0.9, 1.4, 1.0, 0.75
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double w = constraints.maxWidth;
        final int cols = w > 900 ? 4 : (w > 600 ? 3 : 2);
        const double gap = 10;
        final double colW = (w - gap * (cols - 1)) / cols;

        final List<List<int>> buckets = List.generate(cols, (_) => <int>[]);
        final List<double> heights = List.filled(cols, 0);

        for (int i = 0; i < images.length; i++) {
          final double ratio = _ratios[(i * 3 + i ~/ cols) % _ratios.length];
          int target = 0;
          for (int c = 1; c < cols; c++) {
            if (heights[c] < heights[target]) target = c;
          }
          buckets[target].add(i);
          heights[target] += colW * ratio + gap;
        }

        Widget item(int i) {
          final double ratio = _ratios[(i * 3 + i ~/ cols) % _ratios.length];
          return Padding(
            padding: const EdgeInsets.only(bottom: gap),
            child: GestureDetector(
              onTap: () => onTap(i),
              child: SizedBox(
                width: colW,
                height: colW * ratio,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Hero(
                    tag: '${heroPrefix}_$i',
                    child: SafeNetworkImage(
                      url: images[i],
                      width: 700,
                      memCacheWidth: 600,
                    ),
                  ),
                ),
              ),
            ),
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (int c = 0; c < cols; c++) ...[
              if (c > 0) const SizedBox(width: gap),
              SizedBox(
                width: colW,
                child: Column(
                  children: [for (final i in buckets[c]) item(i)],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

// ============================================================
// COVER CARD
// ============================================================

class GalleryCoverCard extends StatelessWidget {
  final String name;
  final String? coverUrl;
  final int count;
  final IconData icon;
  final VoidCallback onTap;
  final String? subtitle;

  const GalleryCoverCard({
    super.key,
    required this.name,
    required this.coverUrl,
    required this.count,
    required this.icon,
    required this.onTap,
    this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: kGalNavy.withOpacity(.14),
              blurRadius: 16,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (coverUrl == null)
                Container(
                  color: kGalNavy.withOpacity(.08),
                  child: const Icon(Icons.image_not_supported_outlined,
                      size: 46, color: kGalGold),
                )
              else
                SafeNetworkImage(url: coverUrl!, width: 900, memCacheWidth: 800),

              // تدرج أسفل الكارت
              const Positioned.fill(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xCC0B1F3A)],
                      stops: [.45, 1],
                    ),
                  ),
                ),
              ),

              // شارة الأيقونة
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: kGalNavy.withOpacity(.75),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, color: kGalGold, size: 20),
                ),
              ),

              // الاسم والعدد
              Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.cairo(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              height: 1.2,
                            ),
                          ),
                          if (subtitle != null)
                            Row(
                              children: [
                                const Icon(Icons.location_on,
                                    size: 14, color: kGalGold),
                                const SizedBox(width: 3),
                                Expanded(
                                  child: Text(
                                    subtitle!,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.cairo(
                                      fontSize: 12,
                                      color: Colors.white70,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: kGalGold,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$count صورة',
                        style: GoogleFonts.cairo(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: kGalNavy,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// STATE MESSAGE
// ============================================================

class GalleryStateMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const GalleryStateMessage({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 84,
              height: 84,
              decoration: BoxDecoration(
                color: kGalNavy.withOpacity(.06),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: kGalGold),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: kGalNavy,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 13,
                color: Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget galleryAppBarTitle(String text) => Column(
      children: [
        Text(text, style: GoogleFonts.cairo(fontWeight: FontWeight.bold)),
        Container(
          margin: const EdgeInsets.only(top: 4),
          width: 42,
          height: 3,
          decoration: BoxDecoration(
            color: kGalGold,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );


// ============================================================
// PROJECT INFO (حقول اختيارية في مستند Firestore، اللي مش موجود بيتخفى)
// الحقول: description, location, work, materials, date
// ============================================================

class ProjectInfo {
  final String? description; // وصف المشروع
  final String? location; // الموقع
  final String? work; // الأعمال المنفذة
  final String? materials; // الخامات
  final String? date; // التاريخ

  const ProjectInfo({
    this.description,
    this.location,
    this.work,
    this.materials,
    this.date,
  });

  bool get isEmpty =>
      description == null &&
      location == null &&
      work == null &&
      materials == null &&
      date == null;

  static String? _text(dynamic v) {
    if (v == null) return null;
    if (v is Timestamp) {
      final d = v.toDate();
      return '${d.day}/${d.month}/${d.year}';
    }
    if (v is List) {
      final parts = v
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
      return parts.isEmpty ? null : parts.join('، ');
    }
    final t = v.toString().trim();
    return t.isEmpty ? null : t;
  }

  factory ProjectInfo.fromMap(Map<String, dynamic> m) => ProjectInfo(
        description: _text(m['description']),
        location: _text(m['location']),
        work: _text(m['work']),
        materials: _text(m['materials']),
        date: _text(m['date']),
      );
}
