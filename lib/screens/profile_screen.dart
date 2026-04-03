import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/theme.dart';
import '../core/theme_ext.dart';
import '../providers/auth_provider.dart';
import '../providers/server_provider.dart';
import '../providers/theme_provider.dart';
import '../screens/server_setup_screen.dart';
import '../services/api_service.dart';
import '../widgets/app_button.dart';
import '../widgets/app_text_field.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController _displayName;
  late TextEditingController _bio;
  final _currentPwd = TextEditingController();
  final _newPwd = TextEditingController();
  bool _saving = false;
  bool _changingPwd = false;
  String? _message;
  bool _messageIsError = false;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    _displayName = TextEditingController(
        text: user?.displayName ?? user?.username ?? '');
    _bio = TextEditingController(text: user?.bio ?? '');
  }

  @override
  void dispose() {
    _displayName.dispose();
    _bio.dispose();
    _currentPwd.dispose();
    _newPwd.dispose();
    super.dispose();
  }

  void _showMsg(String msg, {bool error = false}) {
    setState(() { _message = msg; _messageIsError = error; });
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) setState(() => _message = null);
    });
  }

  Future<void> _saveProfile() async {
    setState(() => _saving = true);
    try {
      await ApiService().updateProfile(
          _displayName.text.trim(), _bio.text.trim());
      if (!mounted) return;
      await context.read<AuthProvider>().refreshProfile();
      _showMsg('Profile updated!');
    } catch (e) {
      _showMsg(e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _changePassword() async {
    if (_currentPwd.text.isEmpty || _newPwd.text.isEmpty) {
      _showMsg('Both fields are required', error: true);
      return;
    }
    setState(() => _changingPwd = true);
    try {
      await ApiService().changePassword(_currentPwd.text, _newPwd.text);
      _currentPwd.clear();
      _newPwd.clear();
      _showMsg('Password changed successfully!');
    } catch (e) {
      _showMsg(e.toString(), error: true);
    } finally {
      if (mounted) setState(() => _changingPwd = false);
    }
  }

  Future<void> _logout() async {
    final nav = Navigator.of(context);
    await context.read<AuthProvider>().logout();
    nav.pushReplacementNamed(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Profile'),
        backgroundColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Avatar
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF4a7c59), AppColors.primary],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  user.initials,
                  style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w700,
                      color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(user.username,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
            Text(user.email,
                style: const TextStyle(
                    fontSize: 13, color: AppColors.textMuted)),

            const SizedBox(height: 28),

            // Toast message
            if (_message != null)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: (_messageIsError ? AppColors.danger : AppColors.success)
                      .withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: (_messageIsError
                            ? AppColors.danger
                            : AppColors.success)
                        .withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _messageIsError
                          ? Icons.error_outline
                          : Icons.check_circle_outline,
                      size: 16,
                      color: _messageIsError
                          ? AppColors.danger
                          : AppColors.success,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(_message!,
                          style: TextStyle(
                              fontSize: 13,
                              color: _messageIsError
                                  ? AppColors.danger
                                  : AppColors.success)),
                    ),
                  ],
                ),
              ),

            // Edit profile card
            _Card(
              title: 'Edit Profile',
              child: Column(
                children: [
                  AppTextField(
                    label: 'Display Name',
                    controller: _displayName,
                    hint: 'Your display name',
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'Bio',
                    controller: _bio,
                    hint: 'A short bio…',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: 'Save Profile',
                    loading: _saving,
                    onPressed: _saveProfile,
                    width: double.infinity,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Change password card
            _Card(
              title: 'Change Password',
              child: Column(
                children: [
                  AppTextField(
                    label: 'Current Password',
                    controller: _currentPwd,
                    obscure: true,
                    hint: 'Enter current password',
                  ),
                  const SizedBox(height: 16),
                  AppTextField(
                    label: 'New Password',
                    controller: _newPwd,
                    obscure: true,
                    hint: 'Enter new password',
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    label: 'Change Password',
                    loading: _changingPwd,
                    onPressed: _changePassword,
                    width: double.infinity,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Backend Server card
            _Card(
              title: 'Backend Server',
              child: Consumer<ServerProvider>(
                builder: (context, server, child) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.dns_rounded, color: context.cPrimary),
                  title: Text(
                    'Server URL',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: context.cTextPrimary,
                    ),
                  ),
                  subtitle: Text(
                    server.baseUrl,
                    style: TextStyle(
                      fontSize: 12,
                      color: context.cTextMuted,
                      fontFamily: 'monospace',
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: Icon(Icons.chevron_right, color: context.cTextMuted),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ServerSetupScreen(isEditing: true),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Appearance card
            _Card(
              title: 'Appearance',
              child: Consumer<ThemeProvider>(
                builder: (context, tp, child) => Row(
                  children: [
                    Icon(
                      tp.isDark
                          ? Icons.dark_mode_rounded
                          : Icons.light_mode_rounded,
                      color: context.cAccent,
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            tp.isDark ? 'Dark Mode' : 'Light Mode',
                            style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: context.cTextPrimary),
                          ),
                          Text(
                            'Switch app theme',
                            style: TextStyle(
                                fontSize: 12,
                                color: context.cTextMuted),
                          ),
                        ],
                      ),
                    ),
                    Switch.adaptive(
                      value: tp.isDark,
                      activeThumbColor: Colors.white,
                      activeTrackColor: context.cAccent,
                      onChanged: (_) => tp.toggle(),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Sign out button
            AppButton(
              label: 'Sign Out',
              onPressed: _logout,
              color: AppColors.danger,
              outlined: true,
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final String title;
  final Widget child;
  const _Card({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}
