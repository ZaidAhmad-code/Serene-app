import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/constants.dart';
import '../core/theme_ext.dart';
import '../providers/auth_provider.dart';
import '../providers/chat_provider.dart';
import '../providers/theme_provider.dart';
import '../widgets/message_bubble.dart';
import '../widgets/chat_input.dart';
import '../widgets/session_tile.dart';
import '../widgets/crisis_banner.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final chat = context.read<ChatProvider>();
    chat.addListener(_onChatChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      chat.loadSessions();
    });
  }

  void _onChatChanged() {
    // Scroll to bottom whenever messages change
    WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
  }

  @override
  void dispose() {
    context.read<ChatProvider>().removeListener(_onChatChanged);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = context;
    final auth = context.watch<AuthProvider>();
    final chat = context.watch<ChatProvider>();

    return Scaffold(
      backgroundColor: cs.cBg,
      drawer: _SessionDrawer(
        onClose: () => Navigator.pop(context),
      ),
      appBar: AppBar(
        backgroundColor: cs.cSurface,
        elevation: 0,
        leading: Builder(
          builder: (ctx) => IconButton(
            icon: Icon(Icons.menu_rounded, color: cs.cTextPrimary),
            onPressed: () => Scaffold.of(ctx).openDrawer(),
            tooltip: 'Sessions',
          ),
        ),
        title: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(
                  'assets/images/serene.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Serene',
                    style: TextStyle(
                      fontFamily: 'Georgia',
                      fontSize: 17,
                      fontWeight: FontWeight.w400,
                      color: cs.cTextPrimary,
                    )),
                Text('Your gentle companion',
                    style: TextStyle(
                        fontSize: 10,
                        color: cs.cTextMuted,
                        letterSpacing: 0)),
              ],
            ),
          ],
        ),
        actions: [
          if (chat.crisisDetected)
            IconButton(
              icon: Icon(Icons.warning_amber_rounded,
                  color: cs.cDanger),
              onPressed: () => _showCrisisSheet(context),
              tooltip: 'Crisis Support',
            ),
          // Dark mode toggle
          Consumer<ThemeProvider>(
            builder: (context, tp, child) => IconButton(
              icon: Icon(
                tp.isDark
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
                color: cs.cTextMuted,
                size: 20,
              ),
              onPressed: tp.toggle,
              tooltip: 'Toggle theme',
            ),
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert_rounded,
                color: cs.cTextSecondary),
            onSelected: (v) async {
              if (v == 'new') {
                chat.startNewChat();
              } else if (v == 'dashboard') {
                Navigator.pushNamed(context, AppRoutes.dashboard);
              } else if (v == 'assessments') {
                Navigator.pushNamed(context, AppRoutes.assessments);
              } else if (v == 'wellness') {
                Navigator.pushNamed(context, AppRoutes.wellness);
              } else if (v == 'profile') {
                Navigator.pushNamed(context, AppRoutes.profile);
              } else if (v == 'logout') {
                await auth.logout();
                if (context.mounted) {
                  Navigator.pushReplacementNamed(
                      context, AppRoutes.login);
                }
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(
                  value: 'new',
                  child: ListTile(
                      dense: true,
                      leading: Icon(Icons.add_comment_outlined),
                      title: Text('New Chat'))),
              const PopupMenuItem(
                  value: 'dashboard',
                  child: ListTile(
                      dense: true,
                      leading: Icon(Icons.bar_chart_rounded),
                      title: Text('Dashboard'))),
              const PopupMenuItem(
                  value: 'assessments',
                  child: ListTile(
                      dense: true,
                      leading: Icon(Icons.assignment_outlined),
                      title: Text('Assessments'))),
              const PopupMenuItem(
                  value: 'wellness',
                  child: ListTile(
                      dense: true,
                      leading: Icon(Icons.spa_outlined),
                      title: Text('Wellness'))),
              const PopupMenuItem(
                  value: 'profile',
                  child: ListTile(
                      dense: true,
                      leading: Icon(Icons.person_outline),
                      title: Text('Profile'))),
              const PopupMenuDivider(),
              PopupMenuItem(
                  value: 'logout',
                  child: ListTile(
                      dense: true,
                      leading: Icon(Icons.logout,
                          color: cs.cDanger),
                      title: Text('Sign Out',
                          style:
                              TextStyle(color: cs.cDanger)))),
            ],
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: cs.cBorder),
        ),
      ),
      body: Column(
        children: [
          // Crisis banner
          if (chat.crisisDetected)
            GestureDetector(
              onTap: () => _showCrisisSheet(context),
              child: Container(
                color: cs.cDanger.withValues(alpha: 0.08),
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 10),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber_rounded,
                        size: 16, color: cs.cDanger),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Crisis resources are available. Tap to view.',
                        style: TextStyle(
                            fontSize: 13, color: cs.cDanger),
                      ),
                    ),
                    Icon(Icons.chevron_right, color: cs.cDanger),
                  ],
                ),
              ),
            ),

          // Messages
          Expanded(
            child: chat.messages.isEmpty
                ? _WelcomeView(
                    username:
                        auth.user?.displayLabel ?? 'friend',
                    onPrompt: (p) => chat.sendMessage(p),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 12),
                    itemCount: chat.messages.length,
                    itemBuilder: (_, i) =>
                        MessageBubble(message: chat.messages[i]),
                  ),
          ),

          // Input
          ChatInput(
            disabled: chat.isStreaming,
            onSend: chat.sendMessage,
          ),
        ],
      ),
    );
  }

  void _showCrisisSheet(BuildContext ctx) {
    final cs = ctx;
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        maxChildSize: 0.95,
        minChildSize: 0.4,
        builder: (_, sc) => Container(
          decoration: BoxDecoration(
            color: cs.cSurface,
            borderRadius:
                const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              Container(
                margin: const EdgeInsets.only(top: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: cs.cBorder,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  controller: sc,
                  child: const Padding(
                    padding: EdgeInsets.all(16),
                    child: CrisisBanner(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Session Drawer ───────────────────────────────────────────────────────────
class _SessionDrawer extends StatelessWidget {
  final VoidCallback onClose;
  const _SessionDrawer({required this.onClose});

  @override
  Widget build(BuildContext context) {
    final cs = context;
    final chat = context.watch<ChatProvider>();

    return Drawer(
      width: 280,
      backgroundColor: cs.cSurface,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset('assets/images/serene.png',
                        width: 26, height: 26, fit: BoxFit.cover),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Conversations',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: cs.cTextPrimary),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded,
                        size: 18, color: cs.cTextMuted),
                    onPressed: onClose,
                  ),
                ],
              ),
            ),

            Divider(height: 1, color: cs.cBorder),
            const SizedBox(height: 8),

            // New chat button
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () {
                    chat.startNewChat();
                    onClose();
                  },
                  icon: Icon(Icons.add_rounded,
                      size: 16, color: cs.cPrimary),
                  label: Text('New Chat',
                      style: TextStyle(color: cs.cPrimary)),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: cs.cPrimary,
                    side: BorderSide(color: cs.cBorder),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),

            // Session list
            Expanded(
              child: chat.sessions.isEmpty
                  ? Center(
                      child: Text(
                        'No conversations yet',
                        style: TextStyle(
                            fontSize: 13, color: cs.cTextMuted),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      itemCount: chat.sessions.length,
                      itemBuilder: (_, i) {
                        final s = chat.sessions[i];
                        return SessionTile(
                          session: s,
                          isActive: chat.currentSessionId == s.id,
                          onTap: () {
                            chat.loadSession(s.id);
                            onClose();
                          },
                          onDelete: () => chat.deleteSession(s.id),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Welcome view ─────────────────────────────────────────────────────────────
class _WelcomeView extends StatelessWidget {
  final String username;
  final void Function(String) onPrompt;

  const _WelcomeView({required this.username, required this.onPrompt});

  static const _prompts = [
    "I've been feeling anxious lately…",
    "Help me with breathing exercises",
    "I need to talk about something",
    "How can I improve my sleep?",
  ];

  @override
  Widget build(BuildContext context) {
    final cs = context;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 32),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: cs.cPrimary.withValues(alpha: 0.2),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                'assets/images/serene.png',
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Hello, $username 👋',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: cs.cTextPrimary,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "I'm here to listen. Share what's on your mind.",
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 14, color: cs.cTextSecondary),
          ),
          const SizedBox(height: 32),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            alignment: WrapAlignment.center,
            children: _prompts
                .map((p) => GestureDetector(
                      onTap: () => onPrompt(p),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: cs.cSurface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: cs.cBorder),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black
                                  .withValues(alpha: 0.04),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Text(p,
                            style: TextStyle(
                                fontSize: 13,
                                color: cs.cTextSecondary)),
                      ),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }
}
