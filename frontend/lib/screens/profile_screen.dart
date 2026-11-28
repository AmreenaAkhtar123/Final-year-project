import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_colors.dart';
import '../core/services/check_in_service.dart';
import '../core/services/profile_image_service.dart';
import '../models/check_in.dart';

import 'safety_support_screen.dart';
import 'settings/about_mindmate_screen.dart';
import 'settings/email_address_screen.dart';
import 'settings/help_support_screen.dart';
import 'settings/password_security_screen.dart';
import 'settings/personal_information_screen.dart';
import 'settings/wellbeing_preferences_screen.dart';

/// Layout breakpoints (same as the other screens)
/// - mobile : < 720    -> single column, back button visible
/// - tablet : 720-1079 -> single column (max 820px), back button visible
/// - desktop: >= 1080  -> two columns, NO back button
class _Bp {
  static const double tablet = 720;
  static const double desktop = 1080;
  static const double maxWidth = 1120;
  static const double narrowMaxWidth = 820;
}

class ProfileScreen extends StatefulWidget {
  final VoidCallback? onBackToHome;

  const ProfileScreen({
    super.key,
    this.onBackToHome,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // ============================================================
  // ALERT COLORS (same as the rest of the app)
  // ============================================================

  static const Color _alertSuccess = AppColors.mint;
  static const Color _alertError = Color(0xFFC96F5C);

  // ============================================================
  // STATE
  // ============================================================

  double _wellbeingScore = 0;
  int _currentStreak = 0;
  int _checkIns = 0;
  bool _isLoadingWellbeing = true;

  File? _profileImage;
  bool _isLoadingProfileImage = true;

  String _fullName = '';
  String _email = '';
  bool _isLoadingProfile = true;

  // Set from the LayoutBuilder; used to scale sizes on wide screens.
  bool _isDesktop = false;

  // ============================================================
  // LIFECYCLE
  // ============================================================

  @override
  void initState() {
    super.initState();

    ProfileImageService.profileImageNotifier.addListener(
      _onProfileImageChanged,
    );

    _loadProfileImage();
    _loadProfile();
    _loadWellbeingSnapshot();
  }

  @override
  void dispose() {
    ProfileImageService.profileImageNotifier.removeListener(
      _onProfileImageChanged,
    );
    super.dispose();
  }

  // ============================================================
  // ALERTS (same style as every other screen)
  // Success: mint background + white check-circle icon
  // Error:   0xFFC96F5C background + white error icon + 1px border
  // ============================================================

  void _toast(String message, {bool isError = false}) {
    if (!mounted) return;

    final color = isError ? _alertError : _alertSuccess;
    final isWide = MediaQuery.of(context).size.width > 600;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                isError
                    ? Icons.error_outline_rounded
                    : Icons.check_circle_rounded,
                color: Colors.white,
                size: 22,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor: color,
          behavior: SnackBarBehavior.floating,
          elevation: 4,
          // SnackBar does not allow width and margin together.
          width: isWide ? 420 : null,
          margin: isWide ? null : const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: color, width: 1),
          ),
        ),
      );
  }

  // ============================================================
  // LOADING: PROFILE IMAGE
  // ============================================================

  Future<void> _loadProfileImage() async {
    final image = await ProfileImageService.getProfileImage();

    if (!mounted) return;

    setState(() {
      _profileImage = image;
      _isLoadingProfileImage = false;
    });

    // Keep the shared notifier in sync with the saved image.
    if (ProfileImageService.profileImageNotifier.value?.path != image?.path) {
      ProfileImageService.profileImageNotifier.value = image;
    }
  }

  void _onProfileImageChanged() {
    if (!mounted) return;

    setState(() {
      _profileImage = ProfileImageService.profileImageNotifier.value;
      _isLoadingProfileImage = false;
    });
  }

  // ============================================================
  // LOADING: PROFILE
  // ============================================================

  Future<void> _loadProfile() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('logged_in_email');

      if (email == null || email.isEmpty) {
        if (!mounted) return;
        setState(() => _isLoadingProfile = false);
        return;
      }

      final baseUrl = dotenv.env['API_BASE_URL'];

      if (baseUrl == null || baseUrl.isEmpty) {
        if (!mounted) return;
        setState(() => _isLoadingProfile = false);
        return;
      }

      final response = await http.get(
        Uri.parse(
          '$baseUrl/api/auth/profile?email=${Uri.encodeComponent(email)}',
        ),
        headers: {'Content-Type': 'application/json'},
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final user = responseData['user'];

        setState(() {
          _fullName = user['fullName'] ?? '';
          _email = user['email'] ?? '';
          _isLoadingProfile = false;
        });
      } else {
        setState(() => _isLoadingProfile = false);
        _toast('Unable to load your profile.', isError: true);
      }
    } catch (error) {
      if (!mounted) return;

      setState(() => _isLoadingProfile = false);
      _toast('Could not connect to the MindMate server.', isError: true);
    }
  }

  // ============================================================
  // LOADING: WELLBEING SNAPSHOT
  // ============================================================

  double _moodToValue(String mood) {
    switch (mood) {
      case 'Low':
        return 2.0;
      case 'Okay':
        return 4.0;
      case 'Neutral':
        return 5.0;
      case 'Good':
        return 7.0;
      case 'Great':
        return 9.0;
      default:
        return 5.0;
    }
  }

  double _checkInScore(CheckIn checkIn) {
    final moodValue = _moodToValue(checkIn.mood);
    return (moodValue + checkIn.energyLevel + checkIn.sleepQuality) / 3;
  }

  DateTime _dateOnly(DateTime date) {
    final local = date.toLocal();
    return DateTime(local.year, local.month, local.day);
  }

  DateTime _startOfCurrentWeek() {
    final today = _dateOnly(DateTime.now());
    return today.subtract(Duration(days: today.weekday - 1));
  }

  Future<void> _loadWellbeingSnapshot() async {
    try {
      final checkIns = await CheckInService.getCheckIns();

      if (!mounted) return;

      final startOfWeek = _startOfCurrentWeek();
      final endOfWeek = startOfWeek.add(const Duration(days: 7));

      final currentWeekCheckIns = checkIns.where((checkIn) {
        final date = _dateOnly(checkIn.createdAt);
        return !date.isBefore(startOfWeek) && date.isBefore(endOfWeek);
      }).toList();

      double wellbeingScore = 0;

      if (currentWeekCheckIns.isNotEmpty) {
        final total = currentWeekCheckIns.fold<double>(
          0,
              (sum, checkIn) => sum + _checkInScore(checkIn),
        );
        wellbeingScore = total / currentWeekCheckIns.length;
      }

      setState(() {
        _wellbeingScore = wellbeingScore;
        _checkIns = currentWeekCheckIns.length;
        _currentStreak = _calculateCurrentStreak(checkIns);
        _isLoadingWellbeing = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _wellbeingScore = 0;
        _checkIns = 0;
        _currentStreak = 0;
        _isLoadingWellbeing = false;
      });

      _toast('Unable to load your wellbeing snapshot.', isError: true);
    }
  }

  int _calculateCurrentStreak(List<CheckIn> checkIns) {
    if (checkIns.isEmpty) return 0;

    final completedDates = <DateTime>{
      for (final checkIn in checkIns) _dateOnly(checkIn.createdAt),
    };

    DateTime currentDate = _dateOnly(DateTime.now());

    // No check-in today: the streak can continue from yesterday.
    if (!completedDates.contains(currentDate)) {
      currentDate = currentDate.subtract(const Duration(days: 1));
    }

    int streak = 0;

    while (completedDates.contains(currentDate)) {
      streak++;
      currentDate = currentDate.subtract(const Duration(days: 1));
    }

    return streak;
  }

  // ============================================================
  // NAVIGATION HELPERS
  // ============================================================

  void _goBack() {
    if (widget.onBackToHome != null) {
      widget.onBackToHome!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  void _openScreen(Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  Future<void> _openPersonalInformation() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PersonalInformationScreen()),
    );

    if (!mounted) return;
    _loadProfile();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        // Hides scrollbars on this screen (scrolling still works).
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(
            scrollbars: false,
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final w = constraints.maxWidth;
              final isDesktop = w >= _Bp.desktop;
              _isDesktop = isDesktop;
              final hPad = w >= _Bp.tablet ? 32.0 : 20.0;
              final contentMax =
              isDesktop ? _Bp.maxWidth : _Bp.narrowMaxWidth;

              return Column(
                children: [
                  // Fixed header with the mint line underneath.
                  _buildHeader(hPad, contentMax, isDesktop),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: contentMax),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(hPad, 24, hPad, 44),
                            child: isDesktop
                                ? _buildDesktopBody()
                                : _buildStackedBody(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  /// Phones & tablets: one column.
  Widget _buildStackedBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildProfileHero(),
        const SizedBox(height: 20),
        _buildWellbeingSnapshot(),
        const SizedBox(height: 30),
        _buildAccountSection(),
        const SizedBox(height: 28),
        _buildPrivacySection(),
        const SizedBox(height: 30),
        _buildLogoutButton(),
        const SizedBox(height: 24),
        _buildFooter(),
      ],
    );
  }

  /// Desktop web:
  ///  row 1: hero + snapshot (same height)
  ///  row 2: Account (+ logout) | Privacy & Safety
  ///  footer centered underneath
  Widget _buildDesktopBody() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(flex: 6, child: _buildProfileHero()),
              const SizedBox(width: 24),
              Expanded(flex: 5, child: _buildWellbeingSnapshot(fill: true)),
            ],
          ),
        ),
        const SizedBox(height: 36),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildAccountSection(),
                  const SizedBox(height: 24),
                  _buildLogoutButton(),
                ],
              ),
            ),
            const SizedBox(width: 24),
            Expanded(child: _buildPrivacySection()),
          ],
        ),
        const SizedBox(height: 36),
        _buildFooter(),
      ],
    );
  }

  // ============================================================
  // HEADER (back button on mobile/tablet only, mint line below)
  // ============================================================

  Widget _buildHeader(double hPad, double contentMax, bool isDesktop) {
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: contentMax),
        child: Padding(
          padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 0),
          child: Column(
            children: [
              Row(
                children: [
                  if (!isDesktop) ...[
                    _buildBackButton(),
                    const SizedBox(width: 14),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Profile',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.navy,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Your account and wellbeing space',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: AppColors.navy.withValues(alpha: 0.5),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              // Mint line: same width as the page content.
              Container(
                height: 1.5,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.mint.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBackButton() {
    return Tooltip(
      message: 'Back',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            onTap: _goBack,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderMint),
              ),
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                color: AppColors.navy,
                size: 18,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // PROFILE HERO
  // ============================================================

  Widget _buildProfileHero() {
    final displayName = _isLoadingProfile
        ? 'Loading...'
        : (_fullName.isEmpty ? 'Your Name' : _fullName);

    final displayEmail = _isLoadingProfile
        ? 'Loading...'
        : (_email.isEmpty ? 'No email available' : _email);

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(_isDesktop ? 28 : 22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.navy, Color(0xFF243E4D)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.12),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.passthrough,
          clipBehavior: Clip.none,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(
                  children: [
                    _buildAvatar(),
                    SizedBox(width: _isDesktop ? 20 : 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: _isDesktop ? 25 : 21,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            displayEmail,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.62),
                              fontSize: _isDesktop ? 13.5 : 12,
                            ),
                          ),
                          const SizedBox(height: 11),
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.mint.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color:
                                    AppColors.mint.withValues(alpha: 0.2),
                                  ),
                                ),
                                child: const Text(
                                  'MEMBER',
                                  style: TextStyle(
                                    color: AppColors.mint,
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Since 2026',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.45),
                                  fontSize: 10.5,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Tooltip(
                      message: 'Edit personal information',
                      child: MouseRegion(
                        cursor: SystemMouseCursors.click,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: _openPersonalInformation,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.08),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.10),
                                ),
                              ),
                              child: const Icon(
                                Icons.edit_outlined,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  height: 1,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    const Icon(
                      Icons.verified_user_rounded,
                      color: AppColors.mint,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Your wellbeing journey is private and personal.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.6),
                          fontSize: 11.5,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar() {
    final double size = _isDesktop ? 92 : 72;
    Widget child;

    if (_isLoadingProfileImage) {
      child = const Center(
        child: SizedBox(
          width: 28,
          height: 28,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: AppColors.mint,
          ),
        ),
      );
    } else if (_profileImage != null && !kIsWeb) {
      // Image.file is not supported on web, so the icon is shown there.
      child = ClipOval(
        child: Image.file(
          _profileImage!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Icon(
            Icons.person_rounded,
            color: AppColors.mint,
            size: _isDesktop ? 46 : 38,
          ),
        ),
      );
    } else {
      child = Icon(
        Icons.person_rounded,
        color: AppColors.mint,
        size: _isDesktop ? 46 : 38,
      );
    }

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.lightMint,
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.85),
          width: 2.5,
        ),
      ),
      child: child,
    );
  }

  // ============================================================
  // WELLBEING SNAPSHOT
  // ============================================================

  Widget _buildWellbeingSnapshot({bool fill = false}) {
    final Widget body = _isLoadingWellbeing
        ? const SizedBox(
      height: 80,
      child: Center(
        child: SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: AppColors.mint,
          ),
        ),
      ),
    )
        : IntrinsicHeight(
      child: Row(
        children: [
          Expanded(
            child: _buildSnapshotMetric(
              value: _wellbeingScore.toStringAsFixed(1),
              label: 'Wellbeing',
              suffix: '/10',
              icon: Icons.insights_outlined,
            ),
          ),
          _buildMetricDivider(),
          Expanded(
            child: _buildSnapshotMetric(
              value: '$_currentStreak',
              label: 'Day streak',
              suffix: _currentStreak == 1 ? ' day' : ' days',
              icon: Icons.local_fire_department_outlined,
            ),
          ),
          _buildMetricDivider(),
          Expanded(
            child: _buildSnapshotMetric(
              value: '$_checkIns',
              label: 'Check-ins',
              suffix: '',
              icon: Icons.check_circle_outline_rounded,
            ),
          ),
        ],
      ),
    );

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(_isDesktop ? 28 : 20),
      decoration: _cardDecoration(radius: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.lightMint,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(
                  Icons.insights_rounded,
                  color: AppColors.mint,
                  size: 19,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Wellbeing Snapshot',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.lightMint,
                  borderRadius: BorderRadius.circular(100),
                ),
                child: const Text(
                  'This week',
                  style: TextStyle(
                    color: AppColors.mint,
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          if (fill) Expanded(child: Center(child: body)) else body,
        ],
      ),
    );
  }

  Widget _buildSnapshotMetric({
    required String value,
    required String label,
    required String suffix,
    required IconData icon,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: AppColors.mint, size: _isDesktop ? 24 : 21),
        const SizedBox(height: 9),
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            children: [
              TextSpan(
                text: value,
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: _isDesktop ? 30 : 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              TextSpan(
                text: suffix,
                style: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.45),
                  fontSize: _isDesktop ? 12 : 10.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.5),
            fontSize: _isDesktop ? 12.5 : 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildMetricDivider() {
    return Container(
      width: 1,
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: AppColors.borderMint,
    );
  }

  // ============================================================
  // SECTIONS
  // ============================================================

  Widget _buildSectionHeader(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.navy,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.25,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.45),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildAccountSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          'Account',
          'Your personal MindMate information',
        ),
        const SizedBox(height: 14),
        _buildSettingsCard(
          children: [
            _buildSettingsTile(
              icon: Icons.person_outline_rounded,
              title: 'Personal Information',
              subtitle: 'Update your name and profile photo',
              onTap: _openPersonalInformation,
            ),
            _buildDivider(),
            _buildSettingsTile(
              icon: Icons.email_outlined,
              title: 'Email Address',
              subtitle: _isLoadingProfile
                  ? 'Loading...'
                  : (_email.isEmpty ? 'No email available' : _email),
              onTap: () => _openScreen(const EmailAddressScreen()),
            ),
            _buildDivider(),
            _buildSettingsTile(
              icon: Icons.lock_outline_rounded,
              title: 'Password & Security',
              subtitle: 'Change password and account security',
              onTap: () => _openScreen(const PasswordSecurityScreen()),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPrivacySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          'Privacy & Safety',
          'Manage your information and support options',
        ),
        const SizedBox(height: 14),
        _buildSettingsCard(
          children: [
            _buildSettingsTile(
              icon: Icons.tune_rounded,
              title: 'Wellbeing Preferences',
              subtitle: 'Manage reminders and personalize your experience',
              onTap: () => _openScreen(const WellbeingPreferencesScreen()),
            ),
            _buildDivider(),
            _buildSettingsTile(
              icon: Icons.shield_outlined,
              title: 'Safety & Support',
              subtitle: 'Access support options when you need them',
              onTap: () => _openScreen(const SafetySupportScreen()),
            ),
            _buildDivider(),
            _buildSettingsTile(
              icon: Icons.help_outline_rounded,
              title: 'Help & Support',
              subtitle: 'FAQs, guidance and assistance',
              onTap: () => _openScreen(const HelpSupportScreen()),
            ),
            _buildDivider(),
            _buildSettingsTile(
              icon: Icons.info_outline_rounded,
              title: 'About MindMate',
              subtitle: 'Version 1.0.0 and application information',
              onTap: () => _openScreen(const AboutMindMateScreen()),
            ),
          ],
        ),
      ],
    );
  }

  // ============================================================
  // SETTINGS CARD / TILE
  // ============================================================

  BoxDecoration _cardDecoration({double radius = 20}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: AppColors.borderMint),
      boxShadow: [
        BoxShadow(
          color: AppColors.navy.withValues(alpha: 0.03),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  Widget _buildSettingsCard({required List<Widget> children}) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: _cardDecoration(radius: 16),
      child: Column(children: children),
    );
  }

  Widget _buildSettingsTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          hoverColor: AppColors.lightMint.withValues(alpha: 0.5),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.lightMint,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, color: AppColors.mint, size: 21),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          color: AppColors.navy,
                          fontSize: _isDesktop ? 15 : 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.navy.withValues(alpha: 0.5),
                          fontSize: _isDesktop ? 12.5 : 11.5,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppColors.navy.withValues(alpha: 0.3),
                  size: 14,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Padding(
      padding: const EdgeInsets.only(left: 74, right: 18),
      child: Divider(
        height: 1,
        thickness: 0.7,
        color: AppColors.borderMint.withValues(alpha: 0.8),
      ),
    );
  }

  // ============================================================
  // LOGOUT
  // ============================================================

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton.icon(
        onPressed: _showLogoutDialog,
        icon: const Icon(Icons.logout_rounded, size: 18),
        label: const Text(
          'Log Out',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: _alertError,
          side: const BorderSide(color: Color(0xFFEED8D1)),
          backgroundColor: const Color(0xFFFFFAF8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppColors.background,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: const Text(
            'Log out?',
            style: TextStyle(
              color: AppColors.navy,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 360),
            child: Text(
              'Are you sure you want to log out of MindMate?',
              style: TextStyle(
                color: AppColors.navy.withValues(alpha: 0.6),
                fontSize: 13.5,
                height: 1.4,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Cancel',
                style: TextStyle(color: AppColors.navy),
              ),
            ),
            FilledButton(
              onPressed: () async {
                // Grab the navigator before any await.
                final navigator = Navigator.of(this.context);

                Navigator.pop(dialogContext);

                final prefs = await SharedPreferences.getInstance();
                await prefs.remove('logged_in_email');
                await prefs.remove('auth_token');

                ProfileImageService.clearCurrentImage();

                if (!mounted) return;

                navigator.pushNamedAndRemoveUntil('/login', (route) => false);
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.mint,
              ),
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // FOOTER
  // ============================================================

  Widget _buildFooter() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.lock_outline_rounded,
              color: AppColors.mint,
              size: 14,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                'Your wellbeing information is private',
                style: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.45),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'MindMate • Version 1.0.0',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.3),
            fontSize: 10.5,
          ),
        ),
      ],
    );
  }
}
