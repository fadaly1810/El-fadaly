import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import 'gallery_common.dart';
import 'project_detail_page.dart';

/// صفحة مشتركة: كروت كبيرة لكل عنصر في collection، والضغط يفتح صفحته.
class GalleryCollectionPage extends StatelessWidget {
  final String collection;
  final String title;
  final IconData icon;
  final bool isMarble;
  final String emptyTitle;
  final String emptySubtitle;

  const GalleryCollectionPage({
    super.key,
    required this.collection,
    required this.title,
    required this.icon,
    required this.isMarble,
    required this.emptyTitle,
    required this.emptySubtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kGalBg,
      appBar: AppBar(
        backgroundColor: kGalNavy,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        title: galleryAppBarTitle(title),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection(collection).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: kGalNavy),
            );
          }
          if (snapshot.hasError) {
            return const GalleryStateMessage(
              icon: Icons.error_outline,
              title: 'حدث خطأ في تحميل البيانات',
              subtitle: 'تأكد من اتصالك بالإنترنت ثم حاول مرة أخرى',
            );
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return GalleryStateMessage(
              icon: Icons.image_outlined,
              title: emptyTitle,
              subtitle: emptySubtitle,
            );
          }

          final items = snapshot.data!.docs.map((d) {
            final data = (d.data() as Map<String, dynamic>?) ?? {};
            final raw =
                data['images'] is List ? data['images'] as List : <dynamic>[];
            return _Item(
              name: data['name']?.toString() ?? 'بدون اسم',
              images: cleanImages(List<dynamic>.from(raw)),
              info: ProjectInfo.fromMap(data),
            );
          }).toList();

          return LayoutBuilder(
            builder: (context, constraints) {
              final double w = constraints.maxWidth;
              final int cols = isMarble
                  ? (w > 1000 ? 4 : (w > 650 ? 3 : 2))
                  : (w > 700 ? 2 : 1);
              final double ratio = isMarble ? 1.0 : 1.55;

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1100),
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: cols,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: ratio,
                    ),
                    itemCount: items.length,
                    itemBuilder: (context, i) {
                      final it = items[i];
                      return GalleryCoverCard(
                        name: it.name,
                        coverUrl: it.images.isNotEmpty ? it.images.first : null,
                        count: it.images.length,
                        subtitle: it.info.location,
                        icon: icon,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ProjectDetailPage(
                                name: it.name,
                                images: it.images,
                                isMarble: isMarble,
                                info: it.info,
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _Item {
  final String name;
  final List<String> images;
  final ProjectInfo info;
  _Item({required this.name, required this.images, required this.info});
}
