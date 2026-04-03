class AssessmentQuestion {
  final int id;
  final String text;
  const AssessmentQuestion({required this.id, required this.text});
  factory AssessmentQuestion.fromJson(Map<String, dynamic> j) =>
      AssessmentQuestion(id: j['id'] as int, text: j['text'] as String);
}

class AssessmentOption {
  final int value;
  final String label;
  const AssessmentOption({required this.value, required this.label});
  factory AssessmentOption.fromJson(Map<String, dynamic> j) =>
      AssessmentOption(value: j['value'] as int, label: j['label'] as String);
}

class AssessmentGetResponse {
  final String title;
  final String description;
  final List<AssessmentQuestion> questions;
  final List<AssessmentOption> options;

  const AssessmentGetResponse({
    required this.title,
    required this.description,
    required this.questions,
    required this.options,
  });

  factory AssessmentGetResponse.fromJson(Map<String, dynamic> j) =>
      AssessmentGetResponse(
        title: j['title'] as String,
        description: j['description'] as String,
        questions: (j['questions'] as List)
            .map((q) => AssessmentQuestion.fromJson(q))
            .toList(),
        options: (j['options'] as List)
            .map((o) => AssessmentOption.fromJson(o))
            .toList(),
      );
}

class AssessmentInterpretation {
  final String severity;
  final String description;
  final String? recommendation;

  const AssessmentInterpretation({
    required this.severity,
    required this.description,
    this.recommendation,
  });

  factory AssessmentInterpretation.fromJson(Map<String, dynamic> j) =>
      AssessmentInterpretation(
        severity: j['severity'] as String,
        description: j['description'] as String,
        recommendation: j['recommendation'],
      );
}

class AssessmentSubmitResponse {
  final int id;
  final int score;
  final int maxScore;
  final AssessmentInterpretation interpretation;
  final bool crisisAlert;

  const AssessmentSubmitResponse({
    required this.id,
    required this.score,
    required this.maxScore,
    required this.interpretation,
    required this.crisisAlert,
  });

  factory AssessmentSubmitResponse.fromJson(Map<String, dynamic> j) =>
      AssessmentSubmitResponse(
        id: j['id'] as int,
        score: j['score'] as int,
        maxScore: j['max_score'] as int,
        interpretation:
            AssessmentInterpretation.fromJson(j['interpretation']),
        crisisAlert: j['crisis_alert'] == true,
      );
}

class AssessmentHistoryItem {
  final int id;
  final String type;
  final int score;
  final String severity;
  final String timestamp;

  const AssessmentHistoryItem({
    required this.id,
    required this.type,
    required this.score,
    required this.severity,
    required this.timestamp,
  });

  factory AssessmentHistoryItem.fromJson(Map<String, dynamic> j) =>
      AssessmentHistoryItem(
        id: j['id'] as int,
        type: j['type'] as String,
        score: j['score'] as int,
        severity: j['severity'] as String,
        timestamp: j['timestamp'] as String,
      );
}
