import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/theme.dart';

class WellnessScreen extends StatefulWidget {
  const WellnessScreen({super.key});
  @override
  State<WellnessScreen> createState() => _WellnessScreenState();
}

class _WellnessScreenState extends State<WellnessScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tab;

  static const _tabs = ['Breathing', 'Meditation', 'Grounding', 'Journaling'];

  static const _exercises = {
    'Breathing': [
      {
        'icon': '🫁',
        'title': 'Box Breathing',
        'desc': '4-4-4-4 pattern to calm your nervous system in minutes.',
        'action': 'Start',
        'tag': 'box',
      },
      {
        'icon': '🌊',
        'title': '4-7-8 Breathing',
        'desc': 'Inhale 4s, hold 7s, exhale 8s — promotes deep relaxation.',
        'action': 'Start',
        'tag': '478',
      },
      {
        'icon': '🍃',
        'title': 'Belly Breathing',
        'desc': 'Diaphragmatic breathing to reduce stress instantly.',
        'action': 'Start',
        'tag': 'belly',
      },
    ],
    'Meditation': [
      {
        'icon': '🧘',
        'title': 'Body Scan',
        'desc': 'Progressive relaxation from head to toe in 10 minutes.',
        'action': 'Begin',
        'tag': 'body_scan',
      },
      {
        'icon': '🌟',
        'title': 'Loving Kindness',
        'desc': 'Cultivate compassion for yourself and others.',
        'action': 'Begin',
        'tag': 'loving_kindness',
      },
      {
        'icon': '🎯',
        'title': 'Mindfulness',
        'desc': 'Present-moment awareness without judgement.',
        'action': 'Begin',
        'tag': 'mindfulness',
      },
    ],
    'Grounding': [
      {
        'icon': '5️⃣',
        'title': '5-4-3-2-1 Technique',
        'desc': 'Use your senses to anchor yourself to the present.',
        'action': 'Try',
        'tag': '54321',
      },
      {
        'icon': '🌍',
        'title': 'Physical Grounding',
        'desc': 'Connect with your physical environment and body.',
        'action': 'Try',
        'tag': 'physical',
      },
      {
        'icon': '🔢',
        'title': 'Mental Grounding',
        'desc': 'Cognitive techniques to interrupt anxious thinking.',
        'action': 'Try',
        'tag': 'mental',
      },
    ],
    'Journaling': [
      {
        'icon': '📔',
        'title': 'Gratitude Journal',
        'desc': 'Record three things you are grateful for today.',
        'action': 'Write',
        'tag': 'gratitude',
      },
      {
        'icon': '💭',
        'title': 'Thought Reframing',
        'desc': 'Challenge negative thoughts with balanced perspectives.',
        'action': 'Write',
        'tag': 'reframe',
      },
      {
        'icon': '🌱',
        'title': 'Growth Reflection',
        'desc': 'Reflect on your personal growth and progress.',
        'action': 'Write',
        'tag': 'growth',
      },
    ],
  };

  @override
  void initState() {
    super.initState();
    _tab = TabController(length: _tabs.length, vsync: this);
  }

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Wellness Center'),
        backgroundColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(49),
          child: TabBar(
            controller: _tab,
            tabs: _tabs.map((t) => Tab(text: t)).toList(),
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textMuted,
            indicatorColor: AppColors.primary,
            indicatorSize: TabBarIndicatorSize.label,
            labelStyle: const TextStyle(
                fontSize: 13, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      body: TabBarView(
        controller: _tab,
        children: _tabs.map((tab) {
          final exs = _exercises[tab]!;
          return GridView.count(
            padding: const EdgeInsets.all(16),
            crossAxisCount: 1,
            childAspectRatio: 3.2,
            mainAxisSpacing: 14,
            children: exs
                .map((ex) => _ExerciseCard(exercise: ex))
                .toList(),
          );
        }).toList(),
      ),
    );
  }
}

class _ExerciseCard extends StatelessWidget {
  final Map<String, dynamic> exercise;
  const _ExerciseCard({required this.exercise});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Text(exercise['icon'] as String,
              style: const TextStyle(fontSize: 34)),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(exercise['title'] as String,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary)),
                const SizedBox(height: 3),
                Text(exercise['desc'] as String,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                        height: 1.4)),
              ],
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: () {
              final tag = exercise['tag'] as String;
              final tab = exercise['action'] as String;
              // Breathing exercises get the animated guide
              if (tab == 'Start') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => _BreathingGuide(
                        tag: tag,
                        title: exercise['title'] as String),
                  ),
                );
              } else if (tab == 'Write') {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => _JournalingScreen(
                        title: exercise['title'] as String),
                  ),
                );
              } else {
                // Grounding / Meditation — simple text guide
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => _GuideScreen(
                      title: exercise['title'] as String,
                      desc: exercise['desc'] as String,
                    ),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
              elevation: 0,
              minimumSize: Size.zero,
            ),
            child: Text(exercise['action'] as String,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}

// ─── Breathing Guide (animated) ───────────────────────────────────────────────
class _BreathingGuide extends StatefulWidget {
  final String tag;
  final String title;
  const _BreathingGuide({required this.tag, required this.title});
  @override
  State<_BreathingGuide> createState() => _BreathingGuideState();
}

class _BreathingGuideState extends State<_BreathingGuide>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  String _phase = 'Inhale';
  int _countdown = 4;
  bool _running = false;

  // [inhale, hold, exhale, hold2]
  Map<String, List<int>> get _pattern => {
    'box': [4, 4, 4, 4],
    '478': [4, 7, 8, 0],
    'belly': [4, 0, 6, 0],
  };

  List<int> get _phases => _pattern[widget.tag] ?? [4, 0, 4, 0];

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this, duration: const Duration(seconds: 4));
    _scale = Tween<double>(begin: 0.6, end: 1.0).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  void _start() {
    setState(() => _running = true);
    _runCycle();
  }

  void _stop() {
    _ctrl.stop();
    setState(() { _running = false; _phase = 'Inhale'; _countdown = _phases[0]; });
  }

  Future<void> _runCycle() async {
    final labels = ['Inhale', 'Hold', 'Exhale', 'Hold'];
    while (_running && mounted) {
      for (var i = 0; i < 4; i++) {
        final secs = _phases[i];
        if (secs == 0) continue;
        setState(() { _phase = labels[i]; _countdown = secs; });

        _ctrl.duration = Duration(seconds: secs);
        if (i == 0) {
          _ctrl.forward(from: 0);
        } else if (i == 2) {
          _ctrl.reverse(from: 1);
        }

        for (var t = secs; t > 0; t--) {
          if (!_running || !mounted) return;
          setState(() => _countdown = t);
          await Future.delayed(const Duration(seconds: 1));
        }
      }
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(widget.title,
            style: const TextStyle(
                color: Colors.white,
                fontFamily: 'Georgia',
                fontSize: 18)),
        elevation: 0,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedBuilder(
              animation: _scale,
              builder: (context, child) => Container(
                width: 200 * _scale.value + 80,
                height: 200 * _scale.value + 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.15),
                  border: Border.all(
                      color: Colors.white.withValues(alpha: 0.4), width: 2),
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _phase,
                        style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: -0.3),
                      ),
                      Text(
                        '$_countdown',
                        style: TextStyle(
                            fontSize: 48,
                            fontWeight: FontWeight.w800,
                            color: Colors.white.withValues(alpha: 0.85)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 48),
            GestureDetector(
              onTap: _running ? _stop : _start,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 36, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                      color: Colors.white.withValues(alpha: 0.4)),
                ),
                child: Text(
                  _running ? 'Stop' : 'Begin',
                  style: const TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Simple guide screen ──────────────────────────────────────────────────────
class _GuideScreen extends StatelessWidget {
  final String title;
  final String desc;
  const _GuideScreen({required this.title, required this.desc});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
          title: Text(title),
          backgroundColor: Colors.white,
          elevation: 0),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Text(desc,
                style: const TextStyle(
                    fontSize: 15,
                    color: AppColors.textSecondary,
                    height: 1.6)),
            const SizedBox(height: 24),
            const Text('Take a moment to focus.',
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary)),
            const SizedBox(height: 8),
            const Text(
              'Find a comfortable position, take a few slow breaths, and gently follow the guidance.',
              style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Journaling screen ────────────────────────────────────────────────────────
class _JournalingScreen extends StatefulWidget {
  final String title;
  const _JournalingScreen({required this.title});
  @override
  State<_JournalingScreen> createState() => _JournalingScreenState();
}

class _JournalingScreenState extends State<_JournalingScreen> {
  final _ctrl = TextEditingController();
  bool _saved = false;
  bool _loading = true;

  String get _prefKey =>
      'journal_${widget.title.replaceAll(' ', '_').toLowerCase()}';

  @override
  void initState() {
    super.initState();
    _loadDraft();
  }

  Future<void> _loadDraft() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefKey) ?? '';
    setState(() {
      _ctrl.text = saved;
      _ctrl.selection = TextSelection.collapsed(offset: _ctrl.text.length);
      _loading = false;
    });
  }

  Future<void> _save() async {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, text);
    setState(() => _saved = true);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Entry saved ✓'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.white,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Save',
                style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary))
          : Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'What\'s on your mind?',
                    style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: TextField(
                      controller: _ctrl,
                      maxLines: null,
                      expands: true,
                      textAlignVertical: TextAlignVertical.top,
                      onChanged: (_) {
                        if (_saved) setState(() => _saved = false);
                      },
                      style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.textPrimary,
                          height: 1.7),
                      decoration: InputDecoration(
                        hintText: 'Start writing freely…',
                        hintStyle: const TextStyle(
                            color: AppColors.textMuted, fontSize: 15),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide:
                              const BorderSide(color: AppColors.border),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide:
                              const BorderSide(color: AppColors.border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                              color: AppColors.accent, width: 1.5),
                        ),
                        contentPadding: const EdgeInsets.all(16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
