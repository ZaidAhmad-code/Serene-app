import 'package:flutter/material.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../core/theme.dart';
import '../models/assessment.dart';
import '../services/api_service.dart';
import '../widgets/app_button.dart';
import '../widgets/crisis_banner.dart';

class AssessmentsScreen extends StatelessWidget {
  const AssessmentsScreen({super.key});

  static const _types = [
    {
      'id': 'phq9',
      'title': 'PHQ-9 Depression',
      'icon': '🧠',
      'desc': 'Patient Health Questionnaire — measures depression severity.',
      'duration': '5 min',
      'color': Color(0xFF6366f1),
    },
    {
      'id': 'gad7',
      'title': 'GAD-7 Anxiety',
      'icon': '😰',
      'desc': 'Generalized Anxiety Disorder scale.',
      'duration': '4 min',
      'color': Color(0xFFf59e0b),
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: const Text('Assessments'),
        backgroundColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Mental Health Check-ins',
            style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
                letterSpacing: -0.3),
          ),
          const SizedBox(height: 4),
          const Text(
            'Evidence-based questionnaires to track your wellbeing.',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 24),
          ..._types.map((t) => _AssessmentCard(type: t)),
          const SizedBox(height: 24),
          const _AssessmentHistory(),
        ],
      ),
    );
  }
}

class _AssessmentCard extends StatelessWidget {
  final Map<String, dynamic> type;
  const _AssessmentCard({required this.type});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(type['icon'] as String,
                    style: const TextStyle(fontSize: 32)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(type['title'] as String,
                          style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary)),
                      Text(type['desc'] as String,
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.bg,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.timer_outlined,
                          size: 12, color: AppColors.textMuted),
                      const SizedBox(width: 4),
                      Text(type['duration'] as String,
                          style: const TextStyle(
                              fontSize: 11, color: AppColors.textMuted)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Start Assessment',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => _TakeAssessmentScreen(
                      typeId: type['id'] as String,
                      title: type['title'] as String,
                    ),
                  ),
                );
              },
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Take Assessment ──────────────────────────────────────────────────────────
class _TakeAssessmentScreen extends StatefulWidget {
  final String typeId;
  final String title;
  const _TakeAssessmentScreen({required this.typeId, required this.title});

  @override
  State<_TakeAssessmentScreen> createState() => _TakeAssessmentScreenState();
}

class _TakeAssessmentScreenState extends State<_TakeAssessmentScreen> {
  AssessmentGetResponse? _data;
  final Map<int, int> _answers = {};
  bool _loading = true;
  bool _submitting = false;
  AssessmentSubmitResponse? _result;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final d = await ApiService().getAssessment(widget.typeId);
      setState(() { _data = d; _loading = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _loading = false; });
    }
  }

  Future<void> _submit() async {
    if (_data == null) return;
    final answers = List.generate(
        _data!.questions.length, (i) => _answers[i] ?? 0);
    setState(() { _submitting = true; _error = null; });
    try {
      final r = await ApiService().submitAssessment(widget.typeId, answers);
      setState(() { _result = r; _submitting = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _submitting = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: AppColors.border),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
          : _result != null
              ? _ResultView(result: _result!, onDone: () => Navigator.pop(context))
              : _QuizView(
                  data: _data!,
                  answers: _answers,
                  submitting: _submitting,
                  error: _error,
                  onAnswer: (qi, val) => setState(() => _answers[qi] = val),
                  onSubmit: _submit,
                ),
    );
  }
}

class _QuizView extends StatelessWidget {
  final AssessmentGetResponse data;
  final Map<int, int> answers;
  final bool submitting;
  final String? error;
  final void Function(int, int) onAnswer;
  final VoidCallback onSubmit;

  const _QuizView({
    required this.data,
    required this.answers,
    required this.submitting,
    required this.error,
    required this.onAnswer,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final answered = answers.length;
    final total = data.questions.length;

    return Column(
      children: [
        // Progress
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: LinearProgressIndicator(
                  value: total > 0 ? answered / total : 0,
                  backgroundColor: AppColors.border,
                  color: AppColors.primary,
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 12),
              Text('$answered / $total',
                  style: const TextStyle(
                      fontSize: 12, color: AppColors.textMuted)),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: data.questions.length,
            itemBuilder: (_, i) {
              final q = data.questions[i];
              return _QuestionCard(
                index: i,
                question: q,
                options: data.options,
                selected: answers[i],
                onSelect: (v) => onAnswer(i, v),
              );
            },
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(error!,
                style: const TextStyle(color: AppColors.danger, fontSize: 13)),
          ),
        Padding(
          padding: const EdgeInsets.all(16),
          child: AppButton(
            label: 'Submit Answers',
            loading: submitting,
            onPressed: answered == total ? onSubmit : null,
            width: double.infinity,
          ),
        ),
      ],
    );
  }
}

class _QuestionCard extends StatelessWidget {
  final int index;
  final AssessmentQuestion question;
  final List<AssessmentOption> options;
  final int? selected;
  final void Function(int) onSelect;

  const _QuestionCard({
    required this.index,
    required this.question,
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Q${index + 1}',
              style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.accent,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1)),
          const SizedBox(height: 6),
          Text(question.text,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary)),
          const SizedBox(height: 14),
          ...options.map((o) => GestureDetector(
                onTap: () => onSelect(o.value),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: selected == o.value
                        ? AppColors.primary.withValues(alpha: 0.08)
                        : AppColors.bg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: selected == o.value
                          ? AppColors.primary
                          : AppColors.border,
                      width: selected == o.value ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: selected == o.value
                              ? AppColors.primary
                              : Colors.transparent,
                          border: Border.all(
                            color: selected == o.value
                                ? AppColors.primary
                                : AppColors.border,
                          ),
                        ),
                        child: selected == o.value
                            ? const Icon(Icons.check,
                                size: 11, color: Colors.white)
                            : null,
                      ),
                      const SizedBox(width: 10),
                      Text(o.label,
                          style: TextStyle(
                            fontSize: 13,
                            color: selected == o.value
                                ? AppColors.primary
                                : AppColors.textSecondary,
                            fontWeight: selected == o.value
                                ? FontWeight.w600
                                : FontWeight.w400,
                          )),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }
}

class _ResultView extends StatelessWidget {
  final AssessmentSubmitResponse result;
  final VoidCallback onDone;

  const _ResultView({required this.result, required this.onDone});

  Color _severityColor(String severity) {
    final s = severity.toLowerCase();
    if (s.contains('minimal') || s.contains('none')) return AppColors.success;
    if (s.contains('mild')) return Colors.lime.shade600;
    if (s.contains('moderate')) return AppColors.warning;
    return AppColors.danger;
  }

  @override
  Widget build(BuildContext context) {
    final color = _severityColor(result.interpretation.severity);
    final pct = result.maxScore > 0 ? result.score / result.maxScore : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          const SizedBox(height: 16),
          CircularPercentIndicator(
            radius: 70,
            lineWidth: 10,
            percent: pct.clamp(0.0, 1.0),
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('${result.score}',
                    style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: color)),
                Text('/ ${result.maxScore}',
                    style: const TextStyle(
                        fontSize: 13, color: AppColors.textMuted)),
              ],
            ),
            progressColor: color,
            backgroundColor: color.withValues(alpha: 0.12),
          ),
          const SizedBox(height: 24),
          Text(result.interpretation.severity,
              style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                  color: color,
                  letterSpacing: -0.3)),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Text(result.interpretation.description,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.6)),
          ),
          if (result.interpretation.recommendation != null) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.accent.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                    color: AppColors.accent.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Recommendation',
                      style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                          fontSize: 13)),
                  const SizedBox(height: 6),
                  Text(result.interpretation.recommendation!,
                      style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                          height: 1.5)),
                ],
              ),
            ),
          ],
          if (result.crisisAlert) ...[
            const SizedBox(height: 16),
            const CrisisBanner(),
          ],
          const SizedBox(height: 28),
          AppButton(
            label: 'Done',
            onPressed: onDone,
            width: double.infinity,
          ),
        ],
      ),
    );
  }
}

// ─── Assessment History ───────────────────────────────────────────────────────
class _AssessmentHistory extends StatefulWidget {
  const _AssessmentHistory();
  @override
  State<_AssessmentHistory> createState() => _AssessmentHistoryState();
}

class _AssessmentHistoryState extends State<_AssessmentHistory> {
  List<AssessmentHistoryItem>? _history;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final h = await ApiService().getAssessmentHistory();
      setState(() { _history = h; _loading = false; });
    } catch (_) {
      setState(() { _history = []; _loading = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(
          child: CircularProgressIndicator(color: AppColors.primary));
    }
    if (_history == null || _history!.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Past Assessments',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary)),
        const SizedBox(height: 12),
        ..._history!.map((h) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(h.type.toUpperCase(),
                        style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                            letterSpacing: 0.8)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(h.severity,
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary)),
                        Text('Score: ${h.score}',
                            style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                  Text(
                    h.timestamp.substring(0, 10),
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textMuted),
                  ),
                ],
              ),
            )),
      ],
    );
  }
}
