import 'dart:ui' show ImageFilter;

import 'package:animate_do/animate_do.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../utils/file_download.dart';

// ─── DATA MODELS ─────────────────────────────────────────────────────────────

class _Exp {
  final String title;
  final String company;
  final String location;
  final String period;
  final bool current;
  final List<String> bullets;
  final List<String> tech;
  const _Exp({
    required this.title,
    required this.company,
    required this.location,
    required this.period,
    required this.bullets,
    this.current = false,
    this.tech = const [],
  });
}

class _App {
  final String title;
  final String description;
  final String image;
  final List<String> tech;
  final String? playStore;
  final String? appStore;
  final String? website;
  final bool whiteLabel;
  final bool integratedPartner;
  const _App({
    required this.title,
    required this.description,
    required this.image,
    required this.tech,
    this.playStore,
    this.appStore,
    this.website,
    this.whiteLabel = false,
    this.integratedPartner = false,
  });
}

class _Project {
  final String title;
  final String description;
  final String image;
  final String github;
  final String? demo;
  // A recorded demo (GIF asset) for apps that can't run in a browser,
  // e.g. native Bluetooth. Shown in a dialog as "Watch demo".
  final String? demoGif;
  final List<String> tech;
  final List<String> bullets;
  final bool featured;
  const _Project({
    required this.title,
    required this.description,
    required this.image,
    required this.github,
    this.demo,
    this.demoGif,
    required this.tech,
    this.bullets = const [],
    this.featured = false,
  });
}

class _SkillGroup {
  final String title;
  final IconData icon;
  final List<String> items;
  const _SkillGroup(this.title, this.icon, this.items);
}

// ─── PAGE ────────────────────────────────────────────────────────────────────

class PortfolioHomePage extends StatefulWidget {
  const PortfolioHomePage({super.key});

  @override
  State<PortfolioHomePage> createState() => _PortfolioHomePageState();
}

class _PortfolioHomePageState extends State<PortfolioHomePage> {
  bool isFrench = false;
  bool isDarkMode = false;

  static const String email = 'abircherif212@gmail.com';
  static const String githubUrl = 'https://github.com/abir739';
  static const String linkedinUrl =
      'https://www.linkedin.com/in/abir-cherif-dev/';
  // CV files live in assets/pdf/ (served by Flutter web under assets/assets/pdf/).
  static const String cvEnglishFile = 'Abir_Cherif_Mobile_Software_Engineer_EN.pdf';
  static const String cvFrenchFile = 'Abir_Cherif_Developpeuse_Mobile_FR.pdf';
  static const String _siteUrl = 'https://abir739.github.io/MyPortfolio/';
  static const String portfolioUrl =
      'https://abir739.github.io/MyPortfolio/portfolio.html';

  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _scrollController = ScrollController();
  final Map<String, GlobalKey> _keys = {
    for (final id in [
      'home',
      'about',
      'experience',
      'skills',
      'projects',
      'education',
      'contact',
    ])
      id: GlobalKey(),
  };
  final _activeSection = ValueNotifier<String>('home');
  final _progress = ValueNotifier<double>(0);
  final _showTop = ValueNotifier<bool>(false);

  // Contact form
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  bool _isSending = false;
  bool _sentSuccess = false;

  // ─── THEME TOKENS ──────────────────────────────────────────────────────────

  Color get _primary =>
      isDarkMode ? const Color(0xFFA78BFA) : const Color(0xFF6D28D9);
  Color get _accent =>
      isDarkMode ? const Color(0xFF38BDF8) : const Color(0xFF0284C7);
  Color get _bg => isDarkMode ? const Color(0xFF0B0F1E) : const Color(0xFFF6F6FB);
  Color get _surface => isDarkMode
      ? Colors.white.withOpacity(0.045)
      : Colors.white.withOpacity(0.72);
  Color get _surfaceSolid =>
      isDarkMode ? const Color(0xFF141A2E) : Colors.white;
  Color get _border => isDarkMode
      ? Colors.white.withOpacity(0.09)
      : const Color(0xFF6D28D9).withOpacity(0.09);
  Color get _text =>
      isDarkMode ? const Color(0xFFF1F5F9) : const Color(0xFF0F172A);
  Color get _sub =>
      isDarkMode ? const Color(0xFFA3AEC2) : const Color(0xFF475569);
  Color get _muted =>
      isDarkMode ? const Color(0xFF6B7891) : const Color(0xFF94A3B8);
  static const Color _green = Color(0xFF10B981);
  static const Color _partnerColor = Color(0xFFD97706);

  TextStyle _ts(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color? color,
    double? height,
    double? spacing,
  }) =>
      GoogleFonts.manrope(
        fontSize: size,
        fontWeight: weight,
        color: color ?? _text,
        height: height,
        letterSpacing: spacing,
      );

  String _tr(String en, String fr) => isFrench ? fr : en;

  // ─── LIFECYCLE ─────────────────────────────────────────────────────────────

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _activeSection.dispose();
    _progress.dispose();
    _showTop.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final pos = _scrollController.position;
    _progress.value = pos.maxScrollExtent <= 0
        ? 0
        : (pos.pixels / pos.maxScrollExtent).clamp(0.0, 1.0);
    _showTop.value = pos.pixels > 500;

    String active = 'home';
    for (final entry in _keys.entries) {
      final ctx = entry.value.currentContext;
      if (ctx == null) continue;
      final box = ctx.findRenderObject() as RenderBox?;
      if (box == null || !box.attached) continue;
      final dy = box.localToGlobal(Offset.zero).dy;
      if (dy <= 160) active = entry.key;
    }
    if (pos.pixels >= pos.maxScrollExtent - 4) active = 'contact';
    _activeSection.value = active;
  }

  void _scrollTo(String id) {
    final ctx = _keys[id]?.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 750),
      curve: Curves.easeInOutCubic,
    );
  }

  // ─── ACTIONS ───────────────────────────────────────────────────────────────

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    try {
      if (kIsWeb) {
        await launchUrl(
          uri,
          mode: LaunchMode.platformDefault,
          webOnlyWindowName: url.startsWith('mailto:') ? '_self' : '_blank',
        );
      } else {
        if (!await canLaunchUrl(uri)) throw 'Cannot launch $url';
        await launchUrl(
          uri,
          mode: url.startsWith('mailto:')
              ? LaunchMode.platformDefault
              : LaunchMode.externalApplication,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_tr('Could not open link', "Impossible d'ouvrir le lien")),
            backgroundColor: Colors.red,
          ),
        );
      }
      if (kDebugMode) print('Error launching URL: $e');
    }
  }

  String get _cvFile => isFrench ? cvFrenchFile : cvEnglishFile;

  /// Same-origin URL on web (needed for downloads), the live site elsewhere.
  String get _cvUrl {
    final path = Uri.encodeFull('assets/assets/pdf/$_cvFile');
    return kIsWeb ? Uri.base.resolve(path).toString() : '$_siteUrl$path';
  }

  /// Opens the CV in a new browser tab so it can be read without saving it.
  void _viewCV() => _launchUrl(_cvUrl);

  /// Saves the CV to the visitor's device (falls back to opening it).
  void _downloadCV() {
    if (!downloadFile(_cvUrl, _cvFile)) _launchUrl(_cvUrl);
  }

  Future<void> _sendMessage() async {
    final name = _nameController.text.trim();
    final from = _emailController.text.trim();
    final subject = _subjectController.text.trim();
    final message = _messageController.text.trim();

    if (name.isEmpty || from.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(_tr('Please fill in your name, email and message.',
            'Veuillez renseigner votre nom, email et message.')),
        backgroundColor: Colors.red,
      ));
      return;
    }

    setState(() => _isSending = true);
    final body = 'From: $name <$from>\n\n$message';
    await _launchUrl(
      'mailto:$email?subject=${Uri.encodeComponent(subject.isEmpty ? 'Portfolio Contact' : subject)}&body=${Uri.encodeComponent(body)}',
    );
    _nameController.clear();
    _emailController.clear();
    _subjectController.clear();
    _messageController.clear();
    setState(() {
      _isSending = false;
      _sentSuccess = true;
    });
    await Future.delayed(const Duration(seconds: 3));
    if (mounted) setState(() => _sentSuccess = false);
  }

  // ─── BUILD ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 900;

    return Theme(
      data: (isDarkMode ? ThemeData.dark() : ThemeData.light()).copyWith(
        scaffoldBackgroundColor: _bg,
        primaryColor: _primary,
        colorScheme: (isDarkMode
                ? const ColorScheme.dark()
                : const ColorScheme.light())
            .copyWith(primary: _primary, secondary: _accent),
        textSelectionTheme: TextSelectionThemeData(cursorColor: _primary),
      ),
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: _bg,
        endDrawer: isMobile ? _buildDrawer() : null,
        body: Stack(
          children: [
            Positioned.fill(child: _buildBackdrop()),
            SingleChildScrollView(
              controller: _scrollController,
              child: Column(
                children: [
                  const SizedBox(height: 72),
                  _buildHero(isMobile),
                  _buildAbout(),
                  _buildExperience(),
                  _buildSkills(),
                  _buildProjects(),
                  _buildEducation(),
                  _buildContact(),
                  _buildFooter(),
                ],
              ),
            ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _buildNavBar(isMobile),
            ),
          ],
        ),
        floatingActionButton: ValueListenableBuilder<bool>(
          valueListenable: _showTop,
          builder: (_, show, __) => AnimatedScale(
            scale: show ? 1 : 0,
            duration: const Duration(milliseconds: 200),
            child: FloatingActionButton.small(
              onPressed: () => _scrollTo('home'),
              backgroundColor: _primary,
              foregroundColor: Colors.white,
              elevation: 2,
              tooltip: _tr('Back to top', 'Haut de page'),
              child: const Icon(Icons.arrow_upward_rounded),
            ),
          ),
        ),
      ),
    );
  }

  // ─── BACKDROP ──────────────────────────────────────────────────────────────

  Widget _blob(double size, Color color) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withOpacity(0)]),
        ),
      );

  Widget _buildBackdrop() {
    return IgnorePointer(
      child: Stack(
        children: [
          Positioned(
            top: -180,
            left: -160,
            child: _blob(560, _primary.withOpacity(isDarkMode ? 0.20 : 0.13)),
          ),
          Positioned(
            top: 120,
            right: -200,
            child: _blob(620, _accent.withOpacity(isDarkMode ? 0.14 : 0.11)),
          ),
          Positioned(
            bottom: -240,
            left: 120,
            child: _blob(
              640,
              const Color(0xFFEC4899).withOpacity(isDarkMode ? 0.08 : 0.06),
            ),
          ),
        ],
      ),
    );
  }

  // ─── NAVBAR ────────────────────────────────────────────────────────────────

  List<(String, String)> get _navItems => [
        ('about', _tr('About', 'À propos')),
        ('experience', _tr('Experience', 'Expérience')),
        ('skills', _tr('Skills', 'Compétences')),
        ('projects', _tr('Projects', 'Projets')),
        ('contact', 'Contact'),
      ];

  Widget _buildNavBar(bool isMobile) {
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: Container(
          decoration: BoxDecoration(
            color: _bg.withOpacity(0.72),
            border: Border(bottom: BorderSide(color: _border)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 70,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      child: Row(
                        children: [
                          InkWell(
                            onTap: () => _scrollTo('home'),
                            borderRadius: BorderRadius.circular(30),
                            child: Row(
                              children: [
                                Container(
                                  width: 38,
                                  height: 38,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    gradient: LinearGradient(
                                      colors: [_primary, _accent],
                                    ),
                                  ),
                                  child: Text(
                                    'AC',
                                    style: _ts(13,
                                        weight: FontWeight.w800,
                                        color: Colors.white),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'Abir Cherif',
                                  style: _ts(17, weight: FontWeight.w700),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          if (!isMobile)
                            ValueListenableBuilder<String>(
                              valueListenable: _activeSection,
                              builder: (_, active, __) => Row(
                                children: _navItems
                                    .map((e) => _navLink(e.$1, e.$2, active))
                                    .toList(),
                              ),
                            ),
                          const SizedBox(width: 8),
                          _iconAction(
                            child: Text(
                              isFrench ? 'EN' : 'FR',
                              style: _ts(13, weight: FontWeight.w700),
                            ),
                            tooltip: isFrench ? 'English' : 'Français',
                            onTap: () => setState(() => isFrench = !isFrench),
                          ),
                          _iconAction(
                            child: Icon(
                              isDarkMode
                                  ? Icons.light_mode_outlined
                                  : Icons.dark_mode_outlined,
                              size: 20,
                              color: _text,
                            ),
                            tooltip: isDarkMode
                                ? _tr('Light mode', 'Mode clair')
                                : _tr('Dark mode', 'Mode sombre'),
                            onTap: () =>
                                setState(() => isDarkMode = !isDarkMode),
                          ),
                          if (!isMobile) ...[
                            const SizedBox(width: 10),
                            _filledButton(
                              _tr("Let's talk", 'Parlons-en'),
                              Icons.waving_hand_outlined,
                              () => _scrollTo('contact'),
                              compact: true,
                            ),
                          ] else
                            _iconAction(
                              child: Icon(Icons.menu_rounded, color: _text),
                              tooltip: 'Menu',
                              onTap: () =>
                                  _scaffoldKey.currentState?.openEndDrawer(),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              ValueListenableBuilder<double>(
                valueListenable: _progress,
                builder: (_, p, __) => Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: p,
                    child: Container(
                      height: 2,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: [_primary, _accent]),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navLink(String id, String label, String active) {
    final selected = id == active;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: InkWell(
        onTap: () => _scrollTo(id),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: _ts(
                  14,
                  weight: selected ? FontWeight.w700 : FontWeight.w500,
                  color: selected ? _primary : _sub,
                ),
              ),
              const SizedBox(height: 4),
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 2,
                width: selected ? 22 : 0,
                decoration: BoxDecoration(
                  color: _primary,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _iconAction({
    required Widget child,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(width: 40, height: 40, child: Center(child: child)),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: _surfaceSolid,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.white,
                  backgroundImage: AssetImage('assets/images/img2.png'),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Abir Cherif',
                          style: _ts(16, weight: FontWeight.w700)),
                      Text(
                        _tr('Mobile Software Engineer',
                            'Développeuse Mobile'),
                        style: _ts(12, color: _sub),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ..._navItems.map(
              (e) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(e.$2, style: _ts(15, weight: FontWeight.w600)),
                trailing: Icon(Icons.chevron_right_rounded, color: _muted),
                onTap: () {
                  Navigator.pop(context);
                  Future.delayed(
                    const Duration(milliseconds: 250),
                    () => _scrollTo(e.$1),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            _filledButton(
              _tr('View CV', 'Voir le CV'),
              Icons.visibility_outlined,
              _viewCV,
            ),
            const SizedBox(height: 10),
            _outlineButton(
              _tr('Download CV', 'Télécharger le CV'),
              Icons.download_rounded,
              _downloadCV,
            ),
            const SizedBox(height: 10),
            _outlineButton(
              'Portfolio PDF',
              Icons.picture_as_pdf_outlined,
              () => _launchUrl(portfolioUrl),
            ),
          ],
        ),
      ),
    );
  }

  // ─── SHARED UI ─────────────────────────────────────────────────────────────

  Widget _section({
    required String id,
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    return Container(
      key: _keys[id],
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 84, 20, 8),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: [_primary, _accent]),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(height: 14),
              Text(title, style: _ts(32, weight: FontWeight.w800, spacing: -0.5)),
              if (subtitle != null) ...[
                const SizedBox(height: 6),
                Text(subtitle, style: _ts(15, color: _sub)),
              ],
              const SizedBox(height: 32),
              child,
            ],
          ),
        ),
      ),
    );
  }

  Widget _glass({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(24),
    double radius = 20,
  }) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: isDarkMode
                ? Colors.black.withOpacity(0.25)
                : const Color(0xFF4C1D95).withOpacity(0.06),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _chip(String label, {Color? color}) {
    final c = color ?? _primary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
      decoration: BoxDecoration(
        color: c.withOpacity(isDarkMode ? 0.14 : 0.08),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: c.withOpacity(0.18)),
      ),
      child: Text(label, style: _ts(12, weight: FontWeight.w600, color: c)),
    );
  }

  Widget _chips(List<String> items, {Color? color}) => Wrap(
        spacing: 7,
        runSpacing: 7,
        children: items.map((e) => _chip(e, color: color)).toList(),
      );

  Widget _filledButton(
    String label,
    IconData icon,
    VoidCallback onTap, {
    bool compact = false,
  }) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: compact ? 16 : 18),
      label: Text(label, style: _ts(compact ? 13 : 14, weight: FontWeight.w700, color: Colors.white)),
      style: ElevatedButton.styleFrom(
        backgroundColor: _primary,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 18 : 22,
          vertical: compact ? 12 : 16,
        ),
        shape: const StadiumBorder(),
      ),
    );
  }

  Widget _outlineButton(String label, IconData icon, VoidCallback onTap) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18, color: _text),
      label: Text(label, style: _ts(14, weight: FontWeight.w600)),
      style: OutlinedButton.styleFrom(
        backgroundColor: _surface,
        side: BorderSide(color: _border, width: 1.2),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 16),
        shape: const StadiumBorder(),
      ),
    );
  }

  Widget _circleIcon(Widget child, String tooltip, VoidCallback onTap) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _surface,
            border: Border.all(color: _border),
          ),
          child: child,
        ),
      ),
    );
  }

  /// Responsive grid: 1–3 columns depending on available width.
  Widget _grid(
    List<Widget> children, {
    double minItemWidth = 300,
    double gap = 20,
    int maxCols = 3,
  }) {
    return LayoutBuilder(builder: (context, c) {
      final cols =
          ((c.maxWidth + gap) ~/ (minItemWidth + gap)).clamp(1, maxCols);
      final itemWidth = (c.maxWidth - gap * (cols - 1)) / cols;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: children
            .map((w) => SizedBox(width: itemWidth, child: w))
            .toList(),
      );
    });
  }

  // ─── HERO ──────────────────────────────────────────────────────────────────

  Widget _buildHero(bool isMobile) {
    final text = Column(
      crossAxisAlignment:
          isMobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        FadeInUp(
          duration: const Duration(milliseconds: 600),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: _green.withOpacity(0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: const BoxDecoration(
                    color: _green,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _tr('Available for new opportunities',
                      'Disponible pour de nouvelles opportunités'),
                  style: _ts(12, weight: FontWeight.w700, color: _green),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        FadeInUp(
          duration: const Duration(milliseconds: 700),
          child: Text(
            _tr("Hi, I'm", 'Bonjour, je suis'),
            style: _ts(16, weight: FontWeight.w600, color: _accent),
          ),
        ),
        const SizedBox(height: 6),
        FadeInUp(
          duration: const Duration(milliseconds: 750),
          child: ShaderMask(
            shaderCallback: (r) =>
                LinearGradient(colors: [_primary, _accent]).createShader(r),
            child: Text(
              'Abir Cherif',
              style: _ts(
                isMobile ? 46 : 64,
                weight: FontWeight.w800,
                color: Colors.white,
                height: 1.05,
                spacing: -1.5,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        FadeInUp(
          duration: const Duration(milliseconds: 800),
          child: Text(
            _tr('Mobile Software Engineer · Flutter · Kotlin',
                'Développeuse Mobile · Flutter · Kotlin'),
            textAlign: isMobile ? TextAlign.center : TextAlign.start,
            style: _ts(isMobile ? 18 : 21, weight: FontWeight.w700),
          ),
        ),
        const SizedBox(height: 14),
        FadeInUp(
          duration: const Duration(milliseconds: 850),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Text(
              _tr(
                'I build production Flutter apps for iOS and Android: white-label architecture, payments, design system and store releases, with AI agents in my everyday workflow.',
                "Je développe des applications Flutter en production pour iOS et Android : architecture en marque blanche, paiements, design system et publications sur les stores, avec les agents IA au quotidien.",
              ),
              textAlign: isMobile ? TextAlign.center : TextAlign.start,
              style: _ts(16, color: _sub, height: 1.65),
            ),
          ),
        ),
        const SizedBox(height: 30),
        FadeInUp(
          duration: const Duration(milliseconds: 900),
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: isMobile ? WrapAlignment.center : WrapAlignment.start,
            children: [
              _filledButton(
                _tr('View projects', 'Voir les projets'),
                Icons.arrow_downward_rounded,
                () => _scrollTo('projects'),
              ),
              _outlineButton(
                _tr('View CV', 'Voir le CV'),
                Icons.visibility_outlined,
                _viewCV,
              ),
              _outlineButton(
                _tr('Download CV', 'Télécharger le CV'),
                Icons.download_rounded,
                _downloadCV,
              ),
              _outlineButton(
                'Portfolio PDF',
                Icons.picture_as_pdf_outlined,
                () => _launchUrl(portfolioUrl),
              ),
            ],
          ),
        ),
        const SizedBox(height: 34),
        FadeInUp(
          duration: const Duration(milliseconds: 950),
          child: Wrap(
            spacing: 28,
            runSpacing: 18,
            alignment: isMobile ? WrapAlignment.center : WrapAlignment.start,
            children: [
              _stat('3+', _tr('Years of experience', "Années d'expérience")),
              _stat('3', _tr('Production apps', 'Apps en production')),
              _stat('11', _tr('Flutter packages', 'Packages Flutter')),
              _stat('<0.5%', _tr('Brand-specific code', 'Code propre à chaque marque')),
            ],
          ),
        ),
        const SizedBox(height: 26),
        FadeInUp(
          duration: const Duration(milliseconds: 1000),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _circleIcon(Icon(Icons.code_rounded, size: 20, color: _text),
                  'GitHub', () => _launchUrl(githubUrl)),
              const SizedBox(width: 10),
              _circleIcon(
                  Text('in', style: _ts(16, weight: FontWeight.w800)),
                  'LinkedIn',
                  () => _launchUrl(linkedinUrl)),
              const SizedBox(width: 10),
              _circleIcon(
                  Icon(Icons.mail_outline_rounded, size: 20, color: _text),
                  email,
                  () => _launchUrl('mailto:$email')),
            ],
          ),
        ),
      ],
    );

    final photo = FadeIn(
      duration: const Duration(milliseconds: 900),
      child: _heroPhoto(isMobile ? 250 : 340),
    );

    return Container(
      key: _keys['home'],
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(20, isMobile ? 40 : 90, 20, 30),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: isMobile
              ? Column(children: [photo, const SizedBox(height: 36), text])
              : Row(
                  children: [
                    Expanded(flex: 6, child: text),
                    const SizedBox(width: 40),
                    Expanded(flex: 4, child: Center(child: photo)),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value,
            style: _ts(30, weight: FontWeight.w800, color: _primary, height: 1.1)),
        const SizedBox(height: 2),
        Text(label, style: _ts(13, color: _sub, weight: FontWeight.w500)),
      ],
    );
  }

  Widget _heroPhoto(double size) {
    final orbit = size + 70;
    Widget dot(double s, Color c) => Container(
          width: s,
          height: s,
          decoration: BoxDecoration(
            color: c,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(color: c.withOpacity(0.5), blurRadius: 8)],
          ),
        );
    return SizedBox(
      width: orbit,
      height: orbit,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: orbit,
            height: orbit,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: _primary.withOpacity(0.14)),
              gradient: RadialGradient(
                colors: [_primary.withOpacity(0.10), Colors.transparent],
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_primary, _accent],
              ),
              boxShadow: [
                BoxShadow(
                  color: _primary.withOpacity(0.28),
                  blurRadius: 40,
                  offset: const Offset(0, 16),
                ),
              ],
            ),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(shape: BoxShape.circle, color: _bg),
              child: ClipOval(
                child: Container(
                  width: size,
                  height: size,
                  color: Colors.white,
                  child: Image.asset(
                    'assets/images/img2.png',
                    fit: BoxFit.cover,
                    alignment: const Alignment(0, -0.7),
                  ),
                ),
              ),
            ),
          ),
          Positioned(top: orbit * 0.06, right: orbit * 0.22, child: dot(9, _accent)),
          Positioned(bottom: orbit * 0.12, right: orbit * 0.10, child: dot(11, _primary)),
          Positioned(top: orbit * 0.46, left: 0, child: dot(8, _primary)),
        ],
      ),
    );
  }

  // ─── ABOUT ─────────────────────────────────────────────────────────────────

  Widget _buildAbout() {
    final focus = [
      (
        Icons.phone_android_rounded,
        _tr('Flutter & Native Android', 'Flutter & Android natif'),
        _tr('Cross-platform Flutter apps and native Kotlin + Jetpack Compose, bridged with Platform Channels.',
            'Apps Flutter cross-platform et Android natif en Kotlin + Jetpack Compose, reliés par Platform Channels.'),
        const Color(0xFF7C3AED),
      ),
      (
        Icons.account_tree_outlined,
        _tr('Architecture', 'Architecture'),
        _tr('11-package white-label monorepo: 3 brands from one codebase, per-brand feature flags, under 0.5% brand-specific code.',
            'Monorepo white-label de 11 packages : 3 marques depuis une seule base de code, feature flags par marque, moins de 0,5 % de code spécifique.'),
        const Color(0xFF0284C7),
      ),
      (
        Icons.palette_outlined,
        _tr('Design Systems & Figma', 'Design System & Figma'),
        _tr('In-house design system (50+ widgets, shared tokens) and modular i18n layer: a redesign is a theme swap, a new language needs no screen changes.',
            "Design system interne (50+ widgets, tokens partagés) et couche i18n modulaire : redesign par simple changement de thème, nouvelle langue sans modifier les écrans."),
        const Color(0xFFEC4899),
      ),
      (
        Icons.rocket_launch_outlined,
        _tr('CI/CD & Releases', 'CI/CD & Publication'),
        _tr('A production release every 3–4 weeks: GitLab CI/CD, Fastlane, Firebase App Distribution, App Store Connect and Google Play.',
            'Une mise en production toutes les 3 à 4 semaines : GitLab CI/CD, Fastlane, Firebase App Distribution, App Store Connect et Google Play.'),
        const Color(0xFF10B981),
      ),
    ];

    return _section(
      id: 'about',
      title: _tr('About me', 'À propos'),
      child: Column(
        children: [
          _glass(
            padding: const EdgeInsets.all(32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _tr(
                    'Mobile Software Engineer with 3+ years building production Flutter apps for iOS and Android. I architected the white-label platform behind 3 live apps, where a new brand takes about a week.',
                    "Développeuse mobile avec plus de 3 ans d'expérience sur des applications Flutter en production pour iOS et Android. Architecte de la plateforme en marque blanche derrière 3 applications en ligne, où une nouvelle marque est prête en une semaine environ.",
                  ),
                  style: _ts(16, color: _sub, height: 1.75),
                ),
                const SizedBox(height: 14),
                Text(
                  _tr(
                    'I built the payment and design-system layers, own store releases, and build native Android with Kotlin and Jetpack Compose, bridged to Flutter through Platform Channels. I also bring AI agents into everyday mobile development.',
                    "J'ai développé les couches paiement et design system, je gère les publications sur les stores et je développe en Android natif avec Kotlin et Jetpack Compose, relié à Flutter via Platform Channels. J'intègre les agents IA dans le développement mobile au quotidien.",
                  ),
                  style: _ts(16, color: _sub, height: 1.75),
                ),
                const SizedBox(height: 22),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _infoPill(Icons.location_on_outlined,
                        _tr('Monastir, Tunisia', 'Monastir, Tunisie')),
                    _infoPill(Icons.translate_rounded,
                        _tr('Arabic · French · English', 'Arabe · Français · Anglais')),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _grid(
            focus
                .map((f) => _HoverLift(
                      child: _glass(
                        padding: const EdgeInsets.all(22),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: f.$4.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(f.$1, color: f.$4, size: 22),
                            ),
                            const SizedBox(height: 14),
                            Text(f.$2, style: _ts(15, weight: FontWeight.w700)),
                            const SizedBox(height: 6),
                            Text(f.$3, style: _ts(13, color: _sub, height: 1.55)),
                          ],
                        ),
                      ),
                    ))
                .toList(),
            minItemWidth: 230,
            maxCols: 4,
          ),
        ],
      ),
    );
  }

  Widget _infoPill(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: _surfaceSolid.withOpacity(isDarkMode ? 0.4 : 0.9),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: _primary),
          const SizedBox(width: 6),
          Text(label, style: _ts(12.5, weight: FontWeight.w600, color: _sub)),
        ],
      ),
    );
  }

  // ─── EXPERIENCE ────────────────────────────────────────────────────────────

  List<_Exp> get _work => [
        _Exp(
          title: _tr('Mobile Software Engineer', 'Développeuse Mobile'),
          company: 'Continuous Net',
          location: _tr('Tunisia', 'Tunisie'),
          period: _tr('Jul 2023 – Present', 'Juil. 2023 – Présent'),
          current: true,
          bullets: [
            _tr(
              'Architected a white-label Flutter platform (11-package monorepo, per-brand feature flags) that runs 3 travel brands from one codebase, with brand-specific code under 0.5%.',
              "Architecture d'une plateforme Flutter en marque blanche (monorepo de 11 packages, feature flags par marque) pour 3 marques de voyage sur une seule base de code, avec moins de 0,5 % de code spécifique.",
            ),
            _tr(
              'Engineered the multi-brand build system (Android flavors, iOS schemes, per-brand Firebase config, automated brand setup), so a new brand takes about a week.',
              "Mise en place du système de build multi-marques (flavors Android, schemes iOS, configuration Firebase par marque, création automatisée), pour qu'une nouvelle marque soit prête en une semaine environ.",
            ),
            _tr(
              'Owned the release cycle, shipping a production release every 3–4 weeks through GitLab CI/CD, Fastlane, Firebase App Distribution, App Store Connect, Google Play, and Git-tag versioning.',
              'Prise en charge du cycle de publication, avec une mise en production toutes les 3 à 4 semaines via GitLab CI/CD, Fastlane, Firebase App Distribution, App Store Connect, Google Play et tags Git.',
            ),
            _tr(
              'Delivered end-to-end booking for hotels, transfers and activities, and developed the shared payment package: ClicToPay gateway, in-app checkout, and real-time confirmation via Socket.IO and push notifications.',
              'Livraison de la réservation de bout en bout (hôtels, transferts, activités) et développement du package de paiement partagé : passerelle ClicToPay, paiement in-app et confirmation en temps réel via Socket.IO et notifications push.',
            ),
            _tr(
              'Built the in-house design system (50+ widgets, shared tokens) and a modular i18n layer with per-brand languages. A redesign is a theme swap, and a new language needs no screen changes.',
              "Développement du design system interne (50+ widgets, tokens partagés) et d'une couche i18n modulaire : redesign par simple changement de thème, nouvelle langue sans modifier les écrans.",
            ),
            _tr(
              "Contributed to a 2,200+ unit and widget test suite with 60–82% coverage on the booking, payment and loyalty libraries. Reviewed and merged teammates' code in an Agile/Scrum team.",
              "Contribution à une suite de 2 200+ tests unitaires et de widgets, avec 60 à 82 % de couverture sur les bibliothèques de réservation, de paiement et de fidélité. Revue et merge du code de l'équipe en Agile/Scrum.",
            ),
            _tr(
              'Set up AI-agent workflows for the mobile team: Claude Code skills with evals that encode our architecture, Riverpod and design-system rules, connected to Figma and Odoo for designs and tickets.',
              "Mise en place de workflows d'agents IA pour l'équipe mobile : skills Claude Code avec evals qui encodent notre architecture et nos règles Riverpod et design system, connectés à Figma et Odoo pour les maquettes et les tickets.",
            ),
            _tr(
              'Prototyped complete user journeys in Figma (for example, a 10-screen transfer booking flow) to agree on UX with the product and backend teams before development.',
              "Prototypé des parcours utilisateurs complets dans Figma (par exemple un parcours de réservation de transfert de 10 écrans) afin de valider l'UX avec les équipes produit et backend avant le développement.",
            ),
          ],
          tech: const [
            'Flutter',
            'Riverpod',
            'Clean Architecture',
            'Figma',
            'Design System',
            'Socket.IO',
            'Firebase',
            'GitLab CI/CD',
            'Fastlane',
            'Firebase App Distribution',
            'ClicToPay',
            'Agile/Scrum',
            'Dio',
            'Hive',
            'GoRouter',
          ],
        ),
      ];

  List<_Exp> get _internships => [
        _Exp(
          title: _tr('Flutter Developer Intern', 'Développeuse Flutter Stagiaire'),
          company: 'Continuous Net',
          location: _tr('Tunisia', 'Tunisie'),
          period: _tr('Feb 2023 – Jul 2023', 'Févr. 2023 – Juil. 2023'),
          bullets: [
            _tr(
              'Created a cross-platform Flutter app with Bloc and Clean Architecture, using Firebase Auth (multi-provider sign-in), Firestore and FCM push notifications, with role-based access for 3 user roles.',
              "Développement d'une application Flutter multiplateforme avec Bloc et Clean Architecture : Firebase Auth (connexion multi-fournisseurs), Firestore, notifications push FCM et contrôle d'accès pour 3 rôles utilisateurs.",
            ),
            _tr(
              'Integrated Google Maps, QR code scanning and generation, an in-app chatbot, deep links and offline-first data caching, building the UI from Figma designs.',
              "Intégration de Google Maps, du scan et de la génération de QR codes, d'un chatbot, des deep links et d'un cache de données hors ligne, avec une interface réalisée à partir des maquettes Figma.",
            ),
          ],
          tech: const ['Flutter', 'Bloc', 'Clean Architecture', 'Firebase', 'FCM', 'Google Maps', 'Figma'],
        ),
        _Exp(
          title: _tr('Web Developer Intern', 'Développeuse Web Stagiaire'),
          company: _tr('DRÄXLMAIER Group', 'Groupe DRÄXLMAIER'),
          location: _tr('Tunisia', 'Tunisie'),
          period: _tr('Jun 2022 – Aug 2022', 'Juin 2022 – Août 2022'),
          bullets: [
            _tr(
              'Built a PHP/Laravel document archiving system with role-based access control for 30+ internal users, supporting PDF, DOCX and image formats.',
              "Développé un système d'archivage de documents PHP/Laravel avec contrôle d'accès basé sur les rôles pour 30+ utilisateurs internes.",
            ),
            _tr(
              'Optimized database queries and frontend rendering, reducing page load time by 25%.',
              'Optimisé les requêtes base de données et le rendu frontend, réduisant le temps de chargement de 25 %.',
            ),
          ],
          tech: const ['PHP', 'Laravel', 'MySQL', 'Bootstrap'],
        ),
        _Exp(
          title: _tr('Flutter Developer (Academic Project)',
              'Développeuse Mobile Flutter (Projet académique)'),
          company: _tr('ENSI · Municipal Services App', 'ENSI · Services municipaux'),
          location: _tr('Tunisia', 'Tunisie'),
          period: _tr('Oct 2021 – Mar 2022', 'Oct. 2021 – Mars 2022'),
          bullets: [
            _tr(
              'Delivered Flutter web and mobile apps digitalizing municipal services (ticketing, appointments, real-time chat) using Provider and Hive for state management and local storage.',
              "Livré des applications Flutter web et mobile pour la digitalisation des services municipaux (billetterie, rendez-vous, chat en temps réel), avec Provider et Hive pour la gestion d'état et le stockage local.",
            ),
            _tr(
              'Integrated Firebase (Authentication, FCM, Firestore) and Google Maps to build a role-based system, enabling real-time data sync, incident reporting and media uploads.',
              'Intégré Firebase (Authentication, FCM, Firestore) et Google Maps pour concevoir un système basé sur les rôles, permettant la synchronisation en temps réel, le signalement d’incidents et le partage de médias.',
            ),
          ],
          tech: const ['Flutter', 'Provider', 'Hive', 'Firebase', 'Google Maps'],
        ),
      ];

  Widget _buildExperience() {
    return _section(
      id: 'experience',
      title: _tr('Experience', 'Expérience'),
      subtitle: _tr("Where I've worked and what I've shipped.",
          "Où j'ai travaillé et ce que j'ai livré."),
      child: LayoutBuilder(builder: (context, c) {
        final wide = c.maxWidth >= 820;
        final rows = <Widget>[
          _groupPill(_tr('Work', 'Emploi'), wide),
          ..._work.asMap().entries.map((e) => _timelineRow(e.value, e.key, wide)),
          _groupPill(_tr('Internships & academic', 'Stages & projet académique'), wide),
          ..._internships
              .asMap()
              .entries
              .map((e) => _timelineRow(e.value, e.key + 1, wide)),
        ];
        return Stack(
          children: [
            Positioned(
              top: 0,
              bottom: 0,
              left: wide ? c.maxWidth / 2 - 1 : 13,
              child: Container(
                width: 2,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [_primary.withOpacity(0.5), _primary.withOpacity(0.05)],
                  ),
                ),
              ),
            ),
            Column(children: rows),
          ],
        );
      }),
    );
  }

  Widget _groupPill(String label, bool wide) {
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: _surfaceSolid,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: _primary.withOpacity(0.35)),
      ),
      child: Text(label, style: _ts(12, weight: FontWeight.w700, color: _primary)),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: wide
          ? Center(child: pill)
          : Align(alignment: Alignment.centerLeft, child: pill),
    );
  }

  Widget _periodPill(String period) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: _accent.withOpacity(isDarkMode ? 0.14 : 0.08),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(period, style: _ts(12, weight: FontWeight.w700, color: _accent)),
      );

  Widget _timelineDot(bool current) => Container(
        width: 16,
        height: 16,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: current ? _primary : _surfaceSolid,
          border: Border.all(color: _primary, width: 3),
          boxShadow: current
              ? [BoxShadow(color: _primary.withOpacity(0.45), blurRadius: 10)]
              : null,
        ),
      );

  Widget _timelineRow(_Exp e, int index, bool wide) {
    final card = Padding(
      padding: const EdgeInsets.only(bottom: 28),
      child: _HoverLift(child: _expCard(e)),
    );
    if (!wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 6, top: 4, right: 18),
            child: _timelineDot(e.current),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [_periodPill(e.period), const SizedBox(height: 10), card],
            ),
          ),
        ],
      );
    }
    final cardLeft = index.isEven;
    final date = Padding(
      padding: const EdgeInsets.only(top: 20),
      child: _periodPill(e.period),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: cardLeft
              ? card
              : Align(alignment: Alignment.topRight, child: date),
        ),
        SizedBox(
          width: 56,
          child: Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Center(child: _timelineDot(e.current)),
          ),
        ),
        Expanded(
          child: cardLeft
              ? Align(alignment: Alignment.topLeft, child: date)
              : card,
        ),
      ],
    );
  }

  Widget _expCard(_Exp e) {
    return _glass(
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (e.current) ...[
            _chip(_tr('Current', 'Actuel'), color: _green),
            const SizedBox(height: 12),
          ],
          Text(e.title, style: _ts(17, weight: FontWeight.w800)),
          const SizedBox(height: 3),
          Text(e.company, style: _ts(14, weight: FontWeight.w700, color: _primary)),
          const SizedBox(height: 2),
          Text(e.location, style: _ts(12, color: _muted)),
          const SizedBox(height: 14),
          ...e.bullets.map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(color: _primary, shape: BoxShape.circle),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(b, style: _ts(13.5, color: _sub, height: 1.6))),
                ],
              ),
            ),
          ),
          if (e.tech.isNotEmpty) ...[
            const SizedBox(height: 8),
            _chips(e.tech, color: _accent),
          ],
        ],
      ),
    );
  }

  // ─── SKILLS ────────────────────────────────────────────────────────────────

  Widget _buildSkills() {
    final groups = [
      _SkillGroup(_tr('Languages', 'Langages'), Icons.code_rounded,
          ['Dart', 'Kotlin', 'TypeScript']),
      _SkillGroup(_tr('Mobile Development', 'Développement Mobile'), Icons.phone_android_rounded,
          ['Flutter', 'Flutter Web', 'Android SDK', 'Jetpack Compose', 'Platform Channels', _tr('iOS (Xcode, provisioning)', 'iOS (Xcode, provisioning)'), 'Google Maps', _tr('Deep links (App Links, Universal Links)', 'Deep links (App Links, Universal Links)')]),
      _SkillGroup('Architecture', Icons.account_tree_outlined, [
        'Clean Architecture',
        _tr('Modular Monorepo', 'Monorepo modulaire'),
        'MVVM',
        'SOLID',
        _tr('White-label / Multi-brand', 'Marque blanche / Multi-marques'),
        'Feature Flags',
        _tr('Dependency Injection (GetIt, Hilt)', 'Injection de dépendances (GetIt, Hilt)'),
        'Agile/Scrum',
      ]),
      _SkillGroup('Design & UI', Icons.palette_outlined, [
        _tr('Figma (components, variants, prototyping)', 'Figma (composants, variantes, prototypage)'),
        'Design Systems',
        'Design Tokens',
        _tr('i18n & Localization', 'i18n & Localisation'),
        _tr('UI/UX Principles', 'Principes UI/UX'),
        _tr('Accessibility (WCAG AA)', 'Accessibilité (WCAG AA)'),
      ]),
      _SkillGroup(_tr('State & Navigation', "Gestion d'état & Navigation"), Icons.hub_outlined,
          ['Riverpod', 'Bloc', 'Provider', 'GetX', 'StateFlow', 'GoRouter']),
      _SkillGroup('Networking', Icons.wifi_rounded,
          ['REST APIs', 'WebSockets', 'Socket.IO', 'Dio', 'Retrofit', 'Coroutines', 'GraphQL']),
      _SkillGroup(_tr('Database & Storage', 'Stockage & Caching'), Icons.storage_rounded,
          ['PostgreSQL', 'Hive', 'SQLite', 'Drift', 'Room', 'Secure Storage', 'SharedPreferences', 'Offline-first sync (outbox)']),
      _SkillGroup('Backend & Cloud', Icons.cloud_outlined, [
        'Supabase',
        'Edge Functions (Deno)',
        'Row Level Security',
        'Firebase Auth',
        'Firestore',
        _tr('FCM Push Notifications', 'Notifications push FCM'),
        _tr('Payment gateway (ClicToPay)', 'Passerelle de paiement (ClicToPay)'),
        'Firebase App Distribution',
        'OneSignal',
      ]),
      _SkillGroup(_tr('AI Integration', 'Intégration IA'), Icons.auto_awesome_outlined, [
        'Gemini API',
        'ML Kit',
        _tr('LLM pipelines (structured output, streaming, function calling, evals)', 'Pipelines LLM (sortie structurée, streaming, function calling, evals)'),
        _tr('Structured JSON output', 'Sorties JSON structurées'),
        'Prompt engineering',
        _tr('AI agents (Claude Code skills, evals)', 'Agents IA (skills Claude Code, evals)'),
        'Cursor',
      ]),
      _SkillGroup(_tr('IoT & Hybrid', 'IoT & Hybride'), Icons.bluetooth_rounded, [
        'Bluetooth LE',
        'GATT',
        'BroadcastReceiver',
        'WebView + JS bridge',
      ]),
      _SkillGroup('CI/CD & DevOps', Icons.rocket_launch_outlined, [
        'Git',
        'GitLab CI/CD',
        'GitHub Actions',
        'GitHub Pages',
        'Fastlane',
        _tr('Multi-flavor builds', 'Builds multi-flavors'),
        'Xcode',
      ]),
      _SkillGroup(_tr('Testing & Release', 'Tests & Publication'), Icons.verified_outlined, [
        _tr('Unit tests', 'Tests unitaires'),
        _tr('Widget tests', 'Tests de widgets'),
        _tr('Integration (E2E) tests', "Tests d'intégration (E2E)"),
        _tr('Golden tests', 'Tests golden'),
        'Sentry',
        _tr('HTTP mocking (MockClient)', 'Mock HTTP (MockClient)'),
        'Code Review',
        'App Store Connect',
        'TestFlight',
        'Google Play Console',
      ]),
      _SkillGroup(_tr('Spoken Languages', 'Langues'), Icons.translate_rounded, [
        _tr('Arabic (Native)', 'Arabe (maternelle)'),
        _tr('French (Professional)', 'Français (professionnel)'),
        _tr('English (Professional)', 'Anglais (professionnel)'),
      ]),
    ];

    return _section(
      id: 'skills',
      title: _tr('Skills', 'Compétences'),
      subtitle: _tr('Tools and technologies I use every day.',
          "Les outils et technologies que j'utilise au quotidien."),
      child: _grid(
        groups
            .map((g) => _HoverLift(
                  child: _glass(
                    padding: const EdgeInsets.all(22),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(g.icon, size: 20, color: _primary),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(g.title, style: _ts(15, weight: FontWeight.w700)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _chips(g.items),
                      ],
                    ),
                  ),
                ))
            .toList(),
      ),
    );
  }

  // ─── PROJECTS ──────────────────────────────────────────────────────────────

  List<_App> get _apps => [
        _App(
          title: 'Tunisie Promo',
          description: _tr(
            'Travel deals and booking app for the Tunisian market, shipped from the white-label monorepo with hotel, transfer and activity booking and in-app payments.',
            'Application de bons plans et de réservation de voyages pour le marché tunisien, livrée depuis le monorepo white-label : hôtels, transferts, activités et paiement intégré.',
          ),
          image: 'assets/images/tunisie_promo.png',
          tech: const ['Flutter', 'Riverpod', 'Firebase', 'Socket.IO', 'Hive', 'GoRouter'],
          playStore:
              'https://play.google.com/store/apps/details?id=com.zenifytrip.tunisiepromo.app&hl=en',
          appStore: 'https://apps.apple.com/us/app/tunisie-promo-deals-voyage/id6758765132',
          website: 'https://www.tunisiepromo.tn/',
        ),
        _App(
          title: 'Sunshine Vacances',
          description: _tr(
            'Holiday booking app deployed from the same monorepo with its own brand flavor, theme, default language and feature flags.',
            'Application de réservation de vacances déployée depuis le même monorepo, avec son propre flavor, thème, langue par défaut et feature flags.',
          ),
          image: 'assets/images/sunshine_vacances.png',
          tech: const ['Flutter', 'Riverpod', 'Firebase', 'Clean Architecture', 'i18n'],
          playStore:
              'https://play.google.com/store/apps/details?id=com.zenifytrip.sunshinevacances.app',
          appStore: 'https://apps.apple.com/us/app/sunshine-vacances/id6761716491',
          website: 'https://www.sunshinevacances.fr/',
        ),
        _App(
          title: 'ZenifyTrip',
          description: _tr(
            'Travel booking app and the third brand shipped from the white-label monorepo, with its own flavor, theme and Firebase config, sharing the booking, payment and design-system packages.',
            'Application de réservation de voyages et troisième marque livrée depuis le monorepo white-label, avec son propre flavor, thème et configuration Firebase, en partageant les packages de réservation, de paiement et le design system.',
          ),
          image: 'assets/images/zenify_trip.png',
          tech: const ['Flutter', 'Riverpod', 'Firebase', 'White-label', 'Multi-flavor'],
          playStore:
              'https://play.google.com/store/apps/details?id=com.zenify_client_app',
          appStore: 'https://apps.apple.com/us/app/zenify-trip-app/id6751573931',
          website: 'https://zenifytrip.com/',
        ),
        _App(
          title: 'CityGo',
          description: _tr(
            'Transfer and car rental partner integrated as a feature inside the Tunisie Promo app: transfer booking is live, and car rental is in progress.',
            "Partenaire de transferts et de location de voitures intégré comme fonctionnalité dans l'application Tunisie Promo : la réservation de transferts est en ligne et la location de voitures est en cours.",
          ),
          image: 'assets/images/citygo.png',
          tech: const ['Flutter', 'Partner API', 'Transfers', 'Car rental'],
          website: 'https://www.citygo.tn/',
          integratedPartner: true,
        ),
      ];

  List<_Project> get _projects => [
        _Project(
          title: 'Job Fit',
          description: _tr(
            'Full-stack job-matching app for web and Android: scores a CV against a job ad (0–100% match, APPLY / CAUTION / SKIP verdict, skill gaps), streams tailored cover letters, finds and ranks real job ads, and tracks applications.',
            "App full-stack web et Android qui compare un CV à une offre (score 0–100 %, verdict APPLY / CAUTION / SKIP, compétences manquantes), rédige des lettres de motivation affichées en direct, trouve et classe de vraies offres, et suit les candidatures.",
          ),
          image: 'assets/images/job_fit.png',
          github: 'https://github.com/abir739/job-fit',
          demo: 'https://abir739.github.io/job-fit/',
          tech: const ['Flutter (Web & Android)', 'Riverpod', 'Supabase', 'Gemini API', 'TypeScript/Deno', 'PostgreSQL', 'GitHub Actions', 'Sentry'],
          bullets: [
            _tr(
              'The AI only extracts facts as schema-validated JSON, checked again on the server; the score and verdict come from unit-tested pure Dart rules, so the same facts always give the same verdict.',
              "L'IA extrait uniquement des faits en JSON validé par un schéma, puis revérifié côté serveur ; le score et le verdict viennent de règles Dart pures testées unitairement, donc les mêmes faits donnent toujours le même verdict.",
            ),
            _tr(
              'A Supabase Edge Function keeps the AI key and the CV server-side behind Row Level Security, with rate limits in Postgres, a CORS allowlist, model fallback, hedged requests, and cover letters streamed word by word with a Stop button.',
              "Une Edge Function Supabase garde la clé IA et le CV côté serveur derrière le Row Level Security, avec limites de débit dans Postgres, liste blanche CORS, repli entre modèles, requêtes « hedged » et lettres de motivation affichées mot à mot avec un bouton Stop.",
            ),
            _tr(
              'Job search with bounded function calling: the AI chooses up to 4 searches, code checks every call and runs the job API, and the final ranking can only pick real ads that were fetched. The app shows which searches ran.',
              "Recherche d'offres avec function calling encadré : l'IA choisit jusqu'à 4 recherches, le code vérifie chaque appel et interroge l'API d'emploi, et le classement final ne peut choisir que de vraies offres récupérées. L'app affiche les recherches lancées.",
            ),
            _tr(
              'CI quality gates on 180+ tests (85%+ Dart and 95%+ server coverage): end to end in Chrome and on an Android emulator, golden tests and a 20-case LLM eval suite, with Sentry monitoring; the Android APK is built and signed by GitHub Actions.',
              "Contrôles qualité en CI sur 180+ tests (couverture 85 %+ Dart et 95 %+ serveur) : end-to-end dans Chrome et sur un émulateur Android, tests golden et une suite d'evals LLM de 20 cas, avec suivi Sentry ; l'APK Android est compilé et signé par GitHub Actions.",
            ),
          ],
          featured: true,
        ),
        _Project(
          title: 'BLE Proximity Tracker',
          description: _tr(
            'Flutter + native Kotlin Bluetooth app via Platform Channels: live BLE scan with a proximity radar, a "hot / cold" finder with distance-paced vibration, device-type detection from raw advertisements, and a Classic Bluetooth search that finds headphones and TVs by their real names.',
            "Application Bluetooth Flutter + Kotlin natif via Platform Channels : scan BLE en direct avec radar de proximité, mode « chaud / froid » avec vibrations rythmées par la distance, détection du type d'appareil à partir des annonces brutes, et recherche Bluetooth Classic qui trouve casques et TV par leur vrai nom.",
          ),
          image: 'assets/images/ble_tracker.png',
          github: 'https://github.com/abir739/ble-proximity-tracker',
          demoGif: 'assets/images/ble_demo.gif',
          tech: const ['Flutter', 'Kotlin', 'Platform Channels', 'BLE/GATT', 'Bluetooth Classic', 'Riverpod', 'Clean Architecture'],
          bullets: [
            _tr(
              'Implemented real GATT connections for service discovery and device alerting, enforcing Clean Architecture across the platform boundary (Dart never touches Android BLE APIs directly).',
              "Connexions GATT réelles pour la découverte de services et l'alerte des appareils, avec une Clean Architecture appliquée de part et d'autre du Platform Channel (le côté Dart n'accède jamais directement aux API BLE Android).",
            ),
            _tr(
              'Diagnosed from logcat a Samsung-specific issue where long BLE scans silently stopped after 5 minutes, and fixed it by restarting the scan before the limit.',
              "Diagnostic via logcat d'un problème propre à Samsung où les scans BLE longs s'arrêtaient silencieusement après 5 minutes, corrigé en relançant le scan avant la limite.",
            ),
            _tr('117 unit tests; 83% line coverage on the domain layer.',
                '117 tests unitaires ; 83 % de couverture de lignes sur la couche domaine.'),
          ],
          featured: true,
        ),
        _Project(
          title: 'ImageFlow',
          description: _tr(
            'Flutter app that looks at a photo and opens the right tool: a privacy editor that blurs, pixelates or greys out faces and removes location data, or a document scanner that finds the page, flattens it and saves several pages as one PDF with searchable text. Everything runs on the phone.',
            "Application Flutter qui analyse une photo et ouvre le bon outil : un éditeur de confidentialité qui floute, pixellise ou passe en N&B les visages et supprime la localisation, ou un scanner de documents qui trouve la page, la redresse et enregistre plusieurs pages dans un seul PDF avec texte consultable. Tout reste sur le téléphone.",
          ),
          image: 'assets/images/imageflow.png',
          github: 'https://github.com/abir739/imageflow_flutter',
          demoGif: 'assets/images/imageflow_demo.gif',
          tech: const ['Flutter', 'Bloc/Cubit', 'OpenCV', 'ML Kit', 'OCR', 'GoRouter', 'Hive', 'Isolates', 'Clean Architecture'],
          bullets: [
            _tr(
              'Own OpenCV page detection (edges, then paper contrast, then text area), scoring each outline by edge contrast so wood grain or a table edge is not taken for the page; perspective correction, draggable corners with a magnifier, 4 looks and multi-page PDF.',
              "Détection de page OpenCV maison (contours, puis contraste papier, puis zone de texte), chaque contour étant noté selon son contraste pour ne pas confondre le grain du bois ou le bord d'une table avec la page ; correction de perspective, coins déplaçables avec loupe, 4 rendus et PDF multipage.",
            ),
            _tr(
              'Faces are masked in their real shape from ML Kit contours with blur, pixelate or B&W; tap a face to include or exclude it, undo/redo, and EXIF/GPS data is removed. One ML pass decides photo or document by comparing text area with face area.',
              "Les visages sont masqués selon leur forme réelle (contours ML Kit) avec flou, pixellisation ou N&B ; un appui inclut ou exclut un visage, annuler/rétablir, et les données EXIF/GPS sont supprimées. Une seule analyse ML choisit photo ou document en comparant la surface du texte à celle des visages.",
            ),
            _tr(
              'Every OpenCV job runs in a background isolate, so the UI stays smooth and a photo is analysed in under 2 s on a mid-range Android phone.',
              "Chaque traitement OpenCV s'exécute dans un isolate en arrière-plan : l'interface reste fluide et une photo est analysée en moins de 2 s sur un téléphone Android milieu de gamme.",
            ),
            _tr(
              'Migrated from GetX to Bloc/Cubit, go_router and get_it, one screen per commit, with no change to the domain and data layers; the test suite grew from 73 to 157 automated tests covering the domain rules, the image processing, every Bloc and Cubit, and the screens.',
              "Migration de GetX vers Bloc/Cubit, go_router et get_it, un écran par commit, sans modifier les couches domain et data ; la suite est passée de 73 à 157 tests automatisés couvrant les règles métier, le traitement d'image, chaque Bloc et Cubit, et les écrans.",
            ),
          ],
          featured: true,
        ),
        _Project(
          title: 'FieldPilot',
          description: _tr(
            "Offline-first Flutter app for field inspections: scan an asset's QR code, fill in a checklist, take photos and add a note, with or without internet. Everything is saved on the phone first and synced with Supabase when a connection is available.",
            "Application Flutter offline-first pour les inspections terrain : scan du QR code d'un équipement, checklist, photos et note, avec ou sans internet. Tout est d'abord enregistré sur le téléphone puis synchronisé avec Supabase dès qu'une connexion est disponible.",
          ),
          image: 'assets/images/fieldpilot.png',
          github: 'https://github.com/abir739/fieldpilot',
          tech: const ['Flutter', 'Riverpod', 'Drift (SQLite)', 'Supabase', 'PostgreSQL', 'Row Level Security'],
          bullets: [
            _tr(
              'Transactional outbox: every edit writes the row and its sync entry in one local transaction, so no change can be saved without being queued.',
              "Outbox transactionnelle : chaque modification écrit la ligne et son entrée de synchronisation dans une seule transaction locale, donc aucun changement ne peut être perdu.",
            ),
            _tr(
              'Idempotent push through a Postgres function (operation ids), optimistic versioning with a "server wins" conflict banner, retries with exponential backoff and incremental pull with per-table cursors.',
              "Push idempotent via une fonction Postgres (identifiants d'opération), versionnement optimiste avec bannière de conflit « le serveur gagne », reprises avec backoff exponentiel et pull incrémental par curseur de table.",
            ),
            _tr(
              'Tested with fake_async, in-memory Drift and fake servers; Supabase Auth with Row Level Security so each user only sees their own data.',
              "Testé avec fake_async, Drift en mémoire et faux serveurs ; Supabase Auth avec Row Level Security pour que chaque utilisateur ne voie que ses propres données.",
            ),
          ],
          featured: true,
        ),
        _Project(
          title: 'KotlinPosApp',
          description: _tr(
            'Native Android point-of-sale app with real-time barcode scanning (CameraX + ML Kit), product lookup via a 3-API fallback chain and offline-first inventory with Room.',
            'Application Android POS native avec lecture de codes-barres en temps réel (CameraX + ML Kit), recherche de produits via une chaîne de secours de 3 APIs et inventaire offline-first avec Room.',
          ),
          image: 'assets/images/kotlin-pos-app.png',
          github: 'https://github.com/abir739/kotlin-pos-app',
          tech: const ['Kotlin', 'Jetpack Compose', 'CameraX', 'ML Kit', 'Hilt', 'Room', 'Retrofit', 'Coroutines', 'MVVM'],
          bullets: [
            _tr(
              'Scalable Clean Architecture / MVVM codebase with Hilt, Retrofit, Coroutines and StateFlow for reactive UI, with isolated, independently testable feature modules.',
              "Codebase Clean Architecture / MVVM avec Hilt, Retrofit, Coroutines et StateFlow pour une UI réactive, et des modules de fonctionnalités isolés et testables indépendamment.",
            ),
          ],
          featured: true,
        ),
        _Project(
          title: 'Instagram Clone',
          description: _tr(
            'Instagram clone with Flutter and Firebase: sign up, photo/video sharing, likes, comments and follow system.',
            'Clone Instagram avec Flutter et Firebase : inscription, partage de photos/vidéos, likes, commentaires et abonnements.',
          ),
          image: 'assets/images/instagram_clone.png',
          github: 'https://github.com/abir739/Instagram-Clone',
          tech: const ['Flutter', 'Firebase', 'Firestore', 'Storage', 'GetX'],
        ),
        _Project(
          title: 'Voyageur App',
          description: _tr(
            'Travel app for managing accommodations and transfers with real-time data and Firebase integration.',
            "Application de voyage pour la gestion d'hébergements et de transferts avec données en temps réel et intégration Firebase.",
          ),
          image: 'assets/images/voyageur.png',
          github: 'https://github.com/abir739/Voyageur_app',
          tech: const ['Flutter', 'Firebase', 'Provider', 'REST APIs'],
        ),
        _Project(
          title: 'Guide App',
          description: _tr(
            'Tourist guide app with user profiles, notifications and offline support.',
            'Application de guide touristique avec profils utilisateurs, notifications et support hors ligne.',
          ),
          image: 'assets/images/guide_app.png',
          github: 'https://github.com/abir739/Guide_app',
          tech: const ['Flutter', 'Firebase', 'Google Maps', 'GetX'],
        ),
        _Project(
          title: 'Habit Tracker',
          description: _tr(
            'Daily habit tracking app with Provider state management and Hive local storage.',
            'Application de suivi des habitudes quotidiennes avec Provider et stockage local Hive.',
          ),
          image: 'assets/images/habit_tracker.png',
          github: 'https://github.com/abir739/Habit-Tracker-Flutter-app',
          tech: const ['Flutter', 'Provider', 'Hive'],
        ),
        _Project(
          title: 'Quiz App',
          description: _tr(
            'Cross-platform quiz app with local storage, scoring and dynamic question loading.',
            'Application quiz cross-platform avec stockage local, système de score et chargement dynamique des questions.',
          ),
          image: 'assets/images/quiz_app.png',
          github: 'https://github.com/abir739/Quiz_App',
          tech: const ['Flutter', 'Dart', 'Local Storage'],
        ),
      ];

  Widget _subheading(String label) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Row(
          children: [
            Text(label, style: _ts(18, weight: FontWeight.w800)),
            const SizedBox(width: 14),
            Expanded(child: Container(height: 1, color: _border)),
          ],
        ),
      );

  Widget _buildProjects() {
    return _section(
      id: 'projects',
      title: _tr('Projects', 'Projets'),
      subtitle: _tr('Apps in production and selected work I designed and built.',
          "Applications en production et projets que j'ai conçus et développés."),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _subheading(_tr('Production apps & brands', 'Applications & marques en production')),
          _grid(_apps.map((a) => _HoverLift(child: _appCard(a))).toList()),
          const SizedBox(height: 44),
          _subheading(_tr('Personal projects', 'Projets personnels')),
          _grid(_projects.map((p) => _HoverLift(child: _projectCard(p))).toList()),
        ],
      ),
    );
  }

  Widget _cardImage(String path, {Widget? badge}) {
    return Stack(
      children: [
        Container(
          height: 180,
          width: double.infinity,
          color: _primary.withOpacity(0.06),
          child: Image.asset(path, fit: BoxFit.cover),
        ),
        if (badge != null) Positioned(top: 12, left: 12, child: badge),
      ],
    );
  }

  Widget _imageCard({required Widget image, required Widget body}) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: isDarkMode
                ? Colors.black.withOpacity(0.25)
                : const Color(0xFF4C1D95).withOpacity(0.06),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [image, Padding(padding: const EdgeInsets.all(20), child: body)],
      ),
    );
  }

  Widget _appCard(_App a) {
    final liveBadge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: a.integratedPartner
            ? _partnerColor
            : (a.whiteLabel ? _accent : _green),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
          a.integratedPartner
              ? _tr('Integrated partner', 'Partenaire intégré')
              : a.whiteLabel
                  ? _tr('White-label brand', 'Marque white-label')
                  : _tr('Live', 'En ligne'),
          style: _ts(11, weight: FontWeight.w800, color: Colors.white)),
    );
    return _imageCard(
      image: _cardImage(a.image, badge: liveBadge),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(a.title, style: _ts(18, weight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(a.description, style: _ts(13.5, color: _sub, height: 1.6)),
          const SizedBox(height: 14),
          _chips(a.tech),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (a.playStore != null)
                _linkButton(Icons.shop_outlined, 'Google Play', a.playStore!),
              if (a.appStore != null)
                _linkButton(Icons.apple, 'App Store', a.appStore!),
              if (a.website != null)
                _linkButton(Icons.language_rounded, _tr('Website', 'Site web'), a.website!),
            ],
          ),
        ],
      ),
    );
  }

  Widget _linkButton(IconData icon, String label, String url) =>
      _chipButton(icon, label, () => _launchUrl(url));

  Widget _chipButton(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: _border, width: 1.2),
          color: _surfaceSolid.withOpacity(isDarkMode ? 0.3 : 0.8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: _text),
            const SizedBox(width: 6),
            Text(label, style: _ts(12.5, weight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }

  Widget _projectCard(_Project p) {
    final featured = p.featured
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: _primary,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(_tr('Featured', 'À la une'),
                style: _ts(11, weight: FontWeight.w800, color: Colors.white)),
          )
        : null;
    return _imageCard(
      image: _cardImage(p.image, badge: featured),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(p.title, style: _ts(18, weight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(
            p.description,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: _ts(13.5, color: _sub, height: 1.6),
          ),
          const SizedBox(height: 14),
          _chips(p.tech.take(4).toList()),
          const SizedBox(height: 14),
          Row(
            children: [
              InkWell(
                onTap: () => _showProject(p),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Row(
                    children: [
                      Text(_tr('View details', 'Voir les détails'),
                          style: _ts(13, weight: FontWeight.w700, color: _primary)),
                      const SizedBox(width: 4),
                      Icon(Icons.arrow_forward_rounded, size: 16, color: _primary),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              if (p.demo != null)
                IconButton(
                  tooltip: _tr('Live demo', 'Démo en ligne'),
                  onPressed: () => _launchUrl(p.demo!),
                  icon: Icon(Icons.open_in_new_rounded, color: _sub, size: 20),
                ),
              if (p.demoGif != null)
                IconButton(
                  tooltip: _tr('Watch demo', 'Voir la démo'),
                  onPressed: () => _showDemo(p),
                  icon: Icon(Icons.play_circle_outline_rounded, color: _sub, size: 20),
                ),
              IconButton(
                tooltip: 'GitHub',
                onPressed: () => _launchUrl(p.github),
                icon: Icon(Icons.code_rounded, color: _sub, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Plays the recorded demo GIF in a phone-shaped dialog.
  void _showDemo(_Project p) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: Material(
                  color: Colors.black.withOpacity(0.45),
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: _tr('Close', 'Fermer'),
                    icon: const Icon(Icons.close_rounded, color: Colors.white),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              // The phone-shaped space is kept while the GIF downloads, with a
              // spinner, so the dialog never looks empty.
              Flexible(
                child: AspectRatio(
                  aspectRatio: 320 / 624,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(24),
                    child: ColoredBox(
                      color: const Color(0xFF0B0B14),
                      child: Image.asset(
                        p.demoGif!,
                        fit: BoxFit.contain,
                        frameBuilder: (_, child, frame, wasSyncLoaded) =>
                            wasSyncLoaded || frame != null
                                ? child
                                : const Center(
                                    child: CircularProgressIndicator(
                                      color: Colors.white70,
                                      strokeWidth: 2.5,
                                    ),
                                  ),
                        errorBuilder: (_, __, ___) => Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              _tr('The demo could not be loaded. Please try again.',
                                  "La démo n'a pas pu être chargée. Veuillez réessayer."),
                              textAlign: TextAlign.center,
                              style: _ts(13, color: Colors.white70),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _tr('Recorded on a real Android phone',
                    'Enregistré sur un vrai téléphone Android'),
                style: _ts(12.5, color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showProject(_Project p) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.45),
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: _surfaceSolid,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: _border),
            ),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      SizedBox(
                        height: 240,
                        width: double.infinity,
                        child: Image.asset(p.image, fit: BoxFit.cover),
                      ),
                      Positioned(
                        top: 10,
                        right: 10,
                        child: Material(
                          color: Colors.black.withOpacity(0.45),
                          shape: const CircleBorder(),
                          child: IconButton(
                            icon: const Icon(Icons.close_rounded, color: Colors.white),
                            onPressed: () => Navigator.pop(ctx),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(26),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.title, style: _ts(24, weight: FontWeight.w800)),
                        const SizedBox(height: 12),
                        Text(p.description, style: _ts(14.5, color: _sub, height: 1.7)),
                        if (p.bullets.isNotEmpty) ...[
                          const SizedBox(height: 14),
                          ...p.bullets.map(
                            (b) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.only(top: 3),
                                    child: Icon(Icons.check_circle_rounded,
                                        size: 16, color: _primary),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(b,
                                        style: _ts(14, color: _sub, height: 1.6)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        _chips(p.tech),
                        const SizedBox(height: 22),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            if (p.demo != null)
                              _filledButton(
                                _tr('Live demo', 'Démo en ligne'),
                                Icons.open_in_new_rounded,
                                () => _launchUrl(p.demo!),
                              ),
                            if (p.demoGif != null)
                              _filledButton(
                                _tr('Watch demo', 'Voir la démo'),
                                Icons.play_circle_outline_rounded,
                                () => _showDemo(p),
                              ),
                            _filledButton(
                              _tr('View on GitHub', 'Voir sur GitHub'),
                              Icons.code_rounded,
                              () => _launchUrl(p.github),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ─── EDUCATION ─────────────────────────────────────────────────────────────

  Widget _buildEducation() {
    final items = [
      (
        Icons.school_outlined,
        _tr('National Engineering Diploma in Computer Science',
            "Diplôme d'Ingénieur en Informatique"),
        _tr('EUR-ACE® certified', 'Équivalent Master 2 · Certifié EUR-ACE®'),
        _tr('National Engineering School of Computer Science – ENSI',
            "École Nationale des Sciences de l'Informatique – ENSI"),
        '2020 – 2023',
      ),
      (
        Icons.calculate_outlined,
        _tr("Bachelor's Degree in Mathematics and Applications",
            'Licence en Mathématiques et Applications'),
        null,
        _tr('Higher Institute of Computer Science and Mathematics – ISIMM',
            "Institut Supérieur d'Informatique et de Mathématiques – ISIMM"),
        '2017 – 2020',
      ),
    ];
    return _section(
      id: 'education',
      title: _tr('Education', 'Formation'),
      child: _grid(
        items
            .map((e) => _HoverLift(
                  child: _glass(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: _primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(e.$1, color: _primary),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _periodPill(e.$5),
                              const SizedBox(height: 10),
                              Text(e.$2, style: _ts(16, weight: FontWeight.w800, height: 1.35)),
                              if (e.$3 != null) ...[
                                const SizedBox(height: 4),
                                Text(e.$3!, style: _ts(12.5, weight: FontWeight.w700, color: _accent)),
                              ],
                              const SizedBox(height: 6),
                              Text(e.$4, style: _ts(13, color: _sub, height: 1.5)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ))
            .toList(),
        minItemWidth: 420,
        maxCols: 2,
      ),
    );
  }

  // ─── CONTACT ───────────────────────────────────────────────────────────────

  Widget _buildContact() {
    return _section(
      id: 'contact',
      title: _tr('Get in touch', 'Contact'),
      subtitle: _tr(
        'Open to full-time and freelance Flutter & Android roles. Send me a message.',
        'Ouverte aux postes Flutter & Android en CDI ou freelance. Écrivez-moi.',
      ),
      child: _glass(
        padding: const EdgeInsets.all(28),
        radius: 26,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _grid(
              [
                _contactTile(
                  Icons.mail_outline_rounded,
                  'Email',
                  email,
                  [
                    _linkButton(Icons.send_rounded, _tr('Email me', 'M’écrire'),
                        'mailto:$email'),
                  ],
                ),
                _contactTile(
                  Icons.person_outline_rounded,
                  _tr('Profiles', 'Profils'),
                  'LinkedIn · GitHub',
                  [
                    _linkButton(Icons.work_outline_rounded, 'LinkedIn', linkedinUrl),
                    _linkButton(Icons.code_rounded, 'GitHub', githubUrl),
                  ],
                ),
                _contactTile(
                  Icons.location_on_outlined,
                  _tr('Location', 'Localisation'),
                  _tr('Monastir, Tunisia', 'Monastir, Tunisie'),
                  [
                    _chipButton(Icons.visibility_outlined, _tr('View CV', 'Voir le CV'), _viewCV),
                    _chipButton(Icons.download_rounded,
                        _tr('Download CV', 'Télécharger le CV'), _downloadCV),
                  ],
                ),
              ],
              minItemWidth: 260,
            ),
            const SizedBox(height: 28),
            Text(_tr('Send a message', 'Envoyer un message'),
                style: _ts(17, weight: FontWeight.w800)),
            const SizedBox(height: 16),
            _buildContactForm(),
          ],
        ),
      ),
    );
  }

  Widget _contactTile(IconData icon, String label, String value, List<Widget> actions) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _surfaceSolid.withOpacity(isDarkMode ? 0.35 : 0.85),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [_primary, _accent]),
            ),
            child: Icon(icon, color: Colors.white, size: 21),
          ),
          const SizedBox(height: 14),
          Text(label, style: _ts(12, color: _muted, weight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(value, style: _ts(14, weight: FontWeight.w700)),
          const SizedBox(height: 14),
          Wrap(spacing: 8, runSpacing: 8, children: actions),
        ],
      ),
    );
  }

  Widget _buildContactForm() {
    final deco = InputDecoration(
      filled: true,
      fillColor: _surfaceSolid.withOpacity(isDarkMode ? 0.5 : 0.9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: _border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: _border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: _primary, width: 1.6),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      hintStyle: _ts(13.5, color: _muted),
    );

    Widget field(String hint, TextEditingController c,
            {TextInputType? type, int lines = 1}) =>
        TextField(
          controller: c,
          keyboardType: type,
          maxLines: lines,
          style: _ts(14),
          decoration: deco.copyWith(hintText: hint),
        );

    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth > 560;
      final name = field(_tr('Your name', 'Votre nom'), _nameController);
      final mail = field(_tr('Your email', 'Votre email'), _emailController,
          type: TextInputType.emailAddress);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (wide)
            Row(children: [
              Expanded(child: name),
              const SizedBox(width: 14),
              Expanded(child: mail),
            ])
          else ...[
            name,
            const SizedBox(height: 14),
            mail,
          ],
          const SizedBox(height: 14),
          field(_tr('Subject', 'Sujet'), _subjectController),
          const SizedBox(height: 14),
          field(_tr('Your message…', 'Votre message…'), _messageController, lines: 5),
          const SizedBox(height: 18),
          if (_sentSuccess)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: _green, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    _tr('Your email app opened with the message ready to send.',
                        'Votre messagerie s’est ouverte avec le message prêt à envoyer.'),
                    style: _ts(13, weight: FontWeight.w600, color: _green),
                  ),
                ],
              ),
            ),
          _isSending
              ? SizedBox(
                  height: 48,
                  child: Center(
                    child: CircularProgressIndicator(strokeWidth: 2, color: _primary),
                  ),
                )
              : _filledButton(
                  _tr('Send message', 'Envoyer le message'),
                  Icons.send_rounded,
                  _sendMessage,
                ),
        ],
      );
    });
  }

  // ─── FOOTER ────────────────────────────────────────────────────────────────

  Widget _buildFooter() {
    return Container(
      margin: const EdgeInsets.only(top: 64),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: _border))),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Row(
            children: [
              Expanded(
                child: Text('© 2026 Abir Cherif',
                    style: _ts(13, color: _muted, weight: FontWeight.w600)),
              ),
              Flexible(
                child: Text(
                  _tr('Built with Flutter · Hosted on GitHub Pages',
                      'Développé avec Flutter · Hébergé sur GitHub Pages'),
                  textAlign: TextAlign.end,
                  style: _ts(13, color: _muted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── HOVER LIFT ──────────────────────────────────────────────────────────────

class _HoverLift extends StatefulWidget {
  final Widget child;
  const _HoverLift({required this.child});

  @override
  State<_HoverLift> createState() => _HoverLiftState();
}

class _HoverLiftState extends State<_HoverLift> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hover = true),
      onExit: (_) => setState(() => _hover = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        transform: Matrix4.translationValues(0, _hover ? -4 : 0, 0),
        child: widget.child,
      ),
    );
  }
}
