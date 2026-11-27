import 'package:flutter/material.dart';

import 'gallery_collection_page.dart';

class LocationsGalleryPage extends StatelessWidget {
  const LocationsGalleryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const GalleryCollectionPage(
      collection: 'locations_gallery',
      title: 'المشروعات والمواقع',
      icon: Icons.location_on,
      isMarble: false,
      emptyTitle: 'لا توجد مواقع حتى الآن',
      emptySubtitle: 'ستظهر المشروعات والمواقع هنا فور إضافتها',
    );
  }
}
