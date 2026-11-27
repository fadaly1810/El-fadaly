import 'package:flutter/material.dart';

import 'gallery_collection_page.dart';

class MarbleGalleryPage extends StatelessWidget {
  const MarbleGalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const GalleryCollectionPage(
      collection: 'marbles',
      title: 'خامات الرخام',
      icon: Icons.layers_outlined,
      isMarble: true,
      emptyTitle: 'لا توجد خامات حتى الآن',
      emptySubtitle: 'ستظهر خامات الرخام هنا فور إضافتها',
    );
  }
}
