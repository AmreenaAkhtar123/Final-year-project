import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/config/api_config.dart';
import '../core/constants/app_colors.dart';
import 'emergency_contacts_screen.dart';

// Same breakpoints as the check-in, home and help screens.
const double _kTablet = 600;
const double _kDesktop = 900;

class SafetySupportScreen extends StatefulWidget {
  const SafetySupportScreen({super.key});

  @override
  State<SafetySupportScreen> createState() => _SafetySupportScreenState();
}

class _SafetySupportScreenState extends State<SafetySupportScreen> {
  // ---------------------------------------------------------------------------
  // THEME
  // ---------------------------------------------------------------------------

  static const Color _mutedText = Color(0xFF718078);
  static const Color _urgentColor = Color(0xFFD96B5F);
  static const Color _urgentBackground = Color(0xFFFFF5F2);
  static const Color _urgentTint = Color(0xFFFFE8E3);
  static const Color _urgentBorder = Color(0xFFF2D8D2);

  // ---------------------------------------------------------------------------
  // SOS STATE
  // ---------------------------------------------------------------------------

  bool _isLoadingSosContacts = false;

  // ===========================================================================
  // BUILD
  // ===========================================================================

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
                      child: wide
                          ? _buildWideBody(hPad)
                          : _buildNarrowBody(hPad, medium),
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

  /// Desktop: fixed left panel (intro + trusted person + SOS) and an
  /// independently scrolling right column with the other support options.
  Widget _buildWideBody(double hPad) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 430 + hPad,
          child: ScrollConfiguration(
            behavior:
            ScrollConfiguration.of(context).copyWith(scrollbars: false),
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(hPad, 6, 22, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildIntroSection(wide: true),
                  const SizedBox(height: 26),
                  _buildTrustedPersonCard(),
                ],
              ),
            ),
          ),
        ),
        Expanded(
          child: ScrollConfiguration(
            behavior:
            ScrollConfiguration.of(context).copyWith(scrollbars: false),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.fromLTRB(6, 6, hPad, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle(
                    'How can we support you?',
                    'Choose the kind of support you need right now.',
                  ),
                  const SizedBox(height: 16),
                  _buildSupportOptions(),
                  const SizedBox(height: 22),
                  _buildImmediateHelpCard(),
                  const SizedBox(height: 22),
                  _buildGentleReminder(),
                  const SizedBox(height: 18),
                  _buildDisclaimer(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  /// Mobile / tablet: single scrolling column.
  Widget _buildNarrowBody(double hPad, bool medium) {
    return ScrollConfiguration(
      behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(hPad, 4, hPad, 36),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 820),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildIntroSection(wide: false),
                const SizedBox(height: 22),
                _buildTrustedPersonCard(),
                const SizedBox(height: 28),
                _buildSectionTitle(
                  'How can we support you?',
                  'Choose the kind of support you need right now.',
                ),
                const SizedBox(height: 16),
                _buildSupportOptions(),
                const SizedBox(height: 22),
                _buildImmediateHelpCard(),
                const SizedBox(height: 22),
                _buildGentleReminder(),
                const SizedBox(height: 16),
                _buildDisclaimer(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // TOP BAR
  // ===========================================================================

  Widget _buildTopBar() {
    return Row(
      children: [
        MouseRegion(
          cursor: SystemMouseCursors.click,
          child: Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
              onTap: () => Navigator.of(context).maybePop(),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Safety Support',
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
              SizedBox(height: 3),
              Text(
                'Your wellbeing matters',
                style: TextStyle(
                  color: _mutedText,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // INTRO
  // ===========================================================================

  Widget _buildIntroSection({required bool wide}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'You don’t have to\nface it alone.',
          style: TextStyle(
            color: AppColors.navy,
            fontSize: wide ? 34 : 29,
            height: 1.15,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.8,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Support is available. Take a moment to find the help you need, '
              'one step at a time.',
          style: TextStyle(
            color: AppColors.navy.withValues(alpha: 0.62),
            fontSize: 14,
            height: 1.55,
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // SHARED BUILDING BLOCKS
  // ===========================================================================

  Widget _buildSectionTitle(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.navy,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          subtitle,
          style: const TextStyle(
            color: _mutedText,
            fontSize: 13,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  BoxDecoration _cardDecoration({
    Color color = Colors.white,
    Color border = AppColors.borderMint,
    double radius = 24,
  }) {
    return BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: border),
      boxShadow: [
        BoxShadow(
          color: AppColors.navy.withValues(alpha: 0.03),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  // ===========================================================================
  // TRUSTED PERSON / EMERGENCY CONTACTS / SOS
  // ===========================================================================

  Widget _buildTrustedPersonCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.navy, Color(0xFF29495A)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.16),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.favorite_outline_rounded,
                  color: AppColors.mint,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'REACH SOMEONE YOU TRUST',
                  style: TextStyle(
                    color: AppColors.mint,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
              const Icon(
                Icons.verified_user_outlined,
                color: Colors.white54,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            'Your trusted people,\none tap away.',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              height: 1.22,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Manage your emergency contacts and reach out '
                'when you need someone by your side.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.76),
              fontSize: 13.5,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton(
              onPressed: _openEmergencyContacts,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mint,
                foregroundColor: AppColors.navy,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.people_alt_outlined, size: 20),
                  SizedBox(width: 9),
                  Flexible(
                    child: Text(
                      'Manage Emergency Contacts',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  SizedBox(width: 7),
                  Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: OutlinedButton(
              onPressed: _isLoadingSosContacts ? null : _startSosFlow,
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                disabledForegroundColor: Colors.white70,
                backgroundColor: Colors.white.withValues(alpha: 0.06),
                side: const BorderSide(color: Colors.white54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (_isLoadingSosContacts)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  else
                    const Icon(Icons.sos_rounded, size: 22),
                  const SizedBox(width: 9),
                  Text(
                    _isLoadingSosContacts
                        ? 'Loading Contacts...'
                        : 'SOS — Get Help Now',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              'Your contacts are managed privately in your account.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.58),
                fontSize: 11.5,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openEmergencyContacts() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const EmergencyContactsScreen(),
      ),
    );
  }

  // ===========================================================================
  // SOS LOGIC (unchanged)
  // ===========================================================================

  Future<List<Map<String, dynamic>>?> _loadSosContacts() async {
    if (_isLoadingSosContacts) return null;

    setState(() {
      _isLoadingSosContacts = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token == null || token.isEmpty) {
        throw Exception(
            'Please log in again to access your emergency contacts.');
      }

      final response = await http.get(
        Uri.parse(ApiConfig.emergencyContactsUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Unable to retrieve emergency contacts. Please try again.',
        );
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic> || decoded['contacts'] is! List) {
        throw Exception('The server returned an unexpected response.');
      }

      final contacts = (decoded['contacts'] as List)
          .whereType<Map>()
          .map((contact) => Map<String, dynamic>.from(contact))
          .where((contact) => contact['consentGiven'] == true)
          .toList();

      return contacts;
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              e.toString().replaceFirst('Exception: ', ''),
            ),
            backgroundColor: _urgentColor,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }

      return null;
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingSosContacts = false;
        });
      }
    }
  }

  Future<void> _startSosFlow() async {
    final contacts = await _loadSosContacts();

    if (!mounted || contacts == null) return;

    if (contacts.isEmpty) {
      _showNoSosContactsDialog();
      return;
    }

    final selectedContact = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Choose someone to contact',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: SizedBox(
            width: 420,
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: contacts.length,
              separatorBuilder: (context, index) => const Divider(
                color: AppColors.borderMint,
              ),
              itemBuilder: (context, index) {
                final contact = contacts[index];

                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const CircleAvatar(
                    backgroundColor: AppColors.lightMint,
                    child: Icon(
                      Icons.person_outline_rounded,
                      color: AppColors.mint,
                    ),
                  ),
                  title: Text(
                    contact['name']?.toString() ?? 'Emergency contact',
                    style: const TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  subtitle: Text(
                    '${contact['relationship'] ?? 'Trusted person'}\n'
                        '${contact['phoneNumber'] ?? ''}',
                    style: const TextStyle(
                      color: _mutedText,
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                  isThreeLine: true,
                  trailing: const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: AppColors.mint,
                    size: 16,
                  ),
                  onTap: () {
                    Navigator.pop(dialogContext, contact);
                  },
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: AppColors.mint,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || selectedContact == null) return;

    await _showSosActionDialog(selectedContact);
  }

  void _showNoSosContactsDialog() {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Row(
            children: [
              Icon(Icons.person_off_outlined, color: _urgentColor, size: 26),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'No available contacts',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          content: const Text(
            'You do not currently have any emergency contacts with '
                'confirmed consent.\n\n'
                'You can add a trusted person in Emergency Contacts, '
                'or seek assistance from an appropriate emergency service '
                'if you are in immediate danger.',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 14,
              height: 1.6,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _openEmergencyContacts();
              },
              child: const Text(
                'Manage Contacts',
                style: TextStyle(
                  color: AppColors.mint,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _showImmediateHelpDialog();
              },
              child: const Text(
                'Safety Guidance',
                style: TextStyle(
                  color: _urgentColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _showSosActionDialog(Map<String, dynamic> contact) async {
    final name = contact['name']?.toString() ?? 'Emergency contact';
    final phone = contact['phoneNumber']?.toString() ?? '';

    if (phone.trim().isEmpty) {
      _showSosErrorDialog(
        'This contact does not have a valid phone number. '
            'Please update the contact details and try again.',
      );
      return;
    }

    final action = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Contact your trusted person',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.lightMint,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.borderMint),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      phone,
                      style: const TextStyle(
                        color: _mutedText,
                        fontSize: 13.5,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                'Choose how you would like to contact this person. '
                    'You can cancel without taking any action.',
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: 13.5,
                  height: 1.5,
                ),
              ),
            ],
          ),
          actionsOverflowButtonSpacing: 8,
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Cancel',
                style: TextStyle(
                  color: _mutedText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () => Navigator.pop(dialogContext, 'sms'),
              icon: const Icon(Icons.sms_outlined, size: 18),
              label: const Text('SMS'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.mint,
                side: const BorderSide(color: AppColors.borderMint),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () => Navigator.pop(dialogContext, 'call'),
              icon: const Icon(Icons.call_outlined, size: 18),
              label: const Text('Call'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mint,
                foregroundColor: AppColors.navy,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || action == null) return;

    await _launchSosAction(
      phone: phone,
      name: name,
      action: action,
    );
  }

  void _showSosErrorDialog(String message) {
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Row(
            children: [
              Icon(Icons.warning_amber_rounded, color: _urgentColor, size: 26),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Unable to open support',
                  style: TextStyle(
                    color: AppColors.navy,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            '$message\n\n'
                'You can try again, contact another trusted person, '
                'or seek help from an appropriate emergency service '
                'if you are in immediate danger.',
            style: const TextStyle(
              color: AppColors.navy,
              fontSize: 14,
              height: 1.6,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _showImmediateHelpDialog();
              },
              child: const Text(
                'Safety Guidance',
                style: TextStyle(
                  color: _urgentColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Close',
                style: TextStyle(
                  color: AppColors.mint,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _launchSosAction({
    required String phone,
    required String name,
    required String action,
  }) async {
    try {
      late final Uri uri;

      if (action == 'call') {
        uri = Uri(
          scheme: 'tel',
          path: phone.trim(),
        );
      } else {
        uri = Uri(
          scheme: 'smsto',
          path: phone.trim(),
          queryParameters: {
            'body': 'I need your support right now. Please contact me '
                'as soon as you can.',
          },
        );
      }

      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!mounted) return;

      if (launched) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              action == 'call'
                  ? 'Phone dialer opened for $name.'
                  : 'SMS app launch requested for $name.',
            ),
            backgroundColor: AppColors.navy,
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 3),
          ),
        );
      } else {
        _showSosErrorDialog(
          action == 'call'
              ? 'The phone dialer could not be opened.'
              : 'The messaging app could not be opened.',
        );
      }
    } catch (e) {
      if (!mounted) return;

      _showSosErrorDialog(
        'Something went wrong while opening the '
            '${action == 'call' ? 'phone dialer' : 'messaging app'}.',
      );
    }
  }

  // ===========================================================================
  // SUPPORT OPTIONS
  // ===========================================================================

  Widget _buildSupportOptions() {
    Widget row(Widget a, Widget b) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: a),
            const SizedBox(width: 14),
            Expanded(child: b),
          ],
        ),
      );
    }

    return Column(
      children: [
        row(
          _buildSupportOption(
            title: 'Talk to someone',
            description: 'Find emotional support.',
            icon: Icons.people_alt_outlined,
            onTap: () => _handleSupportOption('conversation'),
          ),
          _buildSupportOption(
            title: 'Safety guidance',
            description: 'Explore safety steps.',
            icon: Icons.shield_outlined,
            onTap: _showSafetyDialog,
          ),
        ),
        const SizedBox(height: 14),
        row(
          _buildSupportOption(
            title: 'Professional help',
            description: 'Explore support resources.',
            icon: Icons.medical_services_outlined,
            onTap: _showProfessionalSupportDialog,
          ),
          _buildSupportOption(
            title: 'Immediate help',
            description: 'Prioritize your safety.',
            icon: Icons.emergency_outlined,
            isUrgent: true,
            onTap: _showImmediateHelpDialog,
          ),
        ),
      ],
    );
  }

  Widget _buildSupportOption({
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
    bool isUrgent = false,
  }) {
    final Color iconColor = isUrgent ? _urgentColor : AppColors.mint;
    final Color iconBackground = isUrgent ? _urgentTint : AppColors.lightMint;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 150),
            padding: const EdgeInsets.all(18),
            decoration: _cardDecoration(
              border: isUrgent ? _urgentBorder : AppColors.borderMint,
              radius: 22,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: iconBackground,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: iconColor, size: 23),
                ),
                const SizedBox(height: 14),
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    color: _mutedText,
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
                const Spacer(),
                Align(
                  alignment: Alignment.centerRight,
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    color: iconColor,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // IMMEDIATE HELP CARD
  // ===========================================================================

  Widget _buildImmediateHelpCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: _cardDecoration(
        color: _urgentBackground,
        border: _urgentBorder,
        radius: 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: _urgentTint,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.health_and_safety_outlined,
                  color: _urgentColor,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Are you in immediate danger?',
                      style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.2,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Your immediate safety comes first.',
                      style: TextStyle(
                        color: _mutedText,
                        fontSize: 12.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Move to a safe place and seek help from an appropriate '
                'emergency service or a trusted person if you cannot '
                'keep yourself safe.',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 13.5,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: OutlinedButton.icon(
              onPressed: _showImmediateHelpDialog,
              style: OutlinedButton.styleFrom(
                foregroundColor: _urgentColor,
                backgroundColor: Colors.white,
                side: const BorderSide(color: Color(0xFFEBC9C2)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.shield_outlined, size: 19),
              label: const Text(
                'View Immediate Safety Guidance',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // GENTLE REMINDER
  // ===========================================================================

  Widget _buildGentleReminder() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.lightMint.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.borderMint),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.borderMint),
                ),
                child: const Icon(
                  Icons.spa_outlined,
                  color: AppColors.mint,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'A gentle reminder',
                style: TextStyle(
                  color: AppColors.navy,
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Taking the first step to ask for help is an important step.',
            style: TextStyle(
              color: AppColors.navy,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You do not need to figure everything out today. '
                'Give yourself time, stay connected, and take one '
                'manageable step at a time.',
            style: TextStyle(
              color: AppColors.navy.withValues(alpha: 0.65),
              fontSize: 13.5,
              height: 1.55,
            ),
          ),
          const SizedBox(height: 12),
          TextButton.icon(
            onPressed: _showRecommendationDialog,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.mint,
              padding: EdgeInsets.zero,
            ),
            icon: const Icon(Icons.lightbulb_outline_rounded, size: 18),
            label: const Text(
              'A helpful next step',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // DISCLAIMER
  // ===========================================================================

  Widget _buildDisclaimer() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.navy.withValues(alpha: 0.035),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: AppColors.navy.withValues(alpha: 0.48),
            size: 18,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'MindMate is a supportive tool, not a replacement for '
                  'professional mental-health care or emergency services. '
                  'If you are in immediate danger, seek urgent assistance.',
              style: TextStyle(
                color: AppColors.navy.withValues(alpha: 0.6),
                fontSize: 12,
                height: 1.55,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // SUPPORT ACTIONS + INFO DIALOGS
  // ===========================================================================

  void _handleSupportOption(String type) {
    switch (type) {
      case 'conversation':
        _showInfoDialog(
          title: 'Someone to talk to',
          icon: Icons.people_alt_outlined,
          message: 'Think about someone you trust enough to tell that you are '
              'having a difficult time. You do not need to explain '
              'everything at once. Simply saying, '
              '"I could really use someone to talk to," '
              'can be a good first step.',
          closeLabel: 'Got it',
        );
        break;

      case 'safety':
        _showSafetyDialog();
        break;

      case 'professional':
        _showProfessionalSupportDialog();
        break;
    }
  }

  /// Shared dialog used by all the simple information pop-ups.
  void _showInfoDialog({
    required String title,
    required IconData icon,
    required String message,
    Color iconColor = AppColors.mint,
    Color? iconBackground,
    String closeLabel = 'Close',
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: iconBackground ?? AppColors.lightMint,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(icon, color: iconColor, size: 23),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: SingleChildScrollView(
              child: Text(
                message,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                closeLabel,
                style: const TextStyle(
                  color: AppColors.mint,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showImmediateHelpDialog() {
    _showInfoDialog(
      title: 'Immediate safety',
      icon: Icons.emergency_outlined,
      iconColor: _urgentColor,
      iconBackground: _urgentTint,
      message: 'If you or someone else is in immediate danger, move to a '
          'safe location and seek immediate help from an appropriate '
          'emergency service or go to the nearest emergency department.\n\n'
          'If possible, ask a trusted person to stay with you while '
          'you get help.',
    );
  }

  void _showSafetyDialog() {
    _showInfoDialog(
      title: 'Prioritize your safety',
      icon: Icons.shield_outlined,
      iconColor: _urgentColor,
      iconBackground: _urgentTint,
      message: 'If you feel unsafe, try to move to a place where you feel '
          'protected and stay near someone you trust.\n\n'
          'If there is immediate danger, seek help from an appropriate '
          'emergency service or go to the nearest emergency department.',
    );
  }

  void _showProfessionalSupportDialog() {
    _showInfoDialog(
      title: 'Professional support',
      icon: Icons.medical_services_outlined,
      message: 'A qualified mental-health professional can provide '
          'personalized support and help you understand what you '
          'are experiencing.\n\n'
          'Consider contacting a psychologist, psychiatrist, '
          'counselor, or another appropriately qualified professional '
          'when difficulties are persistent, significantly affecting '
          'daily life, or difficult to manage on your own.',
    );
  }

  void _showRecommendationDialog() {
    _showInfoDialog(
      title: 'Your recommendation',
      icon: Icons.auto_awesome_rounded,
      message: 'Based on the current demo information, staying connected '
          'with a trusted person and continuing regular wellbeing '
          'check-ins may be helpful.\n\n'
          'In the future, this section will use MindMate\'s '
          'data-analysis and recommendation modules to provide '
          'personalized guidance based on the user\'s wellbeing patterns.',
    );
  }
}
