
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_colors.dart';

class _EmailAddressBp {
  static const double tablet = 720;
  static const double desktop = 1080;
  static const double maxWidth = 1120;
  static const double narrowMaxWidth = 820;
}

class EmailAddressScreen extends StatefulWidget {
  const EmailAddressScreen({super.key});

  @override
  State<EmailAddressScreen> createState() => _EmailAddressScreenState();
}

class _EmailAddressScreenState extends State<EmailAddressScreen> {
  String _email = '';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEmail();
  }

  // ===========================================================================
  // LOAD EMAIL
  // ===========================================================================

  Future<void> _loadEmail() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedEmail = prefs.getString('logged_in_email') ?? '';

      final baseUrl = dotenv.env['API_BASE_URL'];

      if (baseUrl == null || baseUrl.isEmpty || savedEmail.isEmpty) {
        if (mounted) {
          setState(() {
            _email = savedEmail;
            _isLoading = false;
          });
        }
        return;
      }

      final response = await http.get(
        Uri.parse(
          '$baseUrl/api/auth/profile?email=${Uri.encodeComponent(savedEmail)}',
        ),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (mounted) {
          setState(() {
            _email = data['user']?['email'] ?? savedEmail;
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _email = savedEmail;
            _isLoading = false;
          });
        }
      }
    } catch (_) {
      final prefs = await SharedPreferences.getInstance();
      final savedEmail = prefs.getString('logged_in_email') ?? '';

      if (mounted) {
        setState(() {
          _email = savedEmail;
          _isLoading = false;
        });
      }
    }
  }

  // ===========================================================================
  // COPY EMAIL
  // ===========================================================================

  Future<void> _copyEmail() async {
    if (_email.isEmpty) return;

    await Clipboard.setData(
      ClipboardData(text: _email),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: 20,
            ),
            SizedBox(width: 10),
            Expanded(
              child: Text(
                'Email address copied',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.mint,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 18),
        elevation: 4,
      ),
    );
  }

  // ===========================================================================
  // MAIN BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final double width = constraints.maxWidth;
            final bool isDesktop = width >= _EmailAddressBp.desktop;

            final double maxWidth = isDesktop
                ? _EmailAddressBp.maxWidth
                : _EmailAddressBp.narrowMaxWidth;

            final double horizontalPadding =
            width >= _EmailAddressBp.tablet ? 32 : 20;

            return Column(
              children: [
                _buildHeader(
                  maxWidth: maxWidth,
                  horizontalPadding: horizontalPadding,
                ),
                Expanded(
                  child: _isLoading
                      ? const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.mint,
                      strokeWidth: 2.5,
                    ),
                  )
                      : ScrollConfiguration(
                    behavior: const ScrollBehavior()
                        .copyWith(scrollbars: false),
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Center(
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: maxWidth,
                          ),
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(
                              horizontalPadding,
                              28,
                              horizontalPadding,
                              40,
                            ),
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                _buildIntro(),
                                const SizedBox(height: 26),
                                _buildEmailCard(),
                                const SizedBox(height: 26),
                                _buildSecurityCard(),
                              ],
                            ),
                          ),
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
    );
  }

  // ===========================================================================
  // RESPONSIVE HEADER
  // ===========================================================================

  Widget _buildHeader({
    required double maxWidth,
    required double horizontalPadding,
  }) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Column(
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                horizontalPadding,
                14,
                horizontalPadding,
                14,
              ),
              child: Row(
                children: [
                  _buildBackButton(),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Email Address',
                          style: TextStyle(
                            color: AppColors.navy,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.4,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Manage your account email',
                          style: TextStyle(
                            color: Colors.black54,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 1.5,
              margin: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
              ),
              decoration: BoxDecoration(
                color: AppColors.mint.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }


  // ===========================================================================
  // BACK BUTTON
  // ===========================================================================

  Widget _buildBackButton() {
    return Tooltip(
      message: 'Go back',
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Material(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => Navigator.pop(context),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.borderMint,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.navy.withValues(alpha: 0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: const Icon(
                Icons.arrow_back_ios_new_rounded,
                size: 18,
                color: AppColors.navy,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // INTRO
  // ===========================================================================

  Widget _buildIntro() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Your account email',
          style: TextStyle(
            color: AppColors.navy,
            fontSize: 27,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.7,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'This email is connected to your MindMate account and helps keep your account secure.',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.62),
            fontSize: 14.5,
            height: 1.55,
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // EMAIL CARD
  // ===========================================================================

  Widget _buildEmailCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.navy,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppColors.mint.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: AppColors.mint.withValues(alpha: 0.28),
                  ),
                ),
                child: const Icon(
                  Icons.alternate_email_rounded,
                  color: AppColors.mint,
                  size: 27,
                ),
              ),
              const Spacer(),
            ],
          ),
          const SizedBox(height: 25),
          const Text(
            'PRIMARY ACCOUNT EMAIL',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _email.isEmpty ? 'No email available' : _email,
            softWrap: true,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.2,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.10),
          ),
          const SizedBox(height: 15),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 12,
            children: [
              const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.shield_outlined,
                    color: AppColors.mint,
                    size: 18,
                  ),
                  SizedBox(width: 9),
                  Text(
                    'Used for account login and security',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12.5,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
              _buildCopyButton(),
            ],
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // COPY BUTTON
  // ===========================================================================

  Widget _buildCopyButton() {
    return Material(
      color: Colors.white.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: _email.isEmpty ? null : _copyEmail,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.12),
            ),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.copy_rounded,
                color: Colors.white,
                size: 15,
              ),
              SizedBox(width: 6),
              Text(
                'Copy',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // ACCOUNT SECURITY
  // ===========================================================================

  Widget _buildSecurityCard() {
    return _buildSectionCard(
      title: 'Account Security',
      icon: Icons.security_rounded,
      child: Column(
        children: [
          _buildSecurityRow(
            icon: Icons.alternate_email_rounded,
            title: 'Account email',
            subtitle: 'Used to identify your MindMate account',
            trailing: const Icon(
              Icons.person_outline_rounded,
              color: AppColors.mint,
              size: 22,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            height: 1,
            color: AppColors.borderMint,
          ),
          const SizedBox(height: 16),
          _buildSecurityRow(
            icon: Icons.lock_outline_rounded,
            title: 'Login & security',
            subtitle: 'Your email helps protect your account',
            trailing: const Icon(
              Icons.shield_outlined,
              color: AppColors.mint,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // SECURITY ROW
  // ===========================================================================

  Widget _buildSecurityRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget trailing,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: AppColors.lightMint,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            color: AppColors.navy,
            size: 21,
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: TextStyle(
                  color: AppColors.navy.withValues(alpha: 0.55),
                  fontSize: 12,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        trailing,
      ],
    );
  }

  // ===========================================================================
  // REUSABLE SECTION CARD
  // ===========================================================================

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppColors.borderMint,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.035),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppColors.lightMint,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  icon,
                  color: AppColors.mint,
                  size: 20,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 19),
          child,
        ],
      ),
    );
  }
}
