import 'package:flutter/material.dart';

import 'gallery_collection_page.dart';

class ConstructionGalleryPage extends StatelessWidget {
  const ConstructionGalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const GalleryCollectionPage(
      collection: 'installation_types',
      title: 'طرق التركيب',
      icon: Icons.construction_outlined,
      isMarble: false,
      emptyTitle: 'لا توجد طرق تركيب حتى الآن',
      emptySubtitle: 'ستظهر طرق التركيب هنا فور إضافتها',
    );
  }
}
