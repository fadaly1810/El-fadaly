import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import 'construction_gallery_page.dart';
import 'contact_page.dart';
import 'firebase_options.dart';
import 'full_screen_image_page.dart';
import 'info.dart';
import 'locations_gallery_page.dart';
import 'marble_gallery_page.dart';

// ==================================================================
// BRAND
// ==================================================================
const Color kNavy = Color(0xFF0B1F3A);
const Color kNavyLight = Color(0xFF16345C);
const Color kGold = Color(0xFFC9A45C);
const Color kBg = Color(0xFFF7F5F0);

// TODO: confirm with the owner.
const String kCompanyEn = 'El Fadaly For Landscaping';
const String kCompanyAr = 'الفضالي';
// Main call / WhatsApp number (local format). Change here only.
const String kMainPhone = '01099657323';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '$kCompanyEn | $kCompanyAr',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar', 'EG'),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: kBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kNavy,
          primary: kNavy,
          secondary: kGold,
        ),
        textTheme: GoogleFonts.cairoTextTheme(),
        appBarTheme: AppBarTheme(
          backgroundColor: kNavy,
          foregroundColor: Colors.white,
          centerTitle: true,
          titleTextStyle: GoogleFonts.cairo(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      home: const Home(),
    );
  }
}

// ==================================================================
// LINK HELPERS
// ==================================================================
Future<void> _call(String phone) async {
  final uri = Uri.parse('tel:$phone');
  if (await canLaunchUrl(uri)) await launchUrl(uri);
}

Future<void> _whatsapp(String phone) async {
  final number = phone.startsWith('0') ? '20${phone.substring(1)}' : phone;
  final uri = Uri.parse('https://wa.me/$number');
  if (await canLaunchUrl(uri)) {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

void _open(BuildContext context, Widget page) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => page));
}

// ==================================================================
// HOME (landing page)
// ==================================================================
class Home extends StatelessWidget {
  const Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBg,
      body: SingleChildScrollView(
        child: Column(
          children: [
            const _Hero(),
            _Section(
              title: 'من نحن',
              child: const _About(),
            ),
            _Section(
              title: 'خدماتنا',
              child: const _Services(),
            ),
            _Section(
              title: 'من أعمالنا',
              action: TextButton(
                onPressed: () => _open(context, const LocationsGalleryPage()),
                child: Text(
                  'عرض الكل',
                  style: GoogleFonts.cairo(
                    color: kNavy,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              child: const _FeaturedWork(),
            ),
            const _CallBanner(),
            const _Footer(),
          ],
        ),
      ),
    );
  }
}

// Centers content and caps width on large screens.
class _Constrained extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;

  const _Constrained({
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 20),
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

// ==================================================================
// HERO
// ==================================================================
class _Hero extends StatelessWidget {
  const _Hero();

  @override
  Widget build(BuildContext context) {
    final bool wide = MediaQuery.of(context).size.width >= 800;

    final logo = Container(
      width: wide ? 150 : 112,
      height: wide ? 150 : 112,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: kGold, width: 3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.3),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipOval(
        child: Image.asset(
          'assets/logo.jpg',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) =>
              const Icon(Icons.business, size: 55, color: kNavy),
        ),
      ),
    );

    final text = Column(
      crossAxisAlignment:
          wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Text(
          kCompanyEn.toUpperCase(),
          textDirection: TextDirection.ltr,
          style: GoogleFonts.lato(
            fontSize: wide ? 18 : 13,
            fontWeight: FontWeight.w700,
            color: kGold,
            letterSpacing: 3,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'رخام وتشطيبات وأعمال لاندسكيب',
          textAlign: wide ? TextAlign.start : TextAlign.center,
          style: GoogleFonts.cairo(
            fontSize: wide ? 44 : 28,
            height: 1.3,
            fontWeight: FontWeight.w800,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          width: 70,
          height: 3,
          decoration: BoxDecoration(
            color: kGold,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'شاهد خامات الرخام وطرق التركيب ومشروعاتنا، وتواصل معنا مباشرة.',
          textAlign: wide ? TextAlign.start : TextAlign.center,
          style: GoogleFonts.cairo(
            fontSize: wide ? 18 : 14,
            color: Colors.white.withOpacity(.85),
          ),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          alignment: wide ? WrapAlignment.start : WrapAlignment.center,
          children: [
            _CtaButton(
              label: 'اتصل بنا',
              icon: FontAwesomeIcons.phone,
              filled: true,
              onTap: () => _call(kMainPhone),
            ),
            _CtaButton(
              label: 'واتساب',
              icon: FontAwesomeIcons.whatsapp,
              filled: false,
              onTap: () => _whatsapp(kMainPhone),
            ),
          ],
        ),
      ],
    );

    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [kNavy, kNavyLight],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: _Constrained(
          padding: EdgeInsets.fromLTRB(20, wide ? 56 : 36, 20, wide ? 64 : 44),
          child: wide
              ? Row(
                  children: [
                    logo,
                    const SizedBox(width: 40),
                    Expanded(child: text),
                  ],
                )
              : Column(
                  children: [logo, const SizedBox(height: 22), text],
                ),
        ),
      ),
    );
  }
}

class _CtaButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;

  const _CtaButton({
    required this.label,
    required this.icon,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final padding = const EdgeInsets.symmetric(horizontal: 26, vertical: 16);
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(30),
    );
    final labelWidget = Text(
      label,
      style: GoogleFonts.cairo(fontSize: 16, fontWeight: FontWeight.bold),
    );
    final iconWidget = FaIcon(icon, size: 18, color: filled ? kNavy : kGold);

    if (filled) {
      return ElevatedButton.icon(
        onPressed: onTap,
        icon: iconWidget,
        label: labelWidget,
        style: ElevatedButton.styleFrom(
          backgroundColor: kGold,
          foregroundColor: kNavy,
          elevation: 0,
          padding: padding,
          shape: shape,
        ),
      );
    }
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: iconWidget,
      label: labelWidget,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: const BorderSide(color: kGold, width: 1.5),
        padding: padding,
        shape: shape,
      ),
    );
  }
}

// ==================================================================
// SECTION WRAPPER
// ==================================================================
class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? action;

  const _Section({required this.title, required this.child, this.action});

  @override
  Widget build(BuildContext context) {
    return _Constrained(
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 5,
                height: 28,
                decoration: BoxDecoration(
                  color: kGold,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.cairo(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    color: kNavy,
                  ),
                ),
              ),
              if (action != null) action!,
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

// ==================================================================
// ABOUT (only facts that exist in the app: owner, address)
// ==================================================================
class _About extends StatelessWidget {
  const _About();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'شركة متخصصة في أعمال الرخام والتشطيبات واللاندسكيب.',
            style: GoogleFonts.cairo(
              fontSize: 16,
              height: 1.8,
              color: const Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 16),
          const _FactRow(
            icon: Icons.person_outline,
            label: 'صاحب الشركة',
            value: 'م/ شعبان محمد فضالي',
          ),
          const SizedBox(height: 10),
          const _FactRow(
            icon: Icons.location_on_outlined,
            label: 'العنوان',
            value: 'الشيخ زايد - محور المهندس شريف إسماعيل',
          ),
        ],
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _FactRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: kGold.withOpacity(.15),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: kNavy, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.cairo(fontSize: 12, color: Colors.grey),
              ),
              Text(
                value,
                style: GoogleFonts.cairo(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: kNavy,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

BoxDecoration _cardDecoration() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: kGold.withOpacity(.25)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(.06),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    );

// ==================================================================
// SERVICES
// ==================================================================
class _Services extends StatelessWidget {
  const _Services();

  @override
  Widget build(BuildContext context) {
    final items = <_ServiceItem>[
      _ServiceItem(
        title: 'خامات الرخام',
        subtitle: 'استعرض أنواع وخامات الرخام',
        icon: Icons.diamond_outlined,
        onTap: () => _open(context, const MarbleGalleryPage()),
      ),
      _ServiceItem(
        title: 'طرق التركيب والتشطيب',
        subtitle: 'شاهد طرق التركيب المختلفة',
        icon: Icons.construction_outlined,
        onTap: () => _open(context, const ConstructionGalleryPage()),
      ),
      _ServiceItem(
        title: 'المشروعات والمواقع',
        subtitle: 'أعمال منفذة في مواقع مختلفة',
        icon: Icons.apartment_outlined,
        onTap: () => _open(context, const LocationsGalleryPage()),
      ),
    ];

    return LayoutBuilder(
      builder: (context, c) {
        final int cols = c.maxWidth >= 800 ? 3 : 1;
        const double gap = 16;
        final double w = (c.maxWidth - gap * (cols - 1)) / cols;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final it in items) SizedBox(width: w, child: it),
          ],
        );
      },
    );
  }
}

class _ServiceItem extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _ServiceItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(20),
          decoration: _cardDecoration(),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: const BoxDecoration(
                  color: kNavy,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: kGold, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.cairo(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: kNavy,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: GoogleFonts.cairo(
                        fontSize: 12.5,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_back_ios_new, size: 16, color: kGold),
            ],
          ),
        ),
      ),
    );
  }
}

// ==================================================================
// FEATURED WORK (live from Firestore: locations_gallery)
// ==================================================================
class _FeaturedWork extends StatelessWidget {
  const _FeaturedWork();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('locations_gallery')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 220,
            child: Center(child: CircularProgressIndicator(color: kGold)),
          );
        }
        if (snapshot.hasError || !snapshot.hasData) {
          return const SizedBox.shrink();
        }

        final List<_Featured> items = [];
        for (final doc in snapshot.data!.docs) {
          final data = doc.data() as Map<String, dynamic>;
          final name = data['name']?.toString() ?? 'بدون اسم';
          final images =
              data['images'] is List ? List<dynamic>.from(data['images']) : [];
          if (images.isEmpty) continue;
          items.add(_Featured(name, images.map((e) => e.toString()).toList()));
          if (items.length >= 8) break;
        }

        if (items.isEmpty) return const SizedBox.shrink();

        return SizedBox(
          height: 230,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, i) {
              final it = items[i];
              return GestureDetector(
                onTap: () => _open(
                  context,
                  FullScreenImagePage(
                    name: it.name,
                    images: it.images,
                    initialIndex: 0,
                  ),
                ),
                child: Container(
                  width: 280,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(.12),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        CachedNetworkImage(
                          imageUrl: it.images.first,
                          fit: BoxFit.cover,
                          memCacheWidth: 600,
                          placeholder: (_, __) =>
                              Container(color: Colors.grey.shade200),
                          errorWidget: (_, __, ___) => Container(
                            color: Colors.grey.shade200,
                            child: const Icon(Icons.broken_image_outlined),
                          ),
                        ),
                        Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.fromLTRB(14, 30, 14, 12),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [
                                  Colors.transparent,
                                  kNavy.withOpacity(.92),
                                ],
                              ),
                            ),
                            child: Text(
                              it.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.cairo(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _Featured {
  final String name;
  final List<String> images;
  _Featured(this.name, this.images);
}

// ==================================================================
// CALL BANNER
// ==================================================================
class _CallBanner extends StatelessWidget {
  const _CallBanner();

  @override
  Widget build(BuildContext context) {
    return _Constrained(
      padding: const EdgeInsets.fromLTRB(20, 44, 20, 0),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 30),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: const LinearGradient(
            colors: [kNavy, kNavyLight],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
          border: Border.all(color: kGold, width: 1.5),
        ),
        child: Column(
          children: [
            Text(
              'عندك مشروع؟ كلمنا',
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'تواصل معنا مباشرة بالاتصال أو واتساب',
              textAlign: TextAlign.center,
              style: GoogleFonts.cairo(
                fontSize: 14,
                color: Colors.white.withOpacity(.85),
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                _CtaButton(
                  label: 'اتصل بنا',
                  icon: FontAwesomeIcons.phone,
                  filled: true,
                  onTap: () => _call(kMainPhone),
                ),
                _CtaButton(
                  label: 'واتساب',
                  icon: FontAwesomeIcons.whatsapp,
                  filled: false,
                  onTap: () => _whatsapp(kMainPhone),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => _open(context, const ContactPage()),
              child: Text(
                'كل أرقام التواصل والعنوان',
                style: GoogleFonts.cairo(
                  color: kGold,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==================================================================
// FOOTER
// ==================================================================
class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 36, 20, 28),
      child: Column(
        children: [
          Text(
            kCompanyEn,
            textDirection: TextDirection.ltr,
            style: GoogleFonts.lato(
              fontSize: 13,
              color: kNavy,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '© ${DateTime.now().year} جميع الحقوق محفوظة',
            style: GoogleFonts.cairo(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
