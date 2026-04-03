// ─── Routes ───────────────────────────────────────────────────────────────────
class AppRoutes {
  static const splash      = '/';
  static const serverSetup = '/server-setup';
  static const login       = '/login';
  static const register    = '/register';
  static const chat        = '/chat';
  static const assessments = '/assessments';
  static const wellness    = '/wellness';
  static const dashboard   = '/dashboard';
  static const profile     = '/profile';
}

// ─── Crisis contacts ──────────────────────────────────────────────────────────
class CrisisContacts {
  static const List<Map<String, String>> contacts = [
    {
      'name': 'Emergency Services',
      'number': '911',
      'desc': 'Immediate danger',
      'type': 'call',
    },
    {
      'name': 'Suicide & Crisis Lifeline',
      'number': '988',
      'desc': 'Call or text 988',
      'type': 'call',
    },
    {
      'name': 'Crisis Text Line',
      'number': '741741',
      'desc': 'Text HOME to 741741',
      'type': 'text',
    },
    {
      'name': 'NAMI Helpline',
      'number': '18009506264',
      'desc': 'Mental health support',
      'type': 'call',
    },
  ];
}
