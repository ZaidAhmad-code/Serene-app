import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/theme_ext.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _username = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;
  bool _obscure = true;
  String? _error;

  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _fadeAnim = CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
            begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() { _loading = true; _error = null; });
    final err = await context
        .read<AuthProvider>()
        .login(_username.text.trim(), _password.text);
    if (!mounted) return;
    setState(() => _loading = false);
    if (err == null) {
      Navigator.pushReplacementNamed(context, AppRoutes.chat);
    } else {
      setState(() => _error = err);
    }
  }

  InputDecoration _inputDeco({
    required String hint,
    required IconData prefix,
    Widget? suffix,
  }) {
    final cs = context;
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(prefix, size: 18, color: cs.cTextMuted),
      suffixIcon: suffix,
      filled: true,
      fillColor: cs.cBg,
      hintStyle: TextStyle(color: cs.cTextMuted, fontSize: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: cs.cBorder),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: cs.cBorder),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: cs.cAccent, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: cs.cDanger),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: cs.cDanger, width: 2),
      ),
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = context;
    return Scaffold(
      backgroundColor: cs.cBg,
      body: Stack(
        children: [
          // Decorative blobs
          Positioned(
            top: -70,
            left: -70,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cs.cPrimary.withValues(alpha: 0.10),
              ),
            ),
          ),
          Positioned(
            top: 60,
            right: -90,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cs.cAccent.withValues(alpha: 0.06),
              ),
            ),
          ),
          Positioned(
            bottom: -40,
            right: -40,
            child: Container(
              width: 180,
              height: 180,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cs.cPrimary.withValues(alpha: 0.07),
              ),
            ),
          ),

          // Theme toggle
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(right: 8, top: 4),
                child: Consumer<ThemeProvider>(
                  builder: (context, tp, child) => IconButton(
                    icon: Icon(
                      tp.isDark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      color: cs.cTextMuted,
                    ),
                    onPressed: tp.toggle,
                  ),
                ),
              ),
            ),
          ),

          // Main
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 24),
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Logo + brand
                        Center(
                          child: Column(
                            children: [
                              Container(
                                width: 76,
                                height: 76,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(22),
                                  boxShadow: [
                                    BoxShadow(
                                      color: cs.cPrimary
                                          .withValues(alpha: 0.3),
                                      blurRadius: 24,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(22),
                                  child: Image.asset(
                                    'assets/images/serene.png',
                                    fit: BoxFit.cover,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              Text(
                                'Serene',
                                style: TextStyle(
                                  fontFamily: 'Georgia',
                                  fontSize: 28,
                                  fontWeight: FontWeight.w400,
                                  color: cs.cTextPrimary,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'THE LIVING SANCTUARY',
                                style: TextStyle(
                                  fontSize: 9,
                                  letterSpacing: 2.8,
                                  color: cs.cTextMuted,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 36),

                        // Card
                        Container(
                          decoration: BoxDecoration(
                            color: cs.cSurface,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: cs.cBorder),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(
                                    alpha: cs.isDark ? 0.35 : 0.06),
                                blurRadius: 28,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(28),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Welcome back',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: cs.cTextPrimary,
                                    letterSpacing: -0.4,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Sign in to continue your journey',
                                  style: TextStyle(
                                      fontSize: 13,
                                      color: cs.cTextSecondary),
                                ),
                                const SizedBox(height: 28),

                                // Username field
                                _Label('USERNAME', cs.cAccent),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _username,
                                  style: TextStyle(
                                      color: cs.cTextPrimary,
                                      fontSize: 14),
                                  textInputAction: TextInputAction.next,
                                  decoration: _inputDeco(
                                    hint: 'Enter your username',
                                    prefix:
                                        Icons.person_outline_rounded,
                                  ),
                                  validator: (v) => v == null || v.isEmpty
                                      ? 'Username is required'
                                      : null,
                                ),
                                const SizedBox(height: 20),

                                // Password field
                                _Label('PASSWORD', cs.cAccent),
                                const SizedBox(height: 6),
                                TextFormField(
                                  controller: _password,
                                  obscureText: _obscure,
                                  style: TextStyle(
                                      color: cs.cTextPrimary,
                                      fontSize: 14),
                                  textInputAction: TextInputAction.done,
                                  onFieldSubmitted: (_) => _submit(),
                                  decoration: _inputDeco(
                                    hint: 'Enter your password',
                                    prefix: Icons.lock_outline_rounded,
                                    suffix: IconButton(
                                      icon: Icon(
                                        _obscure
                                            ? Icons
                                                .visibility_off_rounded
                                            : Icons.visibility_rounded,
                                        size: 18,
                                        color: cs.cTextMuted,
                                      ),
                                      onPressed: () => setState(
                                          () => _obscure = !_obscure),
                                    ),
                                  ),
                                  validator: (v) => v == null || v.isEmpty
                                      ? 'Password is required'
                                      : null,
                                ),

                                // Error banner
                                if (_error != null) ...[
                                  const SizedBox(height: 16),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 14, vertical: 10),
                                    decoration: BoxDecoration(
                                      color: cs.cDanger
                                          .withValues(alpha: 0.08),
                                      borderRadius:
                                          BorderRadius.circular(10),
                                      border: Border.all(
                                          color: cs.cDanger
                                              .withValues(alpha: 0.3)),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(Icons.error_outline,
                                            size: 15, color: cs.cDanger),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            _error!,
                                            style: TextStyle(
                                                fontSize: 13,
                                                color: cs.cDanger),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],

                                const SizedBox(height: 28),

                                // Sign In button
                                SizedBox(
                                  height: 50,
                                  child: ElevatedButton(
                                    onPressed: _loading ? null : _submit,
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: cs.cPrimary,
                                      foregroundColor: Colors.white,
                                      elevation: 0,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(14)),
                                    ),
                                    child: _loading
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child:
                                                CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    color: Colors.white),
                                          )
                                        : const Text(
                                            'Sign In',
                                            style: TextStyle(
                                                fontSize: 15,
                                                fontWeight:
                                                    FontWeight.w600),
                                          ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Register link
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "Don't have an account?  ",
                              style: TextStyle(
                                  fontSize: 13,
                                  color: cs.cTextSecondary),
                            ),
                            GestureDetector(
                              onTap: () => Navigator.pushReplacementNamed(
                                  context, AppRoutes.register),
                              child: Text(
                                'Create one',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: cs.cAccent,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  final Color color;
  const _Label(this.text, this.color);
  @override
  Widget build(BuildContext context) => Text(
        text,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: 1.2,
          color: color,
        ),
      );
}
