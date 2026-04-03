import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/theme_ext.dart';
import '../providers/server_provider.dart';
import '../providers/theme_provider.dart';
import '../services/api_service.dart';

class ServerSetupScreen extends StatefulWidget {
  /// If [isEditing] is true we're coming from the profile page —
  /// show a back button and don't redirect to login on success.
  final bool isEditing;
  const ServerSetupScreen({super.key, this.isEditing = false});

  @override
  State<ServerSetupScreen> createState() => _ServerSetupScreenState();
}

class _ServerSetupScreenState extends State<ServerSetupScreen>
    with SingleTickerProviderStateMixin {
  final _urlCtrl = TextEditingController();
  late AnimationController _animCtrl;
  late Animation<double> _fadeAnim;
  late Animation<Offset> _slideAnim;

  @override
  void initState() {
    super.initState();
    // Pre-fill with current URL
    final server = context.read<ServerProvider>();
    _urlCtrl.text = server.baseUrl;

    _animCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnim =
        CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut);
    _slideAnim = Tween<Offset>(
            begin: const Offset(0, 0.06), end: Offset.zero)
        .animate(
            CurvedAnimation(parent: _animCtrl, curve: Curves.easeOut));
    _animCtrl.forward();
  }

  @override
  void dispose() {
    _urlCtrl.dispose();
    _animCtrl.dispose();
    super.dispose();
  }

  Future<void> _connect() async {
    final url = _urlCtrl.text.trim();
    if (url.isEmpty) return;

    final server = context.read<ServerProvider>();
    final ok = await server.saveAndTest(url);
    if (!mounted) return;

    if (ok) {
      // Invalidate cached URL in ApiService so next call picks up new one
      ApiService().invalidateUrl();

      if (widget.isEditing) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Backend connected ✓'),
            backgroundColor: context.cSuccess,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        Navigator.pushReplacementNamed(context, AppRoutes.login);
      }
    }
    // If failed, the status in ServerProvider drives the error UI below
  }

  @override
  Widget build(BuildContext context) {
    final cs = context;
    final server = context.watch<ServerProvider>();
    final isTesting = server.status == ConnectionStatus.testing;

    return Scaffold(
      backgroundColor: cs.cBg,
      appBar: widget.isEditing
          ? AppBar(
              title: const Text('Backend Server'),
              backgroundColor: cs.cSurface,
              elevation: 0,
              bottom: PreferredSize(
                preferredSize: const Size.fromHeight(1),
                child: Container(height: 1, color: cs.cBorder),
              ),
            )
          : null,
      body: Stack(
        children: [
          // Decorative blobs (same as login)
          Positioned(
            top: -80,
            right: -80,
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cs.cPrimary.withValues(alpha: 0.08),
              ),
            ),
          ),
          Positioned(
            bottom: -60,
            left: -60,
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: cs.cAccent.withValues(alpha: 0.06),
              ),
            ),
          ),

          // Theme toggle (only on first-launch, not edit mode)
          if (!widget.isEditing)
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

          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 32),
                child: FadeTransition(
                  opacity: _fadeAnim,
                  child: SlideTransition(
                    position: _slideAnim,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!widget.isEditing) ...[
                          // Logo
                          Center(
                            child: Column(
                              children: [
                                Container(
                                  width: 72,
                                  height: 72,
                                  decoration: BoxDecoration(
                                    borderRadius:
                                        BorderRadius.circular(20),
                                    boxShadow: [
                                      BoxShadow(
                                        color: cs.cPrimary
                                            .withValues(alpha: 0.25),
                                        blurRadius: 20,
                                        offset: const Offset(0, 8),
                                      ),
                                    ],
                                  ),
                                  child: ClipRRect(
                                    borderRadius:
                                        BorderRadius.circular(20),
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
                          const SizedBox(height: 40),
                        ],

                        // Card
                        Container(
                          decoration: BoxDecoration(
                            color: cs.cSurface,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: cs.cBorder),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(
                                    alpha: cs.isDark ? 0.3 : 0.05),
                                blurRadius: 24,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.all(28),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.stretch,
                            children: [
                              // Icon + title
                              Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      color: cs.cPrimary
                                          .withValues(alpha: 0.1),
                                      borderRadius:
                                          BorderRadius.circular(12),
                                    ),
                                    child: Icon(Icons.dns_rounded,
                                        color: cs.cPrimary, size: 22),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Connect to Backend',
                                          style: TextStyle(
                                            fontSize: 17,
                                            fontWeight: FontWeight.w700,
                                            color: cs.cTextPrimary,
                                            letterSpacing: -0.3,
                                          ),
                                        ),
                                        Text(
                                          'Enter your Flask server address',
                                          style: TextStyle(
                                              fontSize: 12,
                                              color: cs.cTextMuted),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 24),

                              // Info box
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: cs.cInfo.withValues(alpha: 0.07),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                      color:
                                          cs.cInfo.withValues(alpha: 0.2)),
                                ),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.info_outline_rounded,
                                            size: 14, color: cs.cInfo),
                                        const SizedBox(width: 6),
                                        Text(
                                          'How to find your backend URL',
                                          style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: cs.cInfo),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    _InfoLine(
                                      icon: Icons.computer_rounded,
                                      text:
                                          'Android emulator → http://10.0.2.2:5000',
                                      color: cs.cTextSecondary,
                                    ),
                                    const SizedBox(height: 4),
                                    _InfoLine(
                                      icon: Icons.wifi_rounded,
                                      text:
                                          'Real device (same Wi-Fi) → http://<PC_IP>:5000',
                                      color: cs.cTextSecondary,
                                    ),
                                    const SizedBox(height: 8),
                                    _InfoTip(
                                      text:
                                          'Yes — your phone and PC must be on the same Wi-Fi network. '
                                          'Find your PC\'s IP with  ipconfig (Windows) or  ifconfig / ip a (Linux/Mac).',
                                      color: cs.cTextMuted,
                                    ),
                                  ],
                                ),
                              ),

                              const SizedBox(height: 20),

                              // URL field
                              Text(
                                'BACKEND URL',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1.2,
                                  color: cs.cAccent,
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextField(
                                controller: _urlCtrl,
                                keyboardType: TextInputType.url,
                                autocorrect: false,
                                style: TextStyle(
                                    color: cs.cTextPrimary,
                                    fontSize: 14,
                                    fontFamily: 'monospace'),
                                onSubmitted: (_) => _connect(),
                                decoration: InputDecoration(
                                  hintText: 'http://192.168.1.x:5000',
                                  hintStyle: TextStyle(
                                      color: cs.cTextMuted,
                                      fontSize: 13),
                                  prefixIcon: Icon(Icons.link_rounded,
                                      size: 18, color: cs.cTextMuted),
                                  filled: true,
                                  fillColor: cs.cBg,
                                  border: OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                    borderSide:
                                        BorderSide(color: cs.cBorder),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                    borderSide:
                                        BorderSide(color: cs.cBorder),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius:
                                        BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                        color: cs.cAccent, width: 2),
                                  ),
                                  contentPadding:
                                      const EdgeInsets.symmetric(
                                          horizontal: 14, vertical: 14),
                                ),
                              ),

                              // Status feedback
                              if (server.status ==
                                  ConnectionStatus.failed) ...[
                                const SizedBox(height: 12),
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
                                          server.errorMessage ??
                                              'Could not reach the server. Check the URL and that the server is running.',
                                          style: TextStyle(
                                              fontSize: 13,
                                              color: cs.cDanger),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],

                              if (server.status ==
                                  ConnectionStatus.connected) ...[
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 10),
                                  decoration: BoxDecoration(
                                    color: cs.cSuccess
                                        .withValues(alpha: 0.08),
                                    borderRadius:
                                        BorderRadius.circular(10),
                                    border: Border.all(
                                        color: cs.cSuccess
                                            .withValues(alpha: 0.3)),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.check_circle_outline,
                                          size: 15, color: cs.cSuccess),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Connected! Redirecting…',
                                        style: TextStyle(
                                            fontSize: 13,
                                            color: cs.cSuccess),
                                      ),
                                    ],
                                  ),
                                ),
                              ],

                              const SizedBox(height: 24),

                              // Connect button
                              SizedBox(
                                height: 50,
                                child: ElevatedButton(
                                  onPressed: isTesting ? null : _connect,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: cs.cPrimary,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(14)),
                                  ),
                                  child: isTesting
                                      ? const SizedBox(
                                          width: 20,
                                          height: 20,
                                          child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white),
                                        )
                                      : Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            const Icon(
                                                Icons.link_rounded,
                                                size: 18),
                                            const SizedBox(width: 8),
                                            Text(
                                              widget.isEditing
                                                  ? 'Test & Save'
                                                  : 'Connect & Continue',
                                              style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight:
                                                      FontWeight.w600),
                                            ),
                                          ],
                                        ),
                                ),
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
          ),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  const _InfoLine(
      {required this.icon, required this.text, required this.color});
  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 13, color: color),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text,
              style: TextStyle(
                  fontSize: 11, color: color, fontFamily: 'monospace')),
        ),
      ],
    );
  }
}

class _InfoTip extends StatelessWidget {
  final String text;
  final Color color;
  const _InfoTip({required this.text, required this.color});
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: context.cBorder.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(text,
          style: TextStyle(fontSize: 11, color: color, height: 1.5)),
    );
  }
}
