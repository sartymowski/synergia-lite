import 'dart:convert';

/// Fikcyjne dane trybu DEMO. Wszystkie osoby, oceny, lekcje, wiadomości
/// i usprawiedliwienia są zmyślone — nie pochodzą z żadnego konta Librusa.
/// Kształt odpowiedzi odpowiada prawdziwemu API (te same parsery co w
/// aplikacji), daty liczone względem [now], żeby dane wyglądały aktualnie.
class DemoData {
  DemoData(DateTime now) : now = DateTime(now.year, now.month, now.day);

  final DateTime now;

  static const accountId = 'DEMO-KONTO';
  static const studentFirstName = 'Zosia';

  static const _teachers = {
    31: ('Ewa', 'Przykładowa'),
    32: ('Jan', 'Testowy'),
    33: ('Piotr', 'Fikcyjny'),
    34: ('Anna', 'Zmyślona'),
    35: ('Maria', 'Próbna'),
    36: ('Adam', 'Wzorcowy'),
  };

  /// Przedmiot → nauczyciel.
  static const _subjects = {
    11: ('Matematyka', 'mat', 31),
    12: ('Biologia', 'bio', 32),
    13: ('Język angielski', 'ang', 33),
    14: ('Język polski', 'pol', 34),
    15: ('Chemia', 'chem', 35),
    16: ('Historia', 'hist', 36),
  };

  static const _categories = [
    {'Id': 21, 'Name': 'Sprawdzian', 'Weight': 3, 'CountToTheAverage': true},
    {'Id': 22, 'Name': 'Kartkówka', 'Weight': 2, 'CountToTheAverage': true},
    {
      'Id': 23,
      'Name': 'Odpowiedź ustna',
      'Weight': 1,
      'CountToTheAverage': true,
    },
    {'Id': 24, 'Name': 'Aktywność', 'CountToTheAverage': false},
    {'Id': 25, 'Name': 'Praca domowa', 'Weight': 1, 'CountToTheAverage': true},
  ];

  String _date(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';
  String _dateTime(DateTime d) =>
      '${_date(d)} ${_two(d.hour)}:${_two(d.minute)}:00';
  static String _two(int v) => v.toString().padLeft(2, '0');

  DateTime _daysAgo(int days, {int hour = 10, int minute = 0}) => now
      .subtract(Duration(days: days))
      .add(Duration(hours: hour, minutes: minute));

  // --- Synergia gateway ----------------------------------------------------

  Map<String, Object?> me() => {
    'Me': {
      'Account': {'FirstName': 'Rodzic', 'IsPremium': false},
      'User': {'FirstName': studentFirstName},
    },
  };

  Map<String, Object?> grades() {
    // (przedmiot, ocena, kategoria, dni temu)
    const raw = [
      (11, '5', 21, 3),
      (11, '4+', 22, 10),
      (11, '5-', 23, 17),
      (11, '+', 24, 20),
      (12, '4', 21, 6),
      (12, '5', 25, 13),
      (13, '6', 22, 2),
      (13, '5', 23, 9),
      (13, '4', 21, 24),
      (14, '3+', 21, 5),
      (14, '4', 25, 12),
      (14, '5', 23, 19),
      (15, '4-', 22, 8),
      (15, '3', 21, 22),
      (16, '5', 23, 4),
      (16, '4+', 21, 15),
    ];
    var id = 5000;
    return {
      'Grades': [
        for (final (subject, grade, category, days) in raw)
          {
            'Id': id++,
            'Subject': {'Id': subject},
            'Category': {'Id': category},
            'AddedBy': {'Id': _subjects[subject]!.$3},
            'Grade': grade,
            'Date': _date(_daysAgo(days)),
            'AddDate': _dateTime(_daysAgo(days, hour: 12, minute: 15)),
            'Semester': 1,
            'IsConstituent': true,
          },
      ],
    };
  }

  Map<String, Object?> categories(Set<int> ids) => {
    'Categories': [
      for (final c in _categories)
        if (ids.isEmpty || ids.contains(c['Id'])) c,
    ],
  };

  Map<String, Object?> subjects(Set<int> ids) => {
    'Subjects': [
      for (final MapEntry(key: id, value: (name, short, _))
          in _subjects.entries)
        if (ids.isEmpty || ids.contains(id))
          {'Id': id, 'Name': name, 'Short': short},
    ],
  };

  Map<String, Object?> users(Set<int> ids) => {
    'Users': [
      for (final MapEntry(key: id, value: (first, last)) in _teachers.entries)
        if (ids.isEmpty || ids.contains(id))
          {'Id': id, 'FirstName': first, 'LastName': last},
    ],
  };

  static const _hours = [
    ('08:00', '08:45'),
    ('08:55', '09:40'),
    ('09:50', '10:35'),
    ('10:55', '11:40'),
    ('11:50', '12:35'),
    ('12:45', '13:30'),
  ];

  /// Plan dla dowolnego tygodnia: pon–pt, 5–6 lekcji; w środę zastępstwo,
  /// w czwartek odwołana lekcja.
  Map<String, Object?> timetable(DateTime monday) {
    const days = [
      [14, 11, 13, 12, 16],
      [11, 15, 14, 13, 12, 16],
      [13, 11, 16, 14, 15],
      [12, 14, 11, 13, 15, 16],
      [16, 13, 14, 11, 12],
    ];
    Map<String, Object?> lesson(int no, int subject, {bool canceled = false}) {
      final (name, short, teacherId) = _subjects[subject]!;
      final (first, last) = _teachers[teacherId]!;
      return {
        'LessonNo': '$no',
        'Subject': {'Id': '$subject', 'Name': name, 'Short': short},
        'Teacher': {'Id': '$teacherId', 'FirstName': first, 'LastName': last},
        'Classroom': {'Symbol': '${10 + subject}'},
        'HourFrom': _hours[no - 1].$1,
        'HourTo': _hours[no - 1].$2,
        'IsCanceled': canceled,
        'IsSubstitutionClass': false,
      };
    }

    final week = <String, Object?>{};
    for (var d = 0; d < 7; d++) {
      final day = monday.add(Duration(days: d));
      if (d >= days.length) {
        week[_date(day)] = <Object?>[];
        continue;
      }
      final slots = <Object?>[<Object?>[]];
      for (final (i, subject) in days[d].indexed) {
        final no = i + 1;
        if (d == 2 && no == 3) {
          final (first, last) = _teachers[35]!;
          slots.add([
            {
              ...lesson(no, 15),
              'IsSubstitutionClass': true,
              'OrgSubject': {'Id': '16', 'Name': 'Historia'},
              'OrgTeacher': {
                'Id': '36',
                'FirstName': 'Adam',
                'LastName': 'Wzorcowy',
              },
              'SubstitutionNote': 'Zastępstwo',
              'Teacher': {'Id': '35', 'FirstName': first, 'LastName': last},
            },
          ]);
        } else {
          slots.add([lesson(no, subject, canceled: d == 3 && no == 6)]);
        }
      }
      week[_date(day)] = slots;
    }
    return {'Timetable': week};
  }

  Map<String, Object?> justifications() => {
    'status': 'OK',
    'message': null,
    'data': [
      _excuse(
        3,
        status: 'send',
        posted: 1,
        from: 2,
        to: 2,
        reason: 'Wizyta kontrolna u lekarza (dane fikcyjne — tryb DEMO).',
        lessons: [1, 2, 3],
      ),
      _excuse(
        2,
        status: 'accept',
        posted: 15,
        from: 18,
        to: 16,
        reason: 'Przeziębienie (dane fikcyjne — tryb DEMO).',
      ),
      _excuse(
        1,
        status: 'accept',
        posted: 30,
        from: 31,
        to: 31,
        reason: 'Sprawy rodzinne (dane fikcyjne — tryb DEMO).',
        lessons: [5, 6],
      ),
    ],
  };

  Map<String, Object?> _excuse(
    int id, {
    required String status,
    required int posted,
    required int from,
    required int to,
    required String reason,
    List<int> lessons = const [],
  }) => {
    'id': id,
    'justificationStatus': status,
    'messageFromParent': reason,
    'postDate': _dateTime(_daysAgo(posted, hour: 19, minute: 30)),
    'dateFrom': _date(_daysAgo(from)),
    'dateTo': _date(_daysAgo(to)),
    'lessons': [
      for (final n in lessons) {'date': _date(_daysAgo(from)), 'number': n},
    ],
    'justifiedAbsences': lessons.isEmpty ? 5 : lessons.length,
    'attachment': false,
    'notifiedTeachers': [
      {'name': 'Ewa Przykładowa'},
    ],
  };

  // --- Wiadomości ----------------------------------------------------------

  static String _b64(String s) => base64.encode(utf8.encode(s));

  late final List<_DemoMessage> _inbox = [
    _DemoMessage(
      '9006',
      person: 'Ewa Przykładowa',
      topic: 'Wycieczka klasowa — zgody',
      body:
          '<p>Szanowni Państwo,</p><p>proszę o przekazanie podpisanych zgód na '
          'wycieczkę do piątku. Koszt i program podam na zebraniu.</p>'
          '<p>Pozdrawiam,<br>Ewa Przykładowa</p>',
      sent: _daysAgo(0, hour: 8, minute: 12),
      read: false,
    ),
    _DemoMessage(
      '9005',
      person: 'Jan Testowy',
      topic: 'Sprawdzian z biologii',
      body:
          '<p>Przypominam, że sprawdzian z działu „Komórka” odbędzie się w '
          'przyszły wtorek.</p>',
      sent: _daysAgo(1, hour: 15, minute: 40),
      read: false,
    ),
    _DemoMessage(
      '9004',
      person: 'Sekretariat Szkoły Przykładowej',
      topic: 'Zebranie z rodzicami',
      body:
          '<p>Zapraszamy na zebranie z rodzicami w czwartek o 17:30. '
          'Sale zostaną podane na tablicy w holu.</p>',
      sent: _daysAgo(3, hour: 11, minute: 5),
    ),
    _DemoMessage(
      '9003',
      person: 'Piotr Fikcyjny',
      topic: 'Konkurs językowy',
      body:
          '<p>Zachęcam do udziału w szkolnym konkursie językowym. '
          'Zgłoszenia przyjmuję do końca miesiąca.</p>',
      sent: _daysAgo(6, hour: 9, minute: 30),
    ),
    _DemoMessage(
      '9002',
      person: 'Anna Zmyślona',
      topic: 'Lektura na listopad',
      body:
          '<p>W listopadzie omawiamy lekturę — proszę o jej przeczytanie.</p>',
      sent: _daysAgo(9, hour: 13, minute: 0),
    ),
  ];

  late final List<_DemoMessage> _outbox = [
    _DemoMessage(
      '8002',
      person: 'Ewa Przykładowa',
      topic: 'Re: Wycieczka klasowa — zgody',
      body: '<p>Dziękuję, zgodę przekażę w czwartek.</p>',
      sent: _daysAgo(0, hour: 9, minute: 2),
    ),
    _DemoMessage(
      '8001',
      person: 'Jan Testowy',
      topic: 'Nieobecność',
      body: '<p>Dzień dobry, Zosia będzie nieobecna w piątek.</p>',
      sent: _daysAgo(8, hour: 18, minute: 45),
    ),
  ];

  List<_DemoMessage> _folder(String folder) =>
      folder == 'outbox' ? _outbox : _inbox;

  Map<String, Object?> messagesMe() => {
    'data': {'accountId': accountId},
  };

  Map<String, Object?> unread() => {
    'data': {'inbox': _inbox.where((m) => !m.read).length},
  };

  Map<String, Object?> page(String folder, int page, int limit) {
    final all = _folder(folder);
    final slice = all.skip((page - 1) * limit).take(limit);
    return {
      'data': [for (final m in slice) m.summary(folder == 'outbox', this)],
      'total': all.length,
    };
  }

  Map<String, Object?>? detail(String folder, String id) {
    final outbox = folder == 'outbox';
    for (final m in _folder(folder)) {
      if (m.id != id) continue;
      if (!outbox) m.read = true;
      return {'data': m.detail(outbox, this)};
    }
    return null;
  }

  Map<String, Object?> recipientTypes() => {
    'data': {
      'list': [
        {'id': 'tutors', 'name': 'Wychowawcy'},
        {'id': 'teachers', 'name': 'Nauczyciele'},
        {'id': 'secretary', 'name': 'Sekretariat'},
      ],
    },
  };

  Map<String, Object?> recipients(String type) => {
    'receivers': switch (type) {
      'tutors' => [
        {'accountId': 'D31', 'label': 'Przykładowa Ewa'},
      ],
      'secretary' => [
        {'accountId': 'D90', 'label': 'Sekretariat Szkoły Przykładowej'},
      ],
      _ => [
        for (final MapEntry(key: id, value: (first, last)) in _teachers.entries)
          {'accountId': 'D$id', 'label': '$last $first'},
      ],
    },
  };

  Map<String, Object?> teacherSubjects() => {
    'data': [
      for (final (name, _, teacher) in _subjects.values)
        {'teacherIdentifier': 'D$teacher', 'subject': name},
    ],
  };
}

class _DemoMessage {
  _DemoMessage(
    this.id, {
    required this.person,
    required this.topic,
    required this.body,
    required this.sent,
    this.read = true,
  });

  final String id;
  final String person;
  final String topic;
  final String body;
  final DateTime sent;
  bool read;

  String get _plain => body.replaceAll(RegExp(r'<[^>]+>'), ' ').trim();

  Map<String, Object?> summary(bool outbox, DemoData d) => {
    'messageId': id,
    if (outbox) 'receiverName': person else 'senderName': person,
    'topic': topic,
    'content': DemoData._b64(_plain),
    'sendDate': d._dateTime(sent),
    if (!outbox) 'readDate': read ? d._dateTime(sent) : null,
    'isAnyFileAttached': false,
  };

  Map<String, Object?> detail(bool outbox, DemoData d) => {
    'messageId': id,
    if (!outbox) ...{
      'senderId': 'D$id',
      'senderName': person,
      'senderGroup': 'Nauczyciele',
    },
    'topic': topic,
    'Message': DemoData._b64(
      '<Message><Content><![CDATA[$body]]></Content></Message>',
    ),
    'sendDate': d._dateTime(sent),
    'readDate': d._dateTime(sent),
    if (outbox)
      'receivers': [
        {'name': person, 'group': 'Nauczyciele'},
      ],
    'noReply': false,
  };
}
