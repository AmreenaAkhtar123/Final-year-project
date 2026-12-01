import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

// Same breakpoints as the home, check-in and about screens.
const double _kTablet = 600;
const double _kDesktop = 900;

const Color _kMuted = Color(0xFF71808A);
const Color _kNavyLight = Color(0xFF29495A);

enum _Phase { welcome, rateBefore, active, rateAfter, complete }

enum _ActivityType { notice, breathe, activate, release }

class BodyScanScreen extends StatefulWidget {
  const BodyScanScreen({super.key});

  @override
  State<BodyScanScreen> createState() => _BodyScanScreenState();
}

class _BodyScanScreenState extends State<BodyScanScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;

  Timer? _timer;

  _Phase _phase = _Phase.welcome;

  int _regionIndex = 0;
  int _activityIndex = 0;
  int _seconds = 8;
  bool _timerRunning = false;

  // Value shown on the rating slider (before / after).
  double _rating = 5;

  final Map<String, double> _beforeTension = {};
  final Map<String, double> _afterTension = {};

  static const List<_ScanRegion> _regions = [
    _ScanRegion(
      name: 'Face & Jaw',
      icon: Icons.face_retouching_natural_rounded,
      activities: [
        _ScanActivity(
          type: _ActivityType.notice,
          title: 'Notice your face',
          instruction:
          'Bring your attention to your forehead, eyes, cheeks and jaw. Notice what is already there without trying to change it.',
          duration: 8,
        ),
        _ScanActivity(
          type: _ActivityType.breathe,
          title: 'Soften with your breath',
          instruction:
          'Take a slow breath in. As you breathe out, let your forehead and the muscles around your eyes soften.',
          duration: 8,
        ),
        _ScanActivity(
          type: _ActivityType.release,
          title: 'Release your jaw',
          instruction:
          'Let your teeth separate slightly. Allow your tongue to rest naturally and let your jaw become heavy.',
          duration: 8,
        ),
      ],
    ),
    _ScanRegion(
      name: 'Neck & Shoulders',
      icon: Icons.accessibility_new_rounded,
      activities: [
        _ScanActivity(
          type: _ActivityType.notice,
          title: 'Find the tension',
          instruction:
          'Notice your neck and shoulders. Are they heavy, raised, tight, warm or relaxed?',
          duration: 8,
        ),
        _ScanActivity(
          type: _ActivityType.activate,
          title: 'Gently lift',
          instruction:
          'Slowly bring your shoulders toward your ears. Keep the movement gentle. Notice the feeling of tension.',
          duration: 6,
        ),
        _ScanActivity(
          type: _ActivityType.release,
          title: 'Let them drop',
          instruction:
          'Breathe out slowly and allow your shoulders to drop. Notice the difference between tension and release.',
          duration: 8,
        ),
      ],
    ),
    _ScanRegion(
      name: 'Chest & Breathing',
      icon: Icons.favorite_border_rounded,
      activities: [
        _ScanActivity(
          type: _ActivityType.notice,
          title: 'Observe your breathing',
          instruction:
          'Notice where you feel your breath most clearly. There is nothing you need to fix.',
          duration: 8,
        ),
        _ScanActivity(
          type: _ActivityType.breathe,
          title: 'Slow the exhale',
          instruction:
          'Breathe in gently. Then allow your exhale to become a little slower and longer.',
          duration: 10,
        ),
        _ScanActivity(
          type: _ActivityType.release,
          title: 'Create space',
          instruction:
          'Allow your chest and upper body to soften as you breathe out.',
          duration: 8,
        ),
      ],
    ),
    _ScanRegion(
      name: 'Arms & Hands',
      icon: Icons.pan_tool_alt_outlined,
      activities: [
        _ScanActivity(
          type: _ActivityType.notice,
          title: 'Notice your hands',
          instruction:
          'Feel your palms, fingers, wrists and arms. Notice temperature, pressure or tingling.',
          duration: 8,
        ),
        _ScanActivity(
          type: _ActivityType.activate,
          title: 'Gentle fist',
          instruction:
          'Make a gentle fist with both hands. Notice the tension without squeezing too hard.',
          duration: 6,
        ),
        _ScanActivity(
          type: _ActivityType.release,
          title: 'Open and release',
          instruction:
          'Slowly open your hands. Let your fingers loosen and notice the feeling of release.',
          duration: 8,
        ),
      ],
    ),
    _ScanRegion(
      name: 'Abdomen',
      icon: Icons.circle_outlined,
      activities: [
        _ScanActivity(
          type: _ActivityType.notice,
          title: 'Notice your abdomen',
          instruction:
          'Bring gentle attention to your abdomen. Notice movement as you breathe.',
          duration: 8,
        ),
        _ScanActivity(
          type: _ActivityType.breathe,
          title: 'Breathe into the belly',
          instruction:
          'Allow your abdomen to expand naturally as you breathe in and soften as you breathe out.',
          duration: 10,
        ),
        _ScanActivity(
          type: _ActivityType.release,
          title: 'Let your belly soften',
          instruction:
          'Release any unnecessary holding. Let your abdomen move naturally with each breath.',
          duration: 8,
        ),
      ],
    ),
    _ScanRegion(
      name: 'Back',
      icon: Icons.airline_seat_recline_normal_rounded,
      activities: [
        _ScanActivity(
          type: _ActivityType.notice,
          title: 'Feel the support',
          instruction:
          'Notice where your back meets the chair, bed or floor. Feel the support underneath you.',
          duration: 8,
        ),
        _ScanActivity(
          type: _ActivityType.breathe,
          title: 'Breathe into the back',
          instruction:
          'Imagine your breath creating gentle space around your upper and lower back.',
          duration: 8,
        ),
        _ScanActivity(
          type: _ActivityType.release,
          title: 'Allow support',
          instruction:
          'Let your back become a little heavier. You do not need to hold yourself up more than necessary.',
          duration: 8,
        ),
      ],
    ),
    _ScanRegion(
      name: 'Hips & Pelvis',
      icon: Icons.accessibility_rounded,
      activities: [
        _ScanActivity(
          type: _ActivityType.notice,
          title: 'Notice your weight',
          instruction:
          'Bring awareness to your hips and pelvis. Notice pressure, weight and contact with the surface beneath you.',
          duration: 8,
        ),
        _ScanActivity(
          type: _ActivityType.breathe,
          title: 'Ground yourself',
          instruction:
          'Take a slow breath and imagine your weight settling downward into the surface beneath you.',
          duration: 8,
        ),
        _ScanActivity(
          type: _ActivityType.release,
          title: 'Let yourself settle',
          instruction:
          'Allow your hips to become heavy and supported. There is nowhere else you need to be right now.',
          duration: 8,
        ),
      ],
    ),
    _ScanRegion(
      name: 'Legs',
      icon: Icons.directions_walk_rounded,
      activities: [
        _ScanActivity(
          type: _ActivityType.notice,
          title: 'Scan your legs',
          instruction:
          'Notice your thighs, knees and calves. Look for heaviness, tension, warmth or ease.',
          duration: 8,
        ),
        _ScanActivity(
          type: _ActivityType.activate,
          title: 'Gentle leg tension',
          instruction:
          'Gently press your feet or legs into the surface beneath you. Notice the muscles becoming active.',
          duration: 6,
        ),
        _ScanActivity(
          type: _ActivityType.release,
          title: 'Release completely',
          instruction:
          'Stop pressing and let your legs become heavy. Notice the contrast between effort and relaxation.',
          duration: 8,
        ),
      ],
    ),
    _ScanRegion(
      name: 'Feet',
      icon: Icons.directions_walk_outlined,
      activities: [
        _ScanActivity(
          type: _ActivityType.notice,
          title: 'Feel your feet',
          instruction:
          'Notice your ankles, heels, soles and toes. Feel the connection between your feet and the ground.',
          duration: 8,
        ),
        _ScanActivity(
          type: _ActivityType.activate,
          title: 'Feel the ground',
          instruction:
          'Gently press your feet into the ground. Notice the stability underneath you.',
          duration: 6,
        ),
        _ScanActivity(
          type: _ActivityType.release,
          title: 'Ground and release',
          instruction:
          'Relax your feet while keeping a gentle sense of connection with the ground.',
          duration: 8,
        ),
      ],
    ),
  ];

  // ==========================================================
  // LIFECYCLE
  // ==========================================================

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  // ==========================================================
  // STATE HELPERS
  // ==========================================================

  _ScanRegion get _region => _regions[_regionIndex];

  _ScanActivity get _activity => _region.activities[_activityIndex];

  int get _stepsPerRegion => _region.activities.length;

  double get _overallProgress {
    if (_phase == _Phase.welcome) return 0;
    if (_phase == _Phase.complete) return 1;

    final total = _regions.length * _stepsPerRegion;
    int done = _regionIndex * _stepsPerRegion;

    if (_phase == _Phase.active) {
      done += _activityIndex;
    } else if (_phase == _Phase.rateAfter) {
      done += _stepsPerRegion;
    }

    return done / total;
  }

  bool get _inSession =>
      _phase == _Phase.rateBefore ||
          _phase == _Phase.active ||
          _phase == _Phase.rateAfter;

  String _typeLabel(_ActivityType type) {
    switch (type) {
      case _ActivityType.notice:
        return 'Notice';
      case _ActivityType.breathe:
        return 'Breathe';
      case _ActivityType.activate:
        return 'Activate';
      case _ActivityType.release:
        return 'Release';
    }
  }

  IconData _typeIcon(_ActivityType type) {
    switch (type) {
      case _ActivityType.notice:
        return Icons.visibility_outlined;
      case _ActivityType.breathe:
        return Icons.air_rounded;
      case _ActivityType.activate:
        return Icons.flash_on_rounded;
      case _ActivityType.release:
        return Icons.spa_outlined;
    }
  }

  String _typeGuidance(_ActivityType type) {
    switch (type) {
      case _ActivityType.notice:
        return 'You do not need to change anything. Simply observe.';
      case _ActivityType.breathe:
        return 'Keep the breath comfortable. Never force or hold your breath.';
      case _ActivityType.activate:
        return 'Use gentle effort only. Stop if anything feels painful.';
      case _ActivityType.release:
        return 'Let the release happen naturally. Notice the contrast.';
    }
  }

  // ==========================================================
  // FLOW
  // ==========================================================

  void _beginScan() {
    _timer?.cancel();
    setState(() {
      _phase = _Phase.rateBefore;
      _regionIndex = 0;
      _activityIndex = 0;
      _rating = 5;
      _timerRunning = false;
      _beforeTension.clear();
      _afterTension.clear();
    });
  }

  void _confirmBefore() {
    _beforeTension[_region.name] = _rating;

    setState(() {
      _phase = _Phase.active;
      _activityIndex = 0;
      _seconds = _activity.duration;
      _timerRunning = true;
    });

    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (!_timerRunning) return;

      if (_seconds <= 1) {
        timer.cancel();
        setState(() {
          _seconds = 0;
          _timerRunning = false;
        });
      } else {
        setState(() => _seconds--);
      }
    });
  }

  void _toggleTimer() {
    if (_seconds == 0) {
      _moveForward();
      return;
    }

    setState(() => _timerRunning = !_timerRunning);

    if (_timerRunning) {
      _startTimer();
    }
  }

  void _moveForward() {
    _timer?.cancel();

    if (_activityIndex < _region.activities.length - 1) {
      setState(() {
        _activityIndex++;
        _seconds = _activity.duration;
        _timerRunning = true;
      });
      _startTimer();
      return;
    }

    setState(() {
      _phase = _Phase.rateAfter;
      // Start from the "before" value so the person only adjusts what changed.
      _rating = _beforeTension[_region.name] ?? 5;
      _timerRunning = false;
    });
  }

  void _confirmAfter() {
    _afterTension[_region.name] = _rating;

    if (_regionIndex < _regions.length - 1) {
      setState(() {
        _regionIndex++;
        _activityIndex = 0;
        _phase = _Phase.rateBefore;
        _rating = 5;
      });
    } else {
      setState(() => _phase = _Phase.complete);
    }
  }

  void _restart() {
    _timer?.cancel();

    setState(() {
      _phase = _Phase.welcome;
      _regionIndex = 0;
      _activityIndex = 0;
      _seconds = _regions[0].activities[0].duration;
      _timerRunning = false;
      _rating = 5;
      _beforeTension.clear();
      _afterTension.clear();
    });
  }

  // ==========================================================
  // SHARED BUILDING BLOCKS
  // ==========================================================

  Widget _card({
    required Widget child,
    EdgeInsets padding = const EdgeInsets.all(20),
    Color color = Colors.white,
  }) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: color,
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

  Widget _iconBadge(IconData icon, {double size = 38, Color? bg}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg ?? AppColors.lightMint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: AppColors.mint, size: size * 0.52),
    );
  }

  Widget _cardHeader(IconData icon, String title, [String? subtitle]) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _iconBadge(icon),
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
              if (subtitle != null) ...[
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
            ],
          ),
        ),
      ],
    );
  }

  Widget _primaryButton({
    required String label,
    required VoidCallback? onPressed,
    IconData? icon,
    double height = 56,
  }) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.mint,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 20),
              const SizedBox(width: 9),
            ],
            Text(
              label,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }

  Widget _secondaryButton({
    required String label,
    required VoidCallback onPressed,
    double height = 52,
  }) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy,
          backgroundColor: Colors.white,
          side: const BorderSide(color: AppColors.borderMint),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  Widget _privacyNote() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.lock_outline_rounded,
          color: AppColors.navy.withValues(alpha: 0.38),
          size: 14,
        ),
        const SizedBox(width: 6),
        Text(
          'Private. No camera. No microphone.',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.45),
            fontSize: 11.5,
          ),
        ),
      ],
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
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 250),
                        child: KeyedSubtree(
                          key: ValueKey(_phase == _Phase.welcome
                              ? 'welcome'
                              : _phase == _Phase.complete
                              ? 'complete'
                              : 'session'),
                          child: _phase == _Phase.welcome
                              ? _buildWelcome(wide, medium, hPad)
                              : _phase == _Phase.complete
                              ? _buildComplete(wide, medium, hPad)
                              : _buildSession(wide, medium, hPad),
                        ),
                      ),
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

  Widget _scroll({required EdgeInsets padding, required Widget child}) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: padding,
        child: child,
      ),
    );
  }

  /// Centres a column of content with a readable max width.
  Widget _narrowColumn({required double hPad, required List<Widget> children}) {
    return _scroll(
      padding: EdgeInsets.fromLTRB(hPad, 16, hPad, 36),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: children,
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // TOP BAR
  // ==========================================================

  Widget _buildTopBar() {
    final done = _phase == _Phase.complete
        ? _regions.length
        : _inSession
        ? (_phase == _Phase.rateAfter ? _regionIndex + 1 : _regionIndex)
        : 0;

    return Row(
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: () => Navigator.pop(context),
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
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Body Scan',
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              if (_inSession) ...[
                const SizedBox(height: 3),
                Text(
                  '$done of ${_regions.length} areas completed',
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.5),
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Material(
            color: AppColors.lightMint,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: _showHowItWorks,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.borderMint),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.info_outline_rounded,
                        color: AppColors.mint, size: 15),
                    SizedBox(width: 7),
                    Text(
                      'How it works',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // WELCOME
  // ==========================================================

  Widget _buildWelcomeIntro({required bool wide}) {
    return Column(
      crossAxisAlignment:
      wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        AnimatedBuilder(
          animation: _pulseController,
          builder: (context, child) {
            final scale = 1 + (_pulseController.value * 0.035);
            return Transform.scale(scale: scale, child: child);
          },
          child: Container(
            width: wide ? 112 : 104,
            height: wide ? 112 : 104,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.lightMint,
              border: Border.all(color: AppColors.borderMint, width: 2),
            ),
            child: Center(
              child: Text('🧘', style: TextStyle(fontSize: wide ? 50 : 46)),
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          wide ? 'Reconnect with\nyour body' : 'Reconnect with your body',
          textAlign: wide ? TextAlign.start : TextAlign.center,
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
          'A guided journey through your body to notice tension, release '
              'unnecessary effort and return to the present.',
          textAlign: wide ? TextAlign.start : TextAlign.center,
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.55,
          ),
        ),
      ],
    );
  }

  Widget _buildSessionInfo() {
    Widget item(IconData icon, String value, String label) {
      return Expanded(
        child: Column(
          children: [
            Icon(icon, color: AppColors.mint, size: 22),
            const SizedBox(height: 7),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: const TextStyle(color: _kMuted, fontSize: 11.5),
            ),
          ],
        ),
      );
    }

    Widget divider() =>
        Container(width: 1, height: 46, color: AppColors.borderMint);

    return _card(
      child: Row(
        children: [
          item(Icons.timer_outlined, '4 to 6 min', 'Duration'),
          divider(),
          item(Icons.accessibility_new_rounded, '${_regions.length} areas',
              'Body scan'),
          divider(),
          item(Icons.spa_outlined, 'Guided', 'Practice'),
        ],
      ),
    );
  }

  Widget _buildBenefits() {
    const benefits = [
      ('Notice', 'Become aware of physical sensations.'),
      ('Release', 'Practice letting go of unnecessary tension.'),
      ('Reconnect', 'Return your attention to the present moment.'),
    ];

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(Icons.self_improvement_rounded, 'What you will practise'),
          const SizedBox(height: 16),
          for (int i = 0; i < benefits.length; i++)
            Padding(
              padding:
              EdgeInsets.only(bottom: i == benefits.length - 1 ? 0 : 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: Icon(Icons.check_circle_rounded,
                        color: AppColors.mint, size: 18),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          benefits[i].$1,
                          style: const TextStyle(
                            color: AppColors.navy,
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          benefits[i].$2,
                          style: const TextStyle(
                            color: _kMuted,
                            fontSize: 12.5,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBeforeYouBegin() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.lightMint,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lightbulb_outline_rounded,
              color: AppColors.mint, size: 21),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Before you begin',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Sit or lie somewhere comfortable. Breathe naturally. If '
                      'any movement causes pain, skip it and carry on.',
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.65),
                    fontSize: 12.5,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcome(bool wide, bool medium, double hPad) {
    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 400 + hPad,
            child: _scroll(
              padding: EdgeInsets.fromLTRB(hPad, 22, 22, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildWelcomeIntro(wide: true),
                  const SizedBox(height: 28),
                  _primaryButton(
                    label: 'Begin body scan',
                    icon: Icons.play_arrow_rounded,
                    onPressed: _beginScan,
                  ),
                  const SizedBox(height: 14),
                  _privacyNote(),
                ],
              ),
            ),
          ),
          Expanded(
            child: _scroll(
              padding: EdgeInsets.fromLTRB(6, 22, hPad, 40),
              child: Column(
                children: [
                  _buildSessionInfo(),
                  const SizedBox(height: 18),
                  _buildBenefits(),
                  const SizedBox(height: 18),
                  _buildBeforeYouBegin(),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return _narrowColumn(
      hPad: hPad,
      children: [
        _buildWelcomeIntro(wide: false),
        const SizedBox(height: 26),
        _buildSessionInfo(),
        const SizedBox(height: 18),
        _buildBenefits(),
        const SizedBox(height: 18),
        _buildBeforeYouBegin(),
        const SizedBox(height: 26),
        _primaryButton(
          label: 'Begin body scan',
          icon: Icons.play_arrow_rounded,
          onPressed: _beginScan,
        ),
        const SizedBox(height: 14),
        _privacyNote(),
      ],
    );
  }

  // ==========================================================
  // SESSION
  // ==========================================================

  Widget _buildSession(bool wide, bool medium, double hPad) {
    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 360 + hPad,
            child: _scroll(
              padding: EdgeInsets.fromLTRB(hPad, 6, 22, 32),
              child: _buildProgressPanel(),
            ),
          ),
          Expanded(
            child: _scroll(
              padding: EdgeInsets.fromLTRB(6, 6, hPad, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildRegionHeader(),
                  const SizedBox(height: 18),
                  _buildPhaseContent(twoCol: true),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return _narrowColumn(
      hPad: hPad,
      children: [
        _buildProgressCompact(),
        const SizedBox(height: 20),
        _buildRegionHeader(),
        const SizedBox(height: 18),
        _buildPhaseContent(twoCol: medium),
      ],
    );
  }

  Widget _buildPhaseContent({required bool twoCol}) {
    switch (_phase) {
      case _Phase.rateBefore:
        return _buildRatingCard(
          title: 'Check in with your ${_region.name.toLowerCase()}',
          subtitle: 'How much tension do you notice here right now?',
          buttonLabel: 'Start this area',
          onPressed: _confirmBefore,
        );
      case _Phase.rateAfter:
        return _buildRatingCard(
          title: 'How does your ${_region.name.toLowerCase()} feel now?',
          subtitle: 'Compare what you notice now with how it felt before.',
          buttonLabel: _regionIndex == _regions.length - 1
              ? 'Finish scan'
              : 'Continue to next area',
          onPressed: _confirmAfter,
        );
      default:
        return _buildActivity(twoCol: twoCol);
    }
  }

  Widget _buildRegionHeader() {
    final label = _phase == _Phase.active
        ? 'Step ${_activityIndex + 1} of $_stepsPerRegion'
        : _phase == _Phase.rateBefore
        ? 'Before'
        : 'After';

    return Row(
      children: [
        _iconBadge(_region.icon, size: 46),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Area ${_regionIndex + 1} of ${_regions.length}',
                style: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.5),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _region.name,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: AppColors.lightMint,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  // ---------- progress ----------

  Widget _progressRing(double size, double stroke, double fontSize) {
    final progress = _overallProgress;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size,
            height: size,
            child: CircularProgressIndicator(
              value: progress,
              strokeWidth: stroke,
              strokeCap: StrokeCap.round,
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.mint),
            ),
          ),
          Text(
            '${(progress * 100).round()}%',
            style: TextStyle(
              color: Colors.white,
              fontSize: fontSize,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _navyDecoration(double radius, double blur) {
    return BoxDecoration(
      gradient: const LinearGradient(
        colors: [AppColors.navy, _kNavyLight],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: AppColors.navy.withValues(alpha: 0.15),
          blurRadius: blur,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }

  Widget _buildProgressCompact() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _navyDecoration(22, 20),
      child: Row(
        children: [
          _progressRing(54, 5, 12),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your progress',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Currently on ${_region.name.toLowerCase()}.',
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

  Widget _buildProgressPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: _navyDecoration(26, 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _progressRing(64, 6, 14),
              const SizedBox(width: 16),
              const Expanded(
                child: Text(
                  'Your progress',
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
          const SizedBox(height: 12),
          for (int i = 0; i < _regions.length; i++) _panelRow(i),
        ],
      ),
    );
  }

  Widget _panelRow(int i) {
    final done = i < _regionIndex;
    final current = i == _regionIndex;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: done
                  ? AppColors.mint
                  : current
                  ? AppColors.mint.withValues(alpha: 0.22)
                  : Colors.white.withValues(alpha: 0.08),
              shape: BoxShape.circle,
              border: Border.all(
                color: done || current
                    ? AppColors.mint
                    : Colors.white.withValues(alpha: 0.2),
              ),
            ),
            child: done
                ? const Icon(Icons.check_rounded, color: Colors.white, size: 14)
                : null,
          ),
          const SizedBox(width: 12),
          Text(
            _regions[i].name,
            style: TextStyle(
              color: Colors.white.withValues(alpha: done || current ? 1 : 0.6),
              fontSize: 13.5,
              fontWeight: current ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- rating ----------

  Widget _buildRatingCard({
    required String title,
    required String subtitle,
    required String buttonLabel,
    required VoidCallback onPressed,
  }) {
    return _card(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(Icons.tune_rounded, title, subtitle),
          const SizedBox(height: 26),
          Center(
            child: Column(
              children: [
                Text(
                  _rating.round().toString(),
                  style: const TextStyle(
                    color: AppColors.mint,
                    fontSize: 54,
                    height: 1,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'tension out of 10',
                  style: TextStyle(color: _kMuted, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.mint,
              inactiveTrackColor: AppColors.lightMint,
              thumbColor: AppColors.mint,
              overlayColor: AppColors.mint.withValues(alpha: 0.14),
              trackHeight: 6,
              thumbShape:
              const RoundSliderThumbShape(enabledThumbRadius: 10),
            ),
            child: Slider(
              value: _rating,
              min: 0,
              max: 10,
              divisions: 10,
              onChanged: (v) => setState(() => _rating = v),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Relaxed',
                    style: TextStyle(
                        color: AppColors.navy.withValues(alpha: 0.4),
                        fontSize: 11)),
                Text('Very tense',
                    style: TextStyle(
                        color: AppColors.navy.withValues(alpha: 0.4),
                        fontSize: 11)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _primaryButton(label: buttonLabel, onPressed: onPressed),
        ],
      ),
    );
  }

  // ---------- activity ----------

  Widget _buildActivity({required bool twoCol}) {
    final activityCard = _buildActivityCard();
    final timerCard = _buildTimerCard();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (twoCol)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(flex: 6, child: activityCard),
                const SizedBox(width: 18),
                Expanded(flex: 4, child: timerCard),
              ],
            ),
          )
        else ...[
          activityCard,
          const SizedBox(height: 18),
          timerCard,
        ],
        const SizedBox(height: 18),
        _buildGuidance(),
        const SizedBox(height: 22),
        _buildSessionButtons(),
      ],
    );
  }

  Widget _buildActivityCard() {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 350),
      child: Container(
        key: ValueKey('${_regionIndex}_$_activityIndex'),
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
        decoration: _navyDecoration(28, 22),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: AppColors.mint.withValues(alpha: 0.14),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.mint.withValues(alpha: 0.35),
                ),
              ),
              child: Icon(
                _typeIcon(_activity.type),
                color: AppColors.mint,
                size: 29,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.mint.withValues(alpha: 0.13),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _typeLabel(_activity.type),
                style: const TextStyle(
                  color: AppColors.mint,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              _activity.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 23,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _activity.instruction,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xD9FFFFFF),
                fontSize: 14,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimerCard() {
    final duration = _activity.duration;
    final progress = duration == 0 ? 0.0 : _seconds / duration;

    return _card(
      padding: const EdgeInsets.all(22),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 112,
                height: 112,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 8,
                  strokeCap: StrokeCap.round,
                  backgroundColor: AppColors.lightMint,
                  valueColor:
                  const AlwaysStoppedAnimation<Color>(AppColors.mint),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '$_seconds',
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontSize: 32,
                      height: 1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  const Text(
                    'seconds',
                    style: TextStyle(color: _kMuted, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            _seconds == 0
                ? 'Time complete'
                : _timerRunning
                ? 'Stay with the sensation'
                : 'Paused',
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGuidance() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightMint,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_outline_rounded,
              color: AppColors.mint, size: 20),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              _typeGuidance(_activity.type),
              style: TextStyle(
                color: AppColors.navy.withValues(alpha: 0.65),
                fontSize: 13,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSessionButtons() {
    final isComplete = _seconds == 0;
    final isLast = _activityIndex == _stepsPerRegion - 1;

    final main = _primaryButton(
      label: isComplete
          ? (isLast ? 'Rate this area' : 'Next step')
          : _timerRunning
          ? 'Pause'
          : 'Resume',
      icon: isComplete
          ? Icons.arrow_forward_rounded
          : _timerRunning
          ? Icons.pause_rounded
          : Icons.play_arrow_rounded,
      onPressed: isComplete ? _moveForward : _toggleTimer,
    );

    if (isComplete) return main;

    return Column(
      children: [
        main,
        const SizedBox(height: 10),
        _secondaryButton(
          label: isLast ? 'Skip to rating' : 'Skip step',
          onPressed: _moveForward,
          height: 48,
        ),
      ],
    );
  }

  // ==========================================================
  // COMPLETE
  // ==========================================================

  double get _beforeAverage => _beforeTension.isEmpty
      ? 0.0
      : _beforeTension.values.reduce((a, b) => a + b) / _beforeTension.length;

  double get _afterAverage => _afterTension.isEmpty
      ? 0.0
      : _afterTension.values.reduce((a, b) => a + b) / _afterTension.length;

  Widget _buildCompleteHero({required bool wide}) {
    return Column(
      crossAxisAlignment:
      wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Container(
          width: 88,
          height: 88,
          decoration: BoxDecoration(
            color: AppColors.lightMint,
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.borderMint, width: 2),
          ),
          child: const Icon(Icons.check_rounded,
              color: AppColors.mint, size: 46),
        ),
        const SizedBox(height: 20),
        Text(
          'Body scan complete',
          textAlign: wide ? TextAlign.start : TextAlign.center,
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
          'You took a few minutes to slow down, notice and reconnect.',
          textAlign: wide ? TextAlign.start : TextAlign.center,
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.55,
          ),
        ),
      ],
    );
  }

  Widget _buildComparisonCard() {
    final before = _beforeAverage;
    final after = _afterAverage;
    final change = before - after;

    final changeText = change.abs() < 0.05
        ? '0.0'
        : '${change > 0 ? '−' : '+'}${change.abs().toStringAsFixed(1)}';

    Widget column(String label, String value, Color color) {
      return Expanded(
        child: Column(
          children: [
            Text(label, style: const TextStyle(color: _kMuted, fontSize: 12)),
            const SizedBox(height: 5),
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
            const Text('out of 10',
                style: TextStyle(color: _kMuted, fontSize: 10.5)),
          ],
        ),
      );
    }

    Widget divider() =>
        Container(width: 1, height: 60, color: AppColors.borderMint);

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(Icons.tune_rounded, 'Your body check-in',
              'Average tension across all areas.'),
          const SizedBox(height: 20),
          Row(
            children: [
              column('Before', before.toStringAsFixed(1), AppColors.navy),
              divider(),
              column('After', after.toStringAsFixed(1), AppColors.mint),
              divider(),
              column(
                'Change',
                changeText,
                change > 0 ? AppColors.mint : const Color(0xFF9A8F72),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAreaSummary() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(Icons.accessibility_new_rounded, 'Body awareness map',
              'Tension before and after, for each area.'),
          const SizedBox(height: 18),
          for (int i = 0; i < _regions.length; i++) _areaRow(_regions[i], i),
        ],
      ),
    );
  }

  Widget _areaRow(_ScanRegion region, int i) {
    final before = _beforeTension[region.name] ?? 0;
    final after = _afterTension[region.name] ?? 0;

    return Padding(
      padding: EdgeInsets.only(bottom: i == _regions.length - 1 ? 0 : 14),
      child: Row(
        children: [
          _iconBadge(region.icon, size: 34),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  region.name,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: after / 10,
                    minHeight: 5,
                    backgroundColor: AppColors.lightMint,
                    valueColor:
                    const AlwaysStoppedAnimation<Color>(AppColors.mint),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.lightMint,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '${before.round()} → ${after.round()}',
              style: const TextStyle(
                color: AppColors.navy,
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReflection() {
    final change = _beforeAverage - _afterAverage;
    final String message;

    if (change > 1) {
      message =
      'You noticed a meaningful change in overall tension during this session. Keep using body awareness as a short reset when you need it.';
    } else if (change > 0) {
      message =
      'You noticed some change in tension. Even small shifts in awareness can be useful. You can return to this practice whenever you need a pause.';
    } else {
      message =
      'Not every body scan produces an immediate change. The goal is awareness rather than forcing relaxation. You can simply notice and continue.';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.lightMint,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _iconBadge(Icons.auto_awesome_rounded, size: 40, bg: Colors.white),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'MindMate reflection',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  message,
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.65),
                    fontSize: 13,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCompleteActions() {
    return Column(
      children: [
        _primaryButton(
          label: 'Scan again',
          icon: Icons.refresh_rounded,
          onPressed: _restart,
        ),
        const SizedBox(height: 11),
        _secondaryButton(label: 'Done', onPressed: () => Navigator.pop(context)),
      ],
    );
  }

  Widget _buildComplete(bool wide, bool medium, double hPad) {
    if (wide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 400 + hPad,
            child: _scroll(
              padding: EdgeInsets.fromLTRB(hPad, 22, 22, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCompleteHero(wide: true),
                  const SizedBox(height: 28),
                  _buildCompleteActions(),
                ],
              ),
            ),
          ),
          Expanded(
            child: _scroll(
              padding: EdgeInsets.fromLTRB(6, 22, hPad, 40),
              child: Column(
                children: [
                  _buildComparisonCard(),
                  const SizedBox(height: 18),
                  _buildAreaSummary(),
                  const SizedBox(height: 18),
                  _buildReflection(),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return _narrowColumn(
      hPad: hPad,
      children: [
        Center(child: _buildCompleteHero(wide: false)),
        const SizedBox(height: 26),
        _buildComparisonCard(),
        const SizedBox(height: 18),
        _buildAreaSummary(),
        const SizedBox(height: 18),
        _buildReflection(),
        const SizedBox(height: 26),
        _buildCompleteActions(),
      ],
    );
  }

  // ==========================================================
  // HOW IT WORKS
  // ==========================================================

  void _showHowItWorks() {
    const items = <(IconData, String, String)>[
      (
      Icons.visibility_outlined,
      'Notice',
      'Observe sensations without judging them.'
      ),
      (
      Icons.air_rounded,
      'Breathe',
      'Use comfortable, natural breathing.'
      ),
      (
      Icons.flash_on_rounded,
      'Activate',
      'Gently create tension when instructed.'
      ),
      (
      Icons.spa_outlined,
      'Release',
      'Let the muscles soften and notice the difference.'
      ),
      (
      Icons.tune_rounded,
      'Reflect',
      'Rate the tension you notice before and after each area.'
      ),
    ];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 22),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'How your body scan works',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Each of the ${_regions.length} body areas has three short steps.',
                      style: TextStyle(
                        color: AppColors.navy.withValues(alpha: 0.6),
                        fontSize: 13.5,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 20),
                    for (final item in items)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _iconBadge(item.$1, size: 40),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.$2,
                                    style: const TextStyle(
                                      color: AppColors.navy,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.$3,
                                    style: const TextStyle(
                                      color: _kMuted,
                                      fontSize: 12.5,
                                      height: 1.45,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    const SizedBox(height: 6),
                    _primaryButton(
                      label: 'Got it',
                      height: 52,
                      onPressed: () => Navigator.of(dialogContext).pop(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// ==========================================================
// DATA MODELS
// ==========================================================

class _ScanActivity {
  final _ActivityType type;
  final String title;
  final String instruction;
  final int duration;

  const _ScanActivity({
    required this.type,
    required this.title,
    required this.instruction,
    required this.duration,
  });
}

class _ScanRegion {
  final String name;
  final IconData icon;
  final List<_ScanActivity> activities;

  const _ScanRegion({
    required this.name,
    required this.icon,
    required this.activities,
  });
}
