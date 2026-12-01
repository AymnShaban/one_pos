class PeriodPhrases {
  const PeriodPhrases._();

  static const today = {
    'today',
    'اليوم',
    'النهارده',
    'انهارده',
    'النهارده بس',
    "aujourd'hui",
    'aujourdhui',
    'aujourd hui',
  };
  static const yesterday = {
    'yesterday',
    'امبارح',
    'مبارح',
    'امس',
    'البارحه',
    'يوم امس',
    'hier',
  };
  static const dayBefore = {
    'the day before yesterday',
    'day before yesterday',
    'اول امبارح',
    'اول امس',
    'avant-hier',
    'avant hier',
  };
  static const thisWeek = {
    'this week',
    'الاسبوع ده',
    'الاسبوع دا',
    'الاسبوع دي',
    'هذا الاسبوع',
    'الاسبوع الحالي',
    'الاسبوع',
    'cette semaine',
  };
  static const lastWeek = {
    'last week',
    'previous week',
    'الاسبوع اللي فات',
    'الاسبوع الي فات',
    'الاسبوع الماضي',
    'الاسبوع السابق',
    'la semaine derniere',
    'semaine derniere',
  };
  static const thisMonth = {
    'this month',
    'الشهر ده',
    'الشهر دا',
    'هذا الشهر',
    'الشهر الحالي',
    'الشهر',
    'ce mois',
    'ce mois-ci',
    'ce mois ci',
  };
  static const lastMonth = {
    'last month',
    'previous month',
    'الشهر اللي فات',
    'الشهر الي فات',
    'الشهر الماضي',
    'الشهر السابق',
    'le mois dernier',
    'mois dernier',
  };
  static const thisYear = {
    'this year',
    'السنه دي',
    'السنه ده',
    'هذه السنه',
    'هذا العام',
    'العام الحالي',
    'السنه الحاليه',
    'السنه',
    'cette annee',
  };
  static const lastYear = {
    'last year',
    'previous year',
    'السنه اللي فاتت',
    'السنه اللي فات',
    'السنه الماضيه',
    'العام الماضي',
    'العام اللي فات',
    "l'annee derniere",
    'annee derniere',
  };

  static String normalize(String input) {
    final b = StringBuffer();
    for (final r in input.toLowerCase().runes) {
      if (r >= 0x0660 && r <= 0x0669) {
        b.writeCharCode(0x30 + r - 0x0660);
      } else if (r >= 0x06F0 && r <= 0x06F9) {
        b.writeCharCode(0x30 + r - 0x06F0);
      } else if ((r >= 0x064B && r <= 0x0652) || r == 0x0640) {
      } else if (r == 0x0623 || r == 0x0625 || r == 0x0622) {
        b.write('ا');
      } else if (r == 0x0629) {
        b.write('ه');
      } else if (r == 0x0649) {
        b.write('ي');
      } else {
        b.writeCharCode(r);
      }
    }
    var s = b.toString();
    const accents = {
      'é': 'e',
      'è': 'e',
      'ê': 'e',
      'ë': 'e',
      'à': 'a',
      'â': 'a',
      'ù': 'u',
      'û': 'u',
      'ô': 'o',
      'î': 'i',
      'ï': 'i',
      'ç': 'c',
      '’': "'",
    };
    accents.forEach((k, v) => s = s.replaceAll(k, v));
    s = s.replaceAll(RegExp(r'[?؟!.,،؛;:"«»()]'), ' ');
    s = s.replaceAll(RegExp(r'^\s*و(?=\S)'), '');
    s = s.replaceAll(RegExp(r'^\s*(and|et)\s+'), '');
    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }
}
