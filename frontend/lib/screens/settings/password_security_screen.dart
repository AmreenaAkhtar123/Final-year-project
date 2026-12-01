import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_colors.dart';

// Same breakpoints as the home and check-in screens.
const double _kTablet = 600;
const double _kDesktop = 900;

class PasswordSecurityScreen extends StatefulWidget {
  const PasswordSecurityScreen({super.key});

  @override
  State<PasswordSecurityScreen> createState() => _PasswordSecurityScreenState();
}

class _PasswordSecurityScreenState extends State<PasswordSecurityScreen> {
  static const Color _warn = Color(0xFFD98B72);
  static const Color _caution = Color(0xFFD2A94A);
  static final RegExp _specialChars = RegExp(r'[!@#$%^&*(),.?":{}|<>_\-]');

  final _formKey = GlobalKey<FormState>();

  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _hideCurrent = true;
  bool _hideNew = true;
  bool _hideConfirm = true;

  bool _isSaving = false;

  // Becomes true after the first submit attempt so errors clear as the user fixes them.
  bool _autoValidate = false;

  @override
  void initState() {
    super.initState();
    // Rebuild live so strength, checklist and match indicator stay in sync.
    _newController.addListener(_refresh);
    _confirmController.addListener(_refresh);
  }

  void _refresh() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  // ==========================================================
  // PASSWORD RULES
  // ==========================================================

  String get _pw => _newController.text;

  bool get _hasMinLength => _pw.length >= 8;
  bool get _hasUppercase => RegExp(r'[A-Z]').hasMatch(_pw);
  bool get _hasLowercase => RegExp(r'[a-z]').hasMatch(_pw);
  bool get _hasNumber => RegExp(r'\d').hasMatch(_pw);
  bool get _hasSpecial => _specialChars.hasMatch(_pw);
  bool get _hasNoSpaces => _pw.isNotEmpty && !_pw.contains(' ');

  List<MapEntry<String, bool>> get _rules => [
    MapEntry('At least 8 characters', _hasMinLength),
    MapEntry('One uppercase letter', _hasUppercase),
    MapEntry('One lowercase letter', _hasLowercase),
    MapEntry('One number', _hasNumber),
    MapEntry('One special character', _hasSpecial),
    MapEntry('No spaces', _hasNoSpaces),
  ];

  int get _score => _rules.where((r) => r.value).length;

  double get _strengthProgress => _score / _rules.length;

  String get _strengthText {
    if (_pw.isEmpty) return 'Not started';
    if (_score <= 2) return 'Weak';
    if (_score <= 4) return 'Good';
    return 'Strong';
  }

  Color get _strengthColor {
    if (_pw.isEmpty) return AppColors.navy.withValues(alpha: 0.22);
    if (_score <= 2) return _warn;
    if (_score <= 4) return _caution;
    return AppColors.mint;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return 'Password is required.';
    if (value.length < 8) return 'Use at least 8 characters.';
    if (value.contains(' ')) return 'Password cannot contain spaces.';
    if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'Include at least one uppercase letter.';
    }
    if (!RegExp(r'[a-z]').hasMatch(value)) {
      return 'Include at least one lowercase letter.';
    }
    if (!RegExp(r'\d').hasMatch(value)) return 'Include at least one number.';
    if (!_specialChars.hasMatch(value)) {
      return 'Include at least one special character.';
    }
    if (value == _currentController.text) {
      return 'New password must be different from your current one.';
    }
    return null;
  }

  // ==========================================================
  // SUBMIT
  // ==========================================================

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.navy,
        duration: const Duration(seconds: 5),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 18),
      ),
    );
  }

  Future<void> _changePassword() async {
    if (_isSaving) return;

    if (!_autoValidate) setState(() => _autoValidate = true);
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _isSaving = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final email = prefs.getString('logged_in_email');

      if (email == null || email.isEmpty) {
        throw Exception('No logged-in account found.');
      }

      final baseUrl = dotenv.env['API_BASE_URL'];

      if (baseUrl == null || baseUrl.isEmpty) {
        throw Exception('API base URL is not configured.');
      }

      final response = await http.put(
        Uri.parse('$baseUrl/api/auth/change-password'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'email': email,
          'currentPassword': _currentController.text,
          'newPassword': _newController.text,
        }),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        setState(() => _isSaving = false);

        _currentController.clear();
        _newController.clear();
        _confirmController.clear();
        setState(() => _autoValidate = false);
        _formKey.currentState?.reset();

        _showSaveSuccess();
        return;
      }

      // Server rejected the request; show its message when available.
      String message = 'Failed to update password.';
      try {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        message = (data['message'] as String?) ?? message;
      } catch (_) {}

      setState(() => _isSaving = false);
      _showSnack(message);
    } catch (error) {
      if (!mounted) return;

      debugPrint('CHANGE PASSWORD ERROR: $error');

      final text = error.toString();
      setState(() => _isSaving = false);
      _showSnack(
        text.startsWith('Exception: ')
            ? text.replaceFirst('Exception: ', '')
            : 'Unable to update your password. Please try again.',
      );
    }
  }

  void _showSaveSuccess() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          insetPadding: const EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: AppColors.lightMint,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.borderMint),
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: AppColors.mint,
                      size: 32,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Password updated',
                    style: TextStyle(
                      color: AppColors.navy,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Use your new password the next time you sign in.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: AppColors.navy.withValues(alpha: 0.6),
                      fontSize: 13.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.mint,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: const Text(
                        'Done',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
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
  }

  // ==========================================================
  // SHARED BUILDING BLOCKS
  // ==========================================================

  Widget _card({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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

  Widget _cardHeader(IconData icon, String title, String subtitle) {
    return Row(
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
    );
  }

  OutlineInputBorder _border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(15),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  Widget _passwordField({
    required String label,
    required String hint,
    required TextEditingController controller,
    required bool hidden,
    required VoidCallback onToggle,
    required String? Function(String?) validator,
    required Iterable<String> autofill,
    required Key fieldKey,
    TextInputAction action = TextInputAction.next,
    VoidCallback? onSubmitted,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: AppColors.navy,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          key: fieldKey,
          controller: controller,
          onChanged: onChanged,
          obscureText: hidden,
          validator: validator,
          autofillHints: autofill,
          textInputAction: action,
          onFieldSubmitted: (_) => onSubmitted?.call(),
          enableSuggestions: false,
          autocorrect: false,
          cursorColor: AppColors.mint,
          style: const TextStyle(
            color: AppColors.navy,
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
          ),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.35),
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
            ),
            prefixIcon: const Icon(
              Icons.lock_outline_rounded,
              color: AppColors.mint,
              size: 20,
            ),
            suffixIcon: IconButton(
              onPressed: onToggle,
              tooltip: hidden ? 'Show password' : 'Hide password',
              icon: Icon(
                hidden
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.navy.withValues(alpha: 0.45),
                size: 20,
              ),
            ),
            filled: true,
            fillColor: AppColors.background,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 16,
            ),
            border: _border(AppColors.borderMint),
            enabledBorder: _border(AppColors.borderMint),
            focusedBorder: _border(AppColors.mint, 1.5),
            errorBorder: _border(_warn),
            focusedErrorBorder: _border(_warn, 1.5),
            errorMaxLines: 2,
            errorStyle: const TextStyle(
              color: Color(0xFFC0583C),
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // ==========================================================
  // FORM CARDS
  // ==========================================================

  Widget _buildCurrentCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.verified_user_outlined,
            'Confirm it is you',
            'Enter the password you use to sign in today.',
          ),
          const SizedBox(height: 18),
          _passwordField(
            label: 'Current password',
            hint: 'Enter current password',
            controller: _currentController,
            hidden: _hideCurrent,
            onToggle: () => setState(() => _hideCurrent = !_hideCurrent),
            autofill: const [AutofillHints.password],
            fieldKey: const ValueKey('current_password_field'),
            onChanged: (_) {
              // Re-check "must differ from current" once the user has tried to submit.
              if (_autoValidate) _formKey.currentState?.validate();
            },
            validator: (v) => (v == null || v.isEmpty)
                ? 'Enter your current password.'
                : null,
          ),
        ],
      ),
    );
  }

  Widget _buildNewCard({required bool showChecklist}) {
    final confirm = _confirmController.text;
    final matches = confirm.isNotEmpty && confirm == _pw;

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardHeader(
            Icons.lock_reset_rounded,
            'Choose a new password',
            'Pick something you do not use on any other service.',
          ),
          const SizedBox(height: 18),
          _passwordField(
            label: 'New password',
            hint: 'Create a new password',
            controller: _newController,
            hidden: _hideNew,
            onToggle: () => setState(() => _hideNew = !_hideNew),
            autofill: const [AutofillHints.newPassword],
            fieldKey: const ValueKey('new_password_field'),
            validator: _validatePassword,
          ),
          if (_pw.isNotEmpty) ...[
            const SizedBox(height: 14),
            _buildStrengthMeter(),
          ],
          if (showChecklist) ...[
            const SizedBox(height: 16),
            _buildRequirementChips(),
          ],
          const SizedBox(height: 20),
          _passwordField(
            label: 'Confirm new password',
            hint: 'Re-enter new password',
            controller: _confirmController,
            hidden: _hideConfirm,
            onToggle: () => setState(() => _hideConfirm = !_hideConfirm),
            autofill: const [AutofillHints.newPassword],
            fieldKey: const ValueKey('confirm_password_field'),
            action: TextInputAction.done,
            onSubmitted: _changePassword,
            validator: (v) {
              if (v == null || v.isEmpty) return 'Confirm your new password.';
              if (v != _newController.text) return 'Passwords do not match.';
              return null;
            },
          ),
          if (confirm.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  matches
                      ? Icons.check_circle_rounded
                      : Icons.error_outline_rounded,
                  size: 16,
                  color: matches ? AppColors.mint : _warn,
                ),
                const SizedBox(width: 6),
                Text(
                  matches ? 'Passwords match' : 'Passwords do not match yet',
                  style: TextStyle(
                    color: matches ? AppColors.navy : const Color(0xFFC0583C),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStrengthMeter() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: AppColors.lightMint.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Text(
                'Password strength',
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Text(
                _strengthText,
                style: TextStyle(
                  color: _score > 4 ? AppColors.navy : _strengthColor,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: List.generate(_rules.length, (i) {
              return Expanded(
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  height: 6,
                  margin: EdgeInsets.only(right: i == _rules.length - 1 ? 0 : 4),
                  decoration: BoxDecoration(
                    color: i < _score ? _strengthColor : AppColors.borderMint,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildRequirementChips() {
    return Wrap(
      spacing: 9,
      runSpacing: 9,
      children: _rules.map((rule) {
        final done = rule.value;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
          decoration: BoxDecoration(
            color: done ? AppColors.lightMint : Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: done ? AppColors.mint : AppColors.borderMint,
              width: done ? 1.4 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                done
                    ? Icons.check_rounded
                    : Icons.radio_button_unchecked_rounded,
                color: done
                    ? AppColors.mint
                    : AppColors.navy.withValues(alpha: 0.28),
                size: 15,
              ),
              const SizedBox(width: 6),
              Text(
                rule.key,
                style: TextStyle(
                  color: done
                      ? AppColors.navy
                      : AppColors.navy.withValues(alpha: 0.6),
                  fontSize: 12.5,
                  fontWeight: done ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  // ==========================================================
  // HEADER / INTRO / PANELS
  // ==========================================================

  Widget _buildTopBar({required bool wide}) {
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
            'Password & Security',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 18,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.2,
            ),
          ),
        ),
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.lightMint,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.borderMint),
          ),
          child: const Icon(
            Icons.shield_outlined,
            color: AppColors.mint,
            size: 20,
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
          wide ? 'Keep your account\nprotected.' : 'Keep your account protected.',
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
          'Your check-ins and reflections are personal. A strong, unique '
              'password keeps them that way.',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.6),
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _strengthRing(double size, double stroke, double fontSize) {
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
              value: _strengthProgress,
              strokeWidth: stroke,
              strokeCap: StrokeCap.round,
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              valueColor: AlwaysStoppedAnimation<Color>(
                _pw.isEmpty ? AppColors.mint : _strengthColor == AppColors.mint
                    ? AppColors.mint
                    : _strengthColor,
              ),
            ),
          ),
          Text(
            '${(_strengthProgress * 100).round()}%',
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

  /// Compact strength card for mobile / tablet.
  Widget _buildStrengthCompact() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _navyDecoration,
      child: Row(
        children: [
          _strengthRing(54, 5, 12),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _pw.isEmpty
                      ? 'Create a strong password'
                      : 'Strength: $_strengthText',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _pw.isEmpty
                      ? 'Meet all six requirements for a strong password.'
                      : '$_score of ${_rules.length} requirements met.',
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

  /// Strength card with live checklist for the desktop side panel.
  Widget _buildStrengthPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: _navyDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _strengthRing(64, 6, 14),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Password strength',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _strengthText,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.68),
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(height: 1, color: Colors.white.withValues(alpha: 0.1)),
          const SizedBox(height: 14),
          for (final rule in _rules)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: rule.value
                          ? AppColors.mint
                          : Colors.white.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: rule.value
                            ? AppColors.mint
                            : Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: rule.value
                        ? const Icon(
                      Icons.check_rounded,
                      color: Colors.white,
                      size: 14,
                    )
                        : null,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    rule.key,
                    style: TextStyle(
                      color: Colors.white
                          .withValues(alpha: rule.value ? 1 : 0.6),
                      fontSize: 13.5,
                      fontWeight:
                      rule.value ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTipCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.lightMint,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.privacy_tip_outlined,
              color: AppColors.mint,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Do not reuse passwords',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'If another service is breached, a reused password puts '
                      'your MindMate account at risk too.',
                  style: TextStyle(
                    color: AppColors.navy.withValues(alpha: 0.62),
                    fontSize: 12.5,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpdateButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: _isSaving ? null : _changePassword,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.mint,
          disabledBackgroundColor: AppColors.mint.withValues(alpha: 0.6),
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(17),
          ),
        ),
        child: _isSaving
            ? const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        )
            : const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lock_reset_rounded, size: 20),
            SizedBox(width: 9),
            Text(
              'Update password',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPrivacyNote() {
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
          'Your password is never shown or shared.',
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
        child: Form(
          key: _formKey,
          autovalidateMode: _autoValidate
              ? AutovalidateMode.onUserInteraction
              : AutovalidateMode.disabled,
          child: AutofillGroup(
            onDisposeAction: AutofillContextAction.cancel,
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
                          child: _buildTopBar(wide: wide),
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
                          child: wide
                              ? _buildWideBody(hPad)
                              : _buildNarrowBody(hPad),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Desktop: fixed left panel (intro, live checklist, action) + form.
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
                  _buildStrengthPanel(),
                  const SizedBox(height: 18),
                  _buildUpdateButton(),
                  const SizedBox(height: 14),
                  _buildPrivacyNote(),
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
                  _buildCurrentCard(),
                  const SizedBox(height: 18),
                  _buildNewCard(showChecklist: false),
                  const SizedBox(height: 18),
                  _buildTipCard(),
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
                _buildStrengthCompact(),
                const SizedBox(height: 22),
                _buildCurrentCard(),
                const SizedBox(height: 18),
                _buildNewCard(showChecklist: true),
                const SizedBox(height: 18),
                _buildTipCard(),
                const SizedBox(height: 24),
                _buildUpdateButton(),
                const SizedBox(height: 16),
                _buildPrivacyNote(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
