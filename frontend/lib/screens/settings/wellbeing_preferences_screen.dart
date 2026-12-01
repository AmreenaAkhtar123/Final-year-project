import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_colors.dart';
import '../../core/services/notification_service.dart';
import '../../core/services/student_mode_service.dart';

// Same breakpoints as the home, check-in and password screens.
const double _kTablet = 600;
const double _kDesktop = 900;

class WellbeingPreferencesScreen extends StatefulWidget {
  const WellbeingPreferencesScreen({super.key});

  @override
  State<WellbeingPreferencesScreen> createState() =>
      _WellbeingPreferencesScreenState();
}

class _WellbeingPreferencesScreenState
    extends State<WellbeingPreferencesScreen> {
  bool _dailyCheckIn = true;
  bool _exerciseSuggestions = true;
  bool _weeklyInsights = true;
  bool _studentMode = true;

  String _preferredTime = 'Evening';

  static const List<String> _times = ['Morning', 'Afternoon', 'Evening', 'Night'];

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  // ==========================================================
  // LOGIC (unchanged behaviour)
  // ==========================================================

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    if (!mounted) return;

    setState(() {
      _dailyCheckIn = prefs.getBool('mindmate_daily_check_in') ?? true;
      _exerciseSuggestions =
          prefs.getBool('mindmate_exercise_suggestions') ?? true;
      _weeklyInsights = prefs.getBool('mindmate_weekly_insights') ?? true;
      _studentMode = prefs.getBool('mindmate_student_mode') ?? true;
      StudentModeService.isEnabled.value = _studentMode;
      _preferredTime = prefs.getString('mindmate_preferred_time') ?? 'Evening';
    });

    final notificationsEnabled =
    await NotificationService.instance.areNotificationsEnabled();

    if (!mounted) return;

    if (notificationsEnabled) {
      await _syncNotifications();
    } else {
      await NotificationService.instance.cancelAllReminders();
    }
  }

  Future<void> _saveBoolPreference(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
  }

  Future<void> _savePreferredTime(String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('mindmate_preferred_time', value);
  }

  Future<void> _syncNotifications() async {
    final notificationService = NotificationService.instance;

    await notificationService.initialize();

    // Do not schedule reminders without notification permission.
    final permissionGranted = await notificationService.areNotificationsEnabled();

    if (!permissionGranted) {
      await notificationService.cancelAllReminders();
      debugPrint('MindMate: Notifications disabled. All reminders cancelled.');
      return;
    }

    if (_dailyCheckIn) {
      await notificationService.scheduleDailyCheckIn(_preferredTime);
    } else {
      await notificationService.cancelDailyCheckIn();
    }

    if (_exerciseSuggestions) {
      await notificationService.scheduleExerciseSuggestion();
    } else {
      await notificationService.cancelExerciseSuggestion();
    }

    if (_weeklyInsights) {
      await notificationService.scheduleWeeklyInsights();
    } else {
      await notificationService.cancelWeeklyInsights();
    }
  }

  Future<bool> _requestNotificationPermission() async {
    final notificationService = NotificationService.instance;
    await notificationService.initialize();
    return await notificationService.requestPermission();
  }

  /// Shared handler for the three reminder switches.
  Future<void> _toggleReminder({
    required String key,
    required bool value,
    required void Function(bool) apply,
  }) async {
    if (value) {
      final granted = await _showNotificationPermissionDialog();
      if (!mounted || !granted) return;
    }

    setState(() => apply(value));

    await _saveBoolPreference(key, value);
    await _syncNotifications();
  }

  Future<void> _toggleStudentMode(bool value) async {
    setState(() => _studentMode = value);
    await StudentModeService.setEnabled(value);
  }

  Future<bool> _showNotificationPermissionDialog() async {
    final shouldContinue = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: AppColors.lightMint,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.borderMint),
                    ),
                    child: const Icon(
                      Icons.notifications_active_outlined,
                      color: AppColors.mint,
                      size: 31,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Turn on reminders?',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Allow notifications to get your daily check-in, exercise '
                        'suggestions and weekly insights, even when MindMate is '
                        'closed.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.navy.withValues(alpha: 0.6),
                      fontSize: 13.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(dialogContext, true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.mint,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Text(
                        'Allow notifications',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: TextButton(
                      onPressed: () => Navigator.pop(dialogContext, false),
                      child: Text(
                        'Not now',
                        style: TextStyle(
                          color: AppColors.navy.withValues(alpha: 0.6),
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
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
    );

    if (!mounted || shouldContinue != true) return false;

    return _requestNotificationPermission();
  }

  // ==========================================================
  // DERIVED VALUES
  // ==========================================================

  int get _activeReminders => [
    _dailyCheckIn,
    _exerciseSuggestions,
    _weeklyInsights,
  ].where((v) => v).length;

  IconData _timeIcon(String time) {
    switch (time) {
      case 'Morning':
        return Icons.wb_sunny_outlined;
      case 'Afternoon':
        return Icons.wb_sunny_rounded;
      case 'Evening':
        return Icons.wb_twilight_rounded;
      case 'Night':
        return Icons.nightlight_outlined;
      default:
        return Icons.schedule_outlined;
    }
  }

  // ==========================================================
  // SHARED BUILDING BLOCKS
  // ==========================================================

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderMint),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.03),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _cardTitle(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppColors.lightMint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.mint, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 16.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.55),
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Divider(
        height: 1,
        thickness: 1,
        color: AppColors.borderMint.withValues(alpha: 0.8),
      ),
    );
  }

  Widget _iconBox(IconData icon, {required bool active}) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: active ? AppColors.lightMint : AppColors.background,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: active
              ? AppColors.mint.withValues(alpha: 0.3)
              : AppColors.borderMint,
        ),
      ),
      child: Icon(
        icon,
        size: 21,
        color: active ? AppColors.mint : AppColors.navy.withValues(alpha: 0.38),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            _iconBox(icon, active: value),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: AppColors.navy.withValues(alpha: 0.55),
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Switch(
              value: value,
              onChanged: onChanged,
              thumbColor: const WidgetStatePropertyAll(Colors.white),
              trackColor: WidgetStateProperty.resolveWith((states) {
                return states.contains(WidgetState.selected)
                    ? AppColors.mint
                    : AppColors.navy.withValues(alpha: 0.18);
              }),
              trackOutlineColor:
              const WidgetStatePropertyAll(Colors.transparent),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeTile() {
    return InkWell(
      onTap: _selectPreferredTime,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(
          children: [
            _iconBox(_timeIcon(_preferredTime), active: true),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Check-in time',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Your daily reminder arrives in the $_preferredTime'
                        .replaceFirst('in the Night', 'at night'),
                    style: TextStyle(
                      color: AppColors.navy.withValues(alpha: 0.55),
                      fontSize: 12.5,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              decoration: BoxDecoration(
                color: AppColors.lightMint,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _preferredTime,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Icon(
              Icons.chevron_right_rounded,
              color: AppColors.navy.withValues(alpha: 0.4),
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // CARDS
  // ==========================================================

  Widget _buildReminderCard() {
    return _card(
      child: Column(
        children: [
          _cardTitle(
            Icons.notifications_none_rounded,
            'Reminders',
            'Choose which gentle nudges you want to receive.',
          ),
          const SizedBox(height: 4),
          _buildSwitchTile(
            icon: Icons.favorite_border_rounded,
            title: 'Daily check-in',
            subtitle: 'A reminder to check in with yourself.',
            value: _dailyCheckIn,
            onChanged: (v) => _toggleReminder(
              key: 'mindmate_daily_check_in',
              value: v,
              apply: (x) => _dailyCheckIn = x,
            ),
          ),
          _divider(),
          _buildSwitchTile(
            icon: Icons.spa_outlined,
            title: 'Exercise suggestions',
            subtitle: 'Short exercises based on how you are doing.',
            value: _exerciseSuggestions,
            onChanged: (v) => _toggleReminder(
              key: 'mindmate_exercise_suggestions',
              value: v,
              apply: (x) => _exerciseSuggestions = x,
            ),
          ),
          _divider(),
          _buildSwitchTile(
            icon: Icons.insights_outlined,
            title: 'Weekly insights',
            subtitle: 'A weekly summary of your wellbeing patterns.',
            value: _weeklyInsights,
            onChanged: (v) => _toggleReminder(
              key: 'mindmate_weekly_insights',
              value: v,
              apply: (x) => _weeklyInsights = x,
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildPersonalizationCard() {
    return _card(
      child: Column(
        children: [
          _cardTitle(
            Icons.tune_rounded,
            'Personalise',
            'Fit MindMate around your daily routine.',
          ),
          const SizedBox(height: 4),
          _buildTimeTile(),
          _divider(),
          _buildSwitchTile(
            icon: Icons.school_outlined,
            title: 'Student mode',
            subtitle: 'Show wellbeing content for exams, deadlines and burnout.',
            value: _studentMode,
            onChanged: _toggleStudentMode,
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }


  // ==========================================================
  // HEADER / INTRO / SUMMARY
  // ==========================================================

  Widget _buildTopBar() {
    return Row(
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: () => Navigator.of(context).maybePop(),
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
        const SizedBox(width: 14),
        const Expanded(
          child: Text(
            'Wellbeing Preferences',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
          decoration: BoxDecoration(
            color: AppColors.lightMint,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderMint),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.notifications_none_rounded,
                color: AppColors.mint,
                size: 15,
              ),
              const SizedBox(width: 7),
              Text(
                '$_activeReminders/3',
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildIntro({required bool wide}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          wide ? 'Make MindMate\nwork for you.' : 'Make MindMate work for you.',
          style: TextStyle(
            color: AppColors.navy,
            fontSize: wide ? 34 : 27,
            height: 1.12,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Set when and how MindMate reaches out so it fits your day.',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  BoxDecoration get _navyDecoration => BoxDecoration(
    gradient: const LinearGradient(
      colors: [AppColors.navy, Color(0xFF29495A)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ),
    borderRadius: BorderRadius.circular(24),
    boxShadow: [
      BoxShadow(
        color: AppColors.navy.withValues(alpha: 0.14),
        blurRadius: 22,
        offset: const Offset(0, 10),
      ),
    ],
  );

  Widget _summaryRow(IconData icon, String label, String value, bool on) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: on ? AppColors.mint : Colors.white.withValues(alpha: 0.08),
              shape: BoxShape.circle,
              border: Border.all(
                color: on ? AppColors.mint : Colors.white.withValues(alpha: 0.2),
              ),
            ),
            child: Icon(
              on ? Icons.check_rounded : icon,
              color: Colors.white.withValues(alpha: on ? 1 : 0.5),
              size: 13,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: on ? 1 : 0.6),
                fontSize: 13.5,
                fontWeight: on ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.white.withValues(alpha: on ? 0.8 : 0.45),
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  /// Compact summary for mobile / tablet.
  Widget _buildSummaryCompact() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _navyDecoration,
      child: Row(
        children: [
          SizedBox(
            width: 54,
            height: 54,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 54,
                  height: 54,
                  child: CircularProgressIndicator(
                    value: _activeReminders / 3,
                    strokeWidth: 5,
                    strokeCap: StrokeCap.round,
                    backgroundColor: Colors.white.withValues(alpha: 0.12),
                    valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.mint),
                  ),
                ),
                Text(
                  '$_activeReminders/3',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _activeReminders == 0
                      ? 'All reminders are off'
                      : '$_activeReminders reminders on',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _dailyCheckIn
                      ? 'Daily check-in: $_preferredTime'
                      '${_studentMode ? ' • Student mode on' : ''}'
                      : 'Turn on the daily check-in to build a habit.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.68),
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Summary panel for the desktop side column.
  Widget _buildSummaryPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: _navyDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 64,
                      height: 64,
                      child: CircularProgressIndicator(
                        value: _activeReminders / 3,
                        strokeWidth: 6,
                        strokeCap: StrokeCap.round,
                        backgroundColor: Colors.white.withValues(alpha: 0.12),
                        valueColor:
                        const AlwaysStoppedAnimation<Color>(AppColors.mint),
                      ),
                    ),
                    Text(
                      '$_activeReminders/3',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Text(
                  'Your setup',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.1)),
          const SizedBox(height: 10),
          _summaryRow(Icons.favorite_border_rounded, 'Daily check-in',
              _dailyCheckIn ? _preferredTime : 'Off', _dailyCheckIn),
          _summaryRow(Icons.spa_outlined, 'Exercise suggestions',
              _exerciseSuggestions ? 'On' : 'Off', _exerciseSuggestions),
          _summaryRow(Icons.insights_outlined, 'Weekly insights',
              _weeklyInsights ? 'On' : 'Off', _weeklyInsights),
          _summaryRow(Icons.school_outlined, 'Student mode',
              _studentMode ? 'On' : 'Off', _studentMode),
        ],
      ),
    );
  }

  // ==========================================================
  // TIME PICKER (bottom sheet on phones, dialog on larger screens)
  // ==========================================================

  Future<void> _applyTime(String time) async {
    setState(() => _preferredTime = time);

    await _savePreferredTime(time);
    await _syncNotifications();
  }

  Widget _timePickerContent(BuildContext ctx) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppColors.lightMint,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.borderMint),
              ),
              child: const Icon(
                Icons.schedule_outlined,
                color: AppColors.mint,
                size: 21,
              ),
            ),
            const SizedBox(width: 13),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Check-in time',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 19,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'When should MindMate remind you?',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        ..._times.map((time) {
          final selected = _preferredTime == time;

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: () async {
                  await _applyTime(time);
                  if (!ctx.mounted) return;
                  Navigator.pop(ctx);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 13,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.lightMint : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: selected ? AppColors.mint : AppColors.borderMint,
                      width: selected ? 1.4 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color:
                          selected ? Colors.white : AppColors.background,
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          _timeIcon(time),
                          color: AppColors.mint,
                          size: 19,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          time,
                          style: TextStyle(
                            color: AppColors.navy,
                            fontSize: 14.5,
                            fontWeight:
                            selected ? FontWeight.w800 : FontWeight.w600,
                          ),
                        ),
                      ),
                      if (selected)
                        const Icon(
                          Icons.check_circle_rounded,
                          color: AppColors.mint,
                          size: 21,
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 2),
        SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton(
            onPressed: () => Navigator.pop(ctx),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.navy,
              side: const BorderSide(color: AppColors.borderMint),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),
            child: const Text(
              'Cancel',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }

  void _selectPreferredTime() {
    final isLarge = MediaQuery.of(context).size.width >= _kTablet;

    if (isLarge) {
      showDialog<void>(
        context: context,
        builder: (ctx) => Dialog(
          backgroundColor: AppColors.background,
          insetPadding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(child: _timePickerContent(ctx)),
            ),
          ),
        ),
      );
      return;
    }

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Container(
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.borderMint,
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                const SizedBox(height: 20),
                _timePickerContent(ctx),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final w = constraints.maxWidth;
            final wide = w >= _kDesktop;
            final medium = !wide && w >= _kTablet;

            final hPad = wide
                ? 40.0
                : medium
                ? 28.0
                : 20.0;

            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1200),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(
                        hPad,
                        wide ? 28 : 16,
                        hPad,
                        wide ? 16 : 12,
                      ),
                      child: _buildTopBar(),
                    ),
                    Container(
                      height: 1.5,
                      margin: EdgeInsets.symmetric(horizontal: hPad),
                      decoration: BoxDecoration(
                        color: AppColors.mint.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: wide ? _buildWideBody(hPad) : _buildNarrowBody(hPad),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Desktop: fixed left panel (intro + live summary) and scrolling cards.
  Widget _buildWideBody(double hPad) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 360 + hPad,
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              scrollbars: false,
            ),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(hPad, 6, 22, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildIntro(wide: true),
                  const SizedBox(height: 26),
                  _buildSummaryPanel(),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context).copyWith(
              scrollbars: false,
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(6, 6, hPad, 40),
              child: Column(
                children: [
                  _buildReminderCard(),
                  const SizedBox(height: 18),
                  _buildPersonalizationCard(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Mobile / tablet: single scrolling column, centred on larger screens.
  Widget _buildNarrowBody(double hPad) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 36),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildIntro(wide: false),
                const SizedBox(height: 20),
                _buildSummaryCompact(),
                const SizedBox(height: 22),
                _buildReminderCard(),
                const SizedBox(height: 18),
                _buildPersonalizationCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
