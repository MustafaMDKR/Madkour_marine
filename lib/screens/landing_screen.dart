import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/service_request_provider.dart';
import '../localization/app_localizations.dart';
import '../widgets/service_request_form.dart';
import 'login_screen.dart'; // Add this import

class LandingScreen extends StatefulWidget {
  const LandingScreen({super.key});

  @override
  State<LandingScreen> createState() => _LandingScreenState();
}

class _LandingScreenState extends State<LandingScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _navigateToLogin(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final localizations = AppLocalizations.of(context)!;

    return Directionality(
      textDirection: languageProvider.isRTL ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: CustomScrollView(
          controller: _scrollController,
          slivers: [
            // App Bar
            _buildAppBar(context, languageProvider, localizations),
            
            // Hero Section
            _buildHeroSection(context, localizations),
            
            // Services Section
            _buildServicesSection(context, localizations),
            
            // About Section
            _buildAboutSection(context, localizations),
            
            // Contact Section with Form
            _buildContactSection(context, localizations),
            
            // Footer
            _buildFooter(context, localizations),
          ],
        ),
      ),
    );
  }

  SliverAppBar _buildAppBar(BuildContext context, LanguageProvider languageProvider, AppLocalizations localizations) {
    return SliverAppBar(
      expandedHeight: 120,
      floating: false,
      pinned: true,
      flexibleSpace: FlexibleSpaceBar(
        title: Text(
          'Madkour Marine Engineering Solutions',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                const Color(0xFF0066CC),
                const Color(0xFF00A8E8),
              ],
            ),
          ),
        ),
      ),
      actions: [
        // Admin Login Button
        Padding(
          padding: const EdgeInsets.only(right: 8.0),
          child: IconButton(
            icon: const Icon(Icons.admin_panel_settings, color: Colors.white),
            onPressed: () => _navigateToLogin(context),
            tooltip: 'Admin Login',
          ),
        ),
        // Language Switch
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Row(
            children: [
              const Icon(Icons.language, color: Colors.white),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: languageProvider.currentLocale.languageCode,
                dropdownColor: const Color(0xFF1A2B4C),
                style: const TextStyle(color: Colors.white),
                underline: const SizedBox(),
                onChanged: (String? newValue) {
                  if (newValue != null) {
                    languageProvider.switchLanguage(newValue);
                  }
                },
                items: [
                  DropdownMenuItem(
                    value: 'en',
                    child: Text('English'),
                  ),
                  DropdownMenuItem(
                    value: 'ar',
                    child: Text('العربية'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ... Keep all the existing methods (hero section, services section, etc.) exactly the same ...
  // _buildHeroSection, _buildServicesSection, _buildAboutSection, _buildContactSection, _buildFooter
  // These remain unchanged from the previous implementation

  SliverToBoxAdapter _buildHeroSection(BuildContext context, AppLocalizations localizations) {
    return SliverToBoxAdapter(
      child: Container(
        height: 500,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF0066CC),
              const Color(0xFF00A8E8),
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: 0,
              bottom: 0,
              child: Opacity(
                opacity: 0.1,
                child: Icon(
                  Icons.anchor,
                  size: 300,
                  color: Colors.white,
                ),
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.engineering,
                      size: 80,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      localizations.translate('welcome'),
                      style: const TextStyle(
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      localizations.translate('company_description'),
                      style: const TextStyle(
                        fontSize: 18,
                        color: Colors.white70,
                        height: 1.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            _scrollController.animateTo(
                              _scrollController.position.maxScrollExtent - 200,
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeInOut,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF0066CC),
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: Text(
                            localizations.translate('send_request'),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        OutlinedButton(
                          onPressed: () {
                            _scrollController.animateTo(
                              600,
                              duration: const Duration(milliseconds: 500),
                              curve: Curves.easeInOut,
                            );
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white),
                            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: Text(
                            localizations.translate('services'),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    // Add Admin Login hint
                    TextButton(
                      onPressed: () => _navigateToLogin(context),
                      child: const Text(
                        'Admin Login',
                        style: TextStyle(
                          color: Colors.white70,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ... Keep all other existing methods exactly as they were ...
  // _buildServicesSection, _buildAboutSection, _buildContactSection, _buildFooter
  // These should remain unchanged from the previous implementation

  SliverToBoxAdapter _buildServicesSection(BuildContext context, AppLocalizations localizations) {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
        color: Colors.grey.shade50,
        child: Column(
          children: [
            Text(
              localizations.translate('services'),
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0066CC),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 80,
              height: 3,
              color: const Color(0xFF00A8E8),
            ),
            const SizedBox(height: 48),
            Wrap(
              spacing: 24,
              runSpacing: 24,
              alignment: WrapAlignment.center,
              children: [
                _buildServiceCard(
                  context,
                  Icons.build,
                  'Marine Repairs',
                  'Comprehensive repair services for marine vessels and equipment',
                  'خدمات الإصلاح الشاملة للسفن والمعدات البحرية',
                ),
                _buildServiceCard(
                  context,
                  Icons.engineering,
                  'Technical Solutions',
                  'Advanced engineering solutions for marine challenges',
                  'حلول هندسية متقدمة للتحديات البحرية',
                ),
                _buildServiceCard(
                  context,
                  Icons.support,
                  'Maintenance',
                  'Regular and preventive maintenance services',
                  'خدمات الصيانة الدورية والوقائية',
                ),
                _buildServiceCard(
                  context,
                  Icons.construction,
                  'Installation',
                  'Professional installation of marine equipment',
                  'التثبيت الاحترافي للمعدات البحرية',
                ),
                _buildServiceCard(
                  context,
                  Icons.analytics,
                  'Consulting',
                  'Expert marine engineering consulting services',
                  'خدمات الاستشارات الهندسية البحرية المتخصصة',
                ),
                _buildServiceCard(
                  context,
                  Icons.security,
                  'Safety Systems',
                  'Marine safety system implementation and maintenance',
                  'تنفيذ وصيانة أنظمة السلامة البحرية',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildServiceCard(BuildContext context, IconData icon, String titleEn, String descriptionEn, String descriptionAr) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    
    return Container(
      width: 300,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFF0066CC).withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 30,
              color: const Color(0xFF0066CC),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            titleEn,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0066CC),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            languageProvider.isArabic ? descriptionAr : descriptionEn,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey.shade700,
              height: 1.5,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  SliverToBoxAdapter _buildAboutSection(BuildContext context, AppLocalizations localizations) {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              flex: 1,
              child: Container(
                height: 400,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  image: const DecorationImage(
                    image: NetworkImage('https://images.unsplash.com/photo-1544551763-46a013bb70d5?ixlib=rb-4.0.3&auto=format&fit=crop&w=1000&q=80'),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 60),
            Expanded(
              flex: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'About Our Company',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0066CC),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: 80,
                    height: 3,
                    color: const Color(0xFF00A8E8),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Based in Alexandria, Egypt - the pearl of the Mediterranean, we are a leading marine engineering solutions provider with years of experience in serving the maritime industry.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade700,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Our strategic location in Alexandria allows us to efficiently serve clients across the Mediterranean region with quick response times and local expertise.',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade700,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      _buildStatItem('50+', 'Projects Completed'),
                      const SizedBox(width: 30),
                      _buildStatItem('15+', 'Expert Engineers'),
                      const SizedBox(width: 30),
                      _buildStatItem('24/7', 'Support'),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFF0066CC),
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  SliverToBoxAdapter _buildContactSection(BuildContext context, AppLocalizations localizations) {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
        color: Colors.grey.shade50,
        child: Column(
          children: [
            Text(
              localizations.translate('contact_us'),
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0066CC),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              width: 80,
              height: 3,
              color: const Color(0xFF00A8E8),
            ),
            const SizedBox(height: 48),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildContactInfoItem(
                        Icons.location_on,
                        'Address',
                        'Alexandria, Egypt\nMediterranean Sea Port',
                        'الإسكندرية، مصر\nميناء البحر المتوسط',
                      ),
                      const SizedBox(height: 24),
                      _buildContactInfoItem(
                        Icons.phone,
                        'Phone',
                        '+20 123 456 7890',
                        '+20 123 456 7890',
                      ),
                      const SizedBox(height: 24),
                      _buildContactInfoItem(
                        Icons.email,
                        'Email',
                        'info@marine-engineering.com',
                        'info@marine-engineering.com',
                      ),
                      const SizedBox(height: 24),
                      _buildContactInfoItem(
                        Icons.access_time,
                        'Working Hours',
                        '24/7 Emergency Services\nMon-Fri: 8:00 AM - 6:00 PM',
                        'خدمات الطوارئ 24/7\nالإثنين-الجمعة: 8:00 ص - 6:00 م',
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 60),
                Expanded(
                  flex: 1,
                  child: ServiceRequestForm(),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContactInfoItem(IconData icon, String titleEn, String contentEn, String contentAr) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: const Color(0xFF0066CC).withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: const Color(0xFF0066CC),
            size: 24,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titleEn,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0066CC),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                languageProvider.isArabic ? contentAr : contentEn,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade700,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  SliverToBoxAdapter _buildFooter(BuildContext context, AppLocalizations localizations) {
    return SliverToBoxAdapter(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
        color: const Color(0xFF1A2B4C),
        child: Column(
          children: [
            const Text(
              'Marine Engineering Solutions',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Alexandria, Egypt - Your Trusted Marine Partner',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white70,
              ),
            ),
            const SizedBox(height: 24),
            Container(
              width: 1,
              height: 20,
              color: Colors.white30,
            ),
            const SizedBox(height: 24),
            Text(
              '© 2024 Marine Engineering Solutions. All rights reserved.',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white54,
              ),
            ),
            const SizedBox(height: 16),
            // Add admin login link in footer
            TextButton(
              onPressed: () => _navigateToLogin(context),
              child: const Text(
                'Admin Access',
                style: TextStyle(
                  color: Colors.white70,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}