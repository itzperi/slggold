import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../data/services/auth_service.dart';
import '../../../providers/registration_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  bool _biometricsEnabled = false;
  bool _notificationsEnabled = true;
  bool _switchesInitialized = false;

  Future<void> _handleLogout() async {
    final authService = ref.read(authServiceProvider);
    await authService.signOut();
    ref.read(currentProfileProvider.notifier).setProfile(null);
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(currentProfileProvider);

    if (profile == null) {
      return const Scaffold(
        body: Center(
          child: Text(
            'Profile is not available.',
            style: TextStyle(fontFamily: 'DMSans'),
          ),
        ),
      );
    }

    if (!_switchesInitialized) {
      _biometricsEnabled = profile['biometric_enabled'] == true;
      _notificationsEnabled = profile['notification_enabled'] != false;
      _switchesInitialized = true;
    }

    final name = (profile['full_name'] ?? 'Guest').toString();
    final username = (profile['username'] ?? 'guest').toString();
    final memberSince = _formatMonthYear(profile['member_since']);
    final kycVerified = profile['kyc_verified'] == true;
    final firstLetter = name.isNotEmpty ? name[0].toUpperCase() : 'G';

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text(
          'Profile',
          style: TextStyle(
            fontFamily: 'CormorantGaramond',
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        centerTitle: false,
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: const Color(0xFFE8E8E8), height: 1),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          children: [
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF1E0A3C),
                          border: Border.all(color: const Color(0xFFC8860A), width: 2),
                        ),
                        child: Center(
                          child: Text(
                            firstLetter,
                            style: const TextStyle(
                              fontFamily: 'CormorantGaramond',
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFF5C842),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              style: const TextStyle(
                                fontFamily: 'CormorantGaramond',
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '@$username · Member since $memberSince',
                              style: const TextStyle(
                                fontFamily: 'DMSans',
                                fontSize: 13,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: kycVerified
                            ? Colors.green.withValues(alpha: 0.12)
                            : const Color(0xFFFFDFA0).withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: kycVerified
                              ? Colors.green.withValues(alpha: 0.3)
                              : const Color(0xFFC8860A).withValues(alpha: 0.5),
                        ),
                      ),
                      child: Text(
                        kycVerified ? 'KYC Verified' : 'KYC Pending',
                        style: TextStyle(
                          fontFamily: 'DMSans',
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: kycVerified ? Colors.green : const Color(0xFF795900),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            _buildSectionCard(
              title: 'PERSONAL INFO',
              rows: [
                _info('Full Name', name),
                _info('Date of Birth', _formatDob(profile['dob'])),
                _info('Age', '${profile['age'] ?? '--'} years'),
                _info('Gender', _capitalize(profile['gender']?.toString() ?? '')),
                _info('Place of Birth', profile['place_of_birth']?.toString() ?? '--'),
                _info('Father\'s Name', profile['father_name']?.toString() ?? '--'),
              ],
            ),
            const SizedBox(height: 12),
            _buildSectionCard(
              title: 'CONTACT & IDENTITY',
              rows: [
                _info('Phone', _maskMobile(profile['mobile_number']?.toString() ?? '')),
                _info('Address', profile['address']?.toString() ?? '--'),
                _info('Aadhaar', profile['aadhaar_masked']?.toString() ?? '--',
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.lock, size: 14, color: Colors.green),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'ENCRYPTED',
                            style: TextStyle(
                              fontFamily: 'DMSans',
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ),
                      ],
                    )),
              ],
            ),
            const SizedBox(height: 12),
            _buildSectionCard(
              title: 'NOMINEE',
              rows: [
                _info('Nominee Name', profile['nominee_name']?.toString() ?? '--'),
                _info(
                  'Relationship',
                  profile['nominee_relationship']?.toString().isNotEmpty == true
                      ? profile['nominee_relationship'].toString()
                      : '--',
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildSectionCard(
              title: 'ACCOUNT DETAILS',
              rows: [
                _info('Username', '@$username'),
                _info('PIN Type', profile['pin_type_label']?.toString() ?? '--'),
                _info('Member Since', memberSince),
              ],
            ),
            const SizedBox(height: 20),

            _buildSectionHeader('SETTINGS'),
            Container(
              color: Colors.white,
              child: Column(
                children: [
                  _buildActionTile(Icons.pin, 'Change PIN'),
                  const Divider(height: 1, color: Color(0xFFE8E8E8), indent: 56),
                  _buildActionTile(Icons.lock_outline, 'Change Password'),
                  const Divider(height: 1, color: Color(0xFFE8E8E8), indent: 56),
                  SwitchListTile(
                    value: _biometricsEnabled,
                    onChanged: (v) => setState(() => _biometricsEnabled = v),
                    activeColor: const Color(0xFFC8860A),
                    title: const Text(
                      'Biometric Login',
                      style: TextStyle(fontFamily: 'DMSans', fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    secondary: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: const Color(0xFFFAFAFA), borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.fingerprint, color: Colors.grey),
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFE8E8E8), indent: 56),
                  SwitchListTile(
                    value: _notificationsEnabled,
                    onChanged: (v) => setState(() => _notificationsEnabled = v),
                    activeColor: const Color(0xFFC8860A),
                    title: const Text(
                      'Notifications',
                      style: TextStyle(fontFamily: 'DMSans', fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    secondary: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(color: const Color(0xFFFAFAFA), borderRadius: BorderRadius.circular(10)),
                      child: const Icon(Icons.notifications_active_outlined, color: Colors.grey),
                    ),
                  ),
                  const Divider(height: 1, color: Color(0xFFE8E8E8), indent: 56),
                  _buildActionTile(Icons.help_outline, 'Support and FAQ'),
                ],
              ),
            ),
            const SizedBox(height: 24),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: OutlinedButton.icon(
                  onPressed: _handleLogout,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  icon: const Icon(Icons.logout, color: Colors.red),
                  label: const Text('Sign Out', style: TextStyle(fontFamily: 'DMSans', fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red)),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('SLG Golds v1.0.0', style: TextStyle(fontFamily: 'DMSans', fontSize: 12, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(title, style: const TextStyle(fontFamily: 'DMSans', fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Colors.grey)),
      ),
    );
  }

  Widget _buildActionTile(IconData icon, String title) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(color: const Color(0xFFFAFAFA), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: Colors.grey),
      ),
      title: Text(title, style: const TextStyle(fontFamily: 'DMSans', fontSize: 14, fontWeight: FontWeight.bold)),
      trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
      onTap: () {},
    );
  }

  Widget _buildSectionCard({required String title, required List<Widget> rows}) {
    return Column(
      children: [
        _buildSectionHeader(title),
        Container(
          color: Colors.white,
          child: Column(
            children: rows
                .asMap()
                .entries
                .expand((entry) => [
                      entry.value,
                      if (entry.key != rows.length - 1)
                        const Divider(height: 1, color: Color(0xFFE8E8E8), indent: 16, endIndent: 16),
                    ])
                .toList(),
          ),
        ),
      ],
    );
  }

  Widget _info(String label, String value, {Widget? trailing}) {
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      title: Text(
        label,
        style: const TextStyle(
          fontFamily: 'DMSans',
          fontSize: 12,
          color: Colors.grey,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          value,
          style: const TextStyle(
            fontFamily: 'DMSans',
            fontSize: 14,
            color: Colors.black87,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      trailing: trailing,
    );
  }

  String _capitalize(String value) {
    if (value.isEmpty) return '--';
    return '${value[0].toUpperCase()}${value.substring(1).toLowerCase()}';
  }

  String _formatDob(dynamic dob) {
    if (dob == null) return '--';
    try {
      final parsed = DateTime.parse(dob.toString());
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${parsed.day.toString().padLeft(2, '0')} ${months[parsed.month - 1]} ${parsed.year}';
    } catch (_) {
      return dob.toString();
    }
  }

  String _formatMonthYear(dynamic date) {
    if (date == null) return '--';
    try {
      final parsed = DateTime.parse(date.toString());
      const months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];
      return '${months[parsed.month - 1]} ${parsed.year}';
    } catch (_) {
      return '--';
    }
  }

  String _maskMobile(String mobile) {
    var digits = mobile.replaceAll(RegExp(r'\D'), '');
    if (digits.startsWith('91') && digits.length > 10) {
      digits = digits.substring(digits.length - 10);
    }
    if (digits.length != 10) return mobile;
    final first2 = digits.substring(0, 2);
    final last4 = digits.substring(6);
    return '+91 $first2XXX X$last4';
  }
}
