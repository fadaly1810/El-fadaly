import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

const Color _kNavy = Color(0xFF0B1F3A);
const Color _kGold = Color(0xFFC9A45C);
const Color _kBg = Color(0xFFF4F5F7);

// ============================================================
// بيانات التواصل - عدّلها من هنا فقط
// ============================================================
const String _kPhoneNumber = '01099657323';
const String _kWhatsAppNumber = '201099657323';
const String _kAddress = 'الشيخ زايد - محور المهندس شريف إسماعيل';

// ضع لينك صفحة الفيسبوك هنا ليظهر زرارها
const String _kFacebookUrl = '';

class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  final TextEditingController _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _call() async {
    final Uri uri = Uri(scheme: 'tel', path: _kPhoneNumber);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _openWhatsApp([String? message]) async {
    final String text =
        (message == null || message.trim().isEmpty)
            ? ''
            : '?text=${Uri.encodeComponent(message.trim())}';

    final Uri uri = Uri.parse('https://wa.me/$_kWhatsAppNumber$text');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  Future<void> _openFacebook() async {
    if (_kFacebookUrl.isEmpty) return;
    await launchUrl(
      Uri.parse(_kFacebookUrl),
      mode: LaunchMode.externalApplication,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kBg,

      appBar: AppBar(
        backgroundColor: _kNavy,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        title: Column(
          children: [
            Text(
              'تواصل معنا',
              style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
            ),
            Container(
              margin: const EdgeInsets.only(top: 4),
              width: 42,
              height: 3,
              decoration: BoxDecoration(
                color: _kGold,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),

      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),

          child: ListView(
            padding: const EdgeInsets.all(16),

            children: [
              // ================================================
              // HEADER CARD
              // ================================================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: _kNavy,
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Column(
                  children: [
                    Container(
                      width: 70,
                      height: 70,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: _kGold, width: 2),
                      ),
                      child: const Icon(
                        Icons.headset_mic_outlined,
                        color: _kGold,
                        size: 34,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'عندك مشروع؟ كلمنا',
                      style: GoogleFonts.cairo(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      'فريقنا جاهز للرد على استفساراتك',
                      style: GoogleFonts.cairo(
                        fontSize: 13,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ================================================
              // CALL + WHATSAPP + FACEBOOK
              // ================================================
              Row(
                children: [
                  Expanded(
                    child: _ContactActionCard(
                      icon: Icons.phone_outlined,
                      label: 'اتصل بنا',
                      value: _kPhoneNumber,
                      onTap: _call,
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: _ContactActionCard(
                      icon: FontAwesomeIcons.whatsapp,
                      label: 'واتساب',
                      value: 'ابدأ محادثة',
                      onTap: () => _openWhatsApp(),
                    ),
                  ),

                  if (_kFacebookUrl.isNotEmpty) ...[
                    const SizedBox(width: 12),
                    Expanded(
                      child: _ContactActionCard(
                        icon: FontAwesomeIcons.facebookF,
                        label: 'فيسبوك',
                        value: 'تابعنا',
                        onTap: _openFacebook,
                      ),
                    ),
                  ],
                ],
              ),

              const SizedBox(height: 16),

              // ================================================
              // ADDRESS
              // ================================================
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: _kNavy.withOpacity(.06),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),

                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: _kGold.withOpacity(.15),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.location_on_outlined,
                        color: _kNavy,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'العنوان',
                            style: GoogleFonts.cairo(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: _kNavy,
                            ),
                          ),
                          Text(
                            _kAddress,
                            style: GoogleFonts.cairo(
                              fontSize: 13,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ================================================
              // WHATSAPP MESSAGE COMPOSER
              // ================================================
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: _kNavy.withOpacity(.06),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),

                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'اكتب استفسارك',
                      style: GoogleFonts.cairo(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: _kNavy,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      'هيفتح واتساب برسالتك جاهزة للإرسال',
                      style: GoogleFonts.cairo(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),

                    const SizedBox(height: 12),

                    TextField(
                      controller: _messageController,
                      maxLines: 4,
                      style: GoogleFonts.cairo(fontSize: 14),
                      decoration: InputDecoration(
                        hintText: 'مثال: عايز استفسر عن أسعار تركيب الرخام...',
                        hintStyle: GoogleFonts.cairo(
                          fontSize: 13,
                          color: Colors.grey.shade400,
                        ),
                        filled: true,
                        fillColor: _kBg,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () =>
                            _openWhatsApp(_messageController.text),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _kNavy,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(FontAwesomeIcons.whatsapp),
                        label: Text(
                          'إرسال عبر واتساب',
                          style: GoogleFonts.cairo(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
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

class _ContactActionCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _ContactActionCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),

      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),

        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: _kNavy.withOpacity(.06),
                blurRadius: 12,
                offset: const Offset(0, 5),
              ),
            ],
          ),

          child: Column(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: _kGold.withOpacity(.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: _kNavy, size: 22),
              ),

              const SizedBox(height: 10),

              Text(
                label,
                style: GoogleFonts.cairo(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: _kNavy,
                ),
              ),

              const SizedBox(height: 2),

              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textDirection: TextDirection.ltr,
                style: GoogleFonts.cairo(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
