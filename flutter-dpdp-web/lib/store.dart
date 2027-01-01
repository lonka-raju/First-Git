import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'js_bridge.dart';
import 'models.dart';

class AppStore extends ChangeNotifier {
  AppStore();

  static const _prefsKey = 'dpdp_compliance_state_v1';
  static const demoOwnerEmail = 'nisha@brightsmiles.clinic';
  static const demoStaffEmail = 'reception@brightsmiles.clinic';
  static const demoPassword = 'demo1234';
  static const requestDueDays = 30;

  final _rng = Random();
  SharedPreferences? _prefs;
  bool ready = false;

  List<UserAccount> users = [];
  List<Business> businesses = [];
  List<ConsentRecord> consents = [];
  List<DataRequest> requests = [];
  List<String> marketingEmails = [];
  String? sessionUserId;

  UserAccount? get currentUser {
    if (sessionUserId == null) return null;
    for (final u in users) {
      if (u.id == sessionUserId) return u;
    }
    return null;
  }

  Business? get currentBusiness {
    final user = currentUser;
    if (user == null) return null;
    return businessById(user.businessId);
  }

  Business? businessById(String id) {
    for (final b in businesses) {
      if (b.id == id) return b;
    }
    return null;
  }

  Business? businessBySlug(String slug) {
    for (final b in businesses) {
      if (b.slug == slug) return b;
    }
    return null;
  }

  List<ConsentRecord> consentsFor(String businessId) {
    final list = consents.where((c) => c.businessId == businessId).toList();
    list.sort((a, b) => b.at.compareTo(a.at));
    return list;
  }

  List<DataRequest> requestsFor(String businessId) {
    final list = requests.where((r) => r.businessId == businessId).toList();
    list.sort((a, b) => a.dueAt.compareTo(b.dueAt));
    return list;
  }

  DataRequest? requestById(String id) {
    for (final r in requests) {
      if (r.id == id) return r;
    }
    return null;
  }

  bool widgetDetected(Business business) {
    final stamp = readLocal('dpdp_detected_${business.slug}');
    return stamp != null && stamp.isNotEmpty;
  }

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final raw = _prefs!.getString(_prefsKey);
    if (raw == null || raw.isEmpty) {
      _seed();
    } else {
      try {
        _fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        _seed();
      }
    }
    if (businesses.every((b) => b.slug != 'bright-smiles-dental')) {
      _seedClinicOnly();
    }
    importWidgetEvents();
    await _persist();
    ready = true;
    notifyListeners();
  }

  Future<void> resetDemo() async {
    users.removeWhere((u) =>
        u.email == demoOwnerEmail || u.email == demoStaffEmail);
    businesses.removeWhere((b) => b.slug == 'bright-smiles-dental');
    consents.removeWhere((c) => c.businessId == 'biz-bright-smiles');
    requests.removeWhere((r) => r.businessId == 'biz-bright-smiles');
    _seedClinicOnly();
    await _persist();
    notifyListeners();
  }

  Future<String?> signUp({
    required String email,
    required String password,
    required String businessName,
  }) async {
    final cleanEmail = email.trim().toLowerCase();
    if (cleanEmail.isEmpty || !cleanEmail.contains('@')) {
      return 'Enter a valid email.';
    }
    if (password.length < 6) return 'Use a password of at least 6 characters.';
    if (businessName.trim().isEmpty) return 'Enter the business name.';
    if (users.any((u) => u.email == cleanEmail)) {
      return 'That email already has an account. Log in instead.';
    }
    final businessId = _id('biz');
    var slug = slugify(businessName);
    var n = 2;
    while (businesses.any((b) => b.slug == slug)) {
      slug = '${slugify(businessName)}-$n';
      n++;
    }
    final business = Business(
      id: businessId,
      slug: slug,
      name: businessName.trim(),
      contactEmail: cleanEmail,
      notificationEmail: cleanEmail,
    );
    final user = UserAccount(
      id: _id('usr'),
      email: cleanEmail,
      password: password,
      role: 'owner',
      businessId: businessId,
    );
    businesses.add(business);
    users.add(user);
    sessionUserId = user.id;
    await _persist();
    notifyListeners();
    return null;
  }

  Future<String?> logIn(String email, String password) async {
    final cleanEmail = email.trim().toLowerCase();
    UserAccount? match;
    for (final u in users) {
      if (u.email == cleanEmail && u.password == password) match = u;
    }
    if (match == null) return 'Email or password is wrong.';
    sessionUserId = match.id;
    importWidgetEvents();
    await _persist();
    notifyListeners();
    return null;
  }

  Future<void> logOut() async {
    sessionUserId = null;
    await _persist();
    notifyListeners();
  }

  Future<void> captureMarketingEmail(String email) async {
    final clean = email.trim().toLowerCase();
    if (clean.contains('@') && !marketingEmails.contains(clean)) {
      marketingEmails.add(clean);
      await _persist();
      notifyListeners();
    }
  }

  Future<void> saveOnboarding({
    required String type,
    required String website,
    required String contactName,
    required String contactEmail,
    required String contactPhone,
    required List<String> languages,
    required List<String> purposes,
    required String dataCollected,
  }) async {
    final b = currentBusiness;
    if (b == null) return;
    b.type = type;
    b.website = website;
    b.contactName = contactName;
    b.contactEmail = contactEmail;
    b.contactPhone = contactPhone;
    b.languages = languages;
    b.purposes = purposes;
    b.dataCollected = dataCollected;
    if (b.notificationEmail.isEmpty) b.notificationEmail = contactEmail;
    _ensureDraftNotice(b);
    await _persist();
    notifyListeners();
  }

  Future<void> publishNotice() async {
    final b = currentBusiness;
    if (b == null) return;
    _ensureDraftNotice(b);
    final current = b.currentNotice!;
    current.english = fillNotice(business: b, version: current.version, language: 'en');
    current.hindi = fillNotice(business: b, version: current.version, language: 'hi');
    current.published = true;
    current.publishedAt = DateTime.now();
    b.noticePublished = true;
    await _persist();
    notifyListeners();
  }

  Future<void> saveNoticeDraft({required String english, required String hindi}) async {
    final b = currentBusiness;
    if (b == null) return;
    _ensureDraftNotice(b);
    final current = b.currentNotice!;
    if (current.published) {
      b.notices.add(NoticeVersion(
        version: current.version + 1,
        createdAt: DateTime.now(),
        english: english,
        hindi: hindi,
        published: false,
      ));
    } else {
      current.english = english;
      current.hindi = hindi;
    }
    await _persist();
    notifyListeners();
  }

  Future<void> markWidgetCopied() async {
    final b = currentBusiness;
    if (b == null) return;
    b.widgetCopied = true;
    await _persist();
    notifyListeners();
  }

  Future<void> finishOnboarding() async {
    final b = currentBusiness;
    if (b == null) return;
    b.onboarded = true;
    _publishWidgetConfig(b);
    await _persist();
    notifyListeners();
  }

  Future<void> addConsent({
    required String businessId,
    required String person,
    required String contact,
    required String action,
    required List<String> purposes,
    String source = 'dashboard',
  }) async {
    final b = businessById(businessId);
    consents.add(ConsentRecord(
      id: _id('cns'),
      businessId: businessId,
      person: person,
      contact: contact,
      at: DateTime.now(),
      purposes: purposes,
      action: action,
      noticeVersion: b?.publishedNotice?.version ?? b?.currentNotice?.version ?? 1,
      source: source,
    ));
    await _persist();
    notifyListeners();
  }

  Future<DataRequest> addRequest({
    required String businessId,
    required String type,
    required String source,
    required String person,
    required String contact,
    required String details,
  }) async {
    final now = DateTime.now();
    final req = DataRequest(
      id: _id('req'),
      businessId: businessId,
      reference: _reference(),
      type: type,
      source: source,
      person: person,
      contact: contact,
      details: details,
      status: 'open',
      createdAt: now,
      dueAt: now.add(const Duration(days: requestDueDays)),
    );
    requests.add(req);
    queueReminder(req);
    await _persist();
    notifyListeners();
    return req;
  }

  Future<void> updateRequest(DataRequest req) async {
    await _persist();
    notifyListeners();
  }

  Future<void> closeRequest(DataRequest req, String actionTaken) async {
    req.actionTaken = actionTaken;
    req.status = 'closed';
    req.closedAt = DateTime.now();
    await _persist();
    notifyListeners();
  }

  void queueReminder(DataRequest req) {
    final b = businessById(req.businessId);
    final email = b?.notificationEmail ?? '';
    final line =
        '${DateTime.now().toIso8601String()} · Reminder recorded for $email about ${req.reference} (stored locally; this demo does not send email).';
    if (!req.reminders.contains(line)) req.reminders.add(line);
  }

  Future<void> tickChecklist(ChecklistItem item, {String note = ''}) async {
    item.done = !item.done;
    item.doneAt = item.done ? DateTime.now() : null;
    if (note.isNotEmpty) item.note = note;
    await _persist();
    notifyListeners();
  }

  Future<void> saveChecklistNote(ChecklistItem item, String note) async {
    item.note = note;
    await _persist();
    notifyListeners();
  }

  Future<Incident> openIncident({
    required String whatLeaked,
    required DateTime foundAt,
    required int peopleAffected,
    required String informed,
  }) async {
    final b = currentBusiness!;
    final incident = Incident(
      id: _id('inc'),
      whatLeaked: whatLeaked,
      foundAt: foundAt,
      peopleAffected: peopleAffected,
      informed: informed,
      openedAt: DateTime.now(),
      steps: defaultIncidentSteps(),
    );
    b.incidents.insert(0, incident);
    await _persist();
    notifyListeners();
    return incident;
  }

  Future<void> tickIncidentStep(Incident incident, IncidentStep step) async {
    step.done = !step.done;
    step.doneAt = step.done ? DateTime.now() : null;
    incident.closed = incident.steps.every((s) => s.done);
    await _persist();
    notifyListeners();
  }

  Future<ReportRecord> saveReport({required int score, required String summary}) async {
    final b = currentBusiness!;
    final rec = ReportRecord(
      id: _id('rpt'),
      createdAt: DateTime.now(),
      score: score,
      summary: summary,
    );
    b.reports.insert(0, rec);
    await _persist();
    notifyListeners();
    return rec;
  }

  Future<void> saveSettings({
    required String name,
    required String website,
    required String contactName,
    required String contactEmail,
    required String contactPhone,
    required String notificationEmail,
  }) async {
    final b = currentBusiness;
    if (b == null) return;
    b.name = name;
    b.website = website;
    b.contactName = contactName;
    b.contactEmail = contactEmail;
    b.contactPhone = contactPhone;
    b.notificationEmail = notificationEmail;
    _publishWidgetConfig(b);
    await _persist();
    notifyListeners();
  }

  Future<String?> addStaff(String email, String password) async {
    final b = currentBusiness;
    final user = currentUser;
    if (b == null || user == null) return 'Not signed in.';
    if (user.role != 'owner') return 'Only the owner can add staff.';
    final clean = email.trim().toLowerCase();
    if (!clean.contains('@')) return 'Enter a staff email.';
    if (password.length < 6) return 'Use a password of at least 6 characters.';
    if (users.any((u) => u.email == clean)) return 'That email is already used.';
    users.add(UserAccount(
      id: _id('usr'),
      email: clean,
      password: password,
      role: 'staff',
      businessId: b.id,
    ));
    await _persist();
    notifyListeners();
    return null;
  }

  void importWidgetEvents() {
    for (final b in businesses) {
      final raw = readLocal('dpdp_events_${b.slug}');
      if (raw == null || raw.isEmpty) continue;
      try {
        final list = jsonDecode(raw) as List;
        for (final item in list) {
          final map = Map<String, dynamic>.from(item as Map);
          final id = map['id'] as String? ?? '';
          if (id.isEmpty || consents.any((c) => c.id == id)) continue;
          consents.add(ConsentRecord(
            id: id,
            businessId: b.id,
            person: map['person'] as String? ?? 'Website visitor',
            contact: map['contact'] as String? ?? '',
            at: DateTime.tryParse(map['at'] as String? ?? '') ?? DateTime.now(),
            purposes: (map['purposes'] as List?)?.cast<String>() ?? const [],
            action: map['action'] as String? ?? 'accept',
            noticeVersion: map['noticeVersion'] as int? ??
                b.publishedNotice?.version ??
                1,
            source: 'widget',
          ));
        }
      } catch (_) {}
      _publishWidgetConfig(b);
    }
  }

  String snippetFor(Business business) {
    final origin = originBase();
    final notice = business.publishedNotice?.version ?? 1;
    final purposes = business.purposes.join('|');
    final langs = business.languages.join(',');
    return '''<script src="$origin/consent.js" data-business="${business.slug}" data-notice="$notice" data-purposes="$purposes" data-lang="$langs" data-notice-url="$origin/#/p/${business.slug}/notice" data-request-url="$origin/#/p/${business.slug}/request" data-withdraw-url="$origin/#/p/${business.slug}/withdraw" async></script>''';
  }

  int scoreFor(Business b) {
    var score = 0;
    if (b.noticePublished) score += 20;
    if (b.widgetCopied || widgetDetected(b)) score += 20;
    if (consentsFor(b.id).isNotEmpty) score += 20;
    final open = requestsFor(b.id).where((r) => r.isOpen).toList();
    final overdue = open.where((r) => r.dueAt.isBefore(DateTime.now()));
    if (requestsFor(b.id).isNotEmpty && overdue.isEmpty) {
      score += 20;
    } else if (requestsFor(b.id).isEmpty) {
      score += 10;
    }
    if (b.breachDoneCount > 0) score += 10;
    if (b.breachPlanPresent) score += 10;
    return score.clamp(0, 100);
  }

  String vaultCsv(Business b) {
    final buf = StringBuffer(
      'person,contact,time,purposes,action,notice_version,source\n',
    );
    for (final c in consentsFor(b.id)) {
      buf.writeln(
        '"${c.person}","${c.contact}","${c.at.toIso8601String()}","${c.purposes.join('; ')}","${c.action}",${c.noticeVersion},"${c.source}"',
      );
    }
    return buf.toString();
  }

  void _ensureDraftNotice(Business b) {
    if (b.notices.isEmpty) {
      b.notices.add(NoticeVersion(
        version: 1,
        createdAt: DateTime.now(),
        english: fillNotice(business: b, version: 1, language: 'en'),
        hindi: fillNotice(business: b, version: 1, language: 'hi'),
        published: false,
      ));
    } else {
      final current = b.currentNotice!;
      if (!current.published) {
        current.english =
            fillNotice(business: b, version: current.version, language: 'en');
        current.hindi =
            fillNotice(business: b, version: current.version, language: 'hi');
      }
    }
  }

  void _publishWidgetConfig(Business b) {
    writeLocal(
      'dpdp_config_${b.slug}',
      jsonEncode({
        'name': b.name,
        'purposes': b.purposes,
        'languages': b.languages,
        'noticeVersion': b.publishedNotice?.version ?? 1,
        'noticeUrl': '${originBase()}/#/p/${b.slug}/notice',
        'requestUrl': '${originBase()}/#/p/${b.slug}/request',
        'withdrawUrl': '${originBase()}/#/p/${b.slug}/withdraw',
      }),
    );
  }

  Future<void> _persist() async {
    await _prefs?.setString(_prefsKey, jsonEncode(_toJson()));
  }

  Map<String, dynamic> _toJson() => {
        'users': users.map((u) => u.toJson()).toList(),
        'businesses': businesses.map((b) => b.toJson()).toList(),
        'consents': consents.map((c) => c.toJson()).toList(),
        'requests': requests.map((r) => r.toJson()).toList(),
        'marketingEmails': marketingEmails,
        'sessionUserId': sessionUserId,
      };

  void _fromJson(Map<String, dynamic> j) {
    users = (j['users'] as List? ?? [])
        .map((e) => UserAccount.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    businesses = (j['businesses'] as List? ?? [])
        .map((e) => Business.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    consents = (j['consents'] as List? ?? [])
        .map((e) => ConsentRecord.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    requests = (j['requests'] as List? ?? [])
        .map((e) => DataRequest.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    marketingEmails = (j['marketingEmails'] as List?)?.cast<String>() ?? [];
    sessionUserId = j['sessionUserId'] as String?;
  }

  void _seed() {
    users = [];
    businesses = [];
    consents = [];
    requests = [];
    marketingEmails = [];
    sessionUserId = null;
    _seedClinicOnly();
  }

  void _seedClinicOnly() {
    if (businesses.any((b) => b.slug == 'bright-smiles-dental')) return;
    final now = DateTime.now();
    final clinic = Business(
      id: 'biz-bright-smiles',
      slug: 'bright-smiles-dental',
      name: 'Bright Smiles Dental',
      type: 'Dental clinic · 3 branches',
      website: 'https://brightsmiles.example',
      contactName: 'Dr Nisha Rao',
      contactEmail: demoOwnerEmail,
      contactPhone: '98765 41020',
      notificationEmail: demoOwnerEmail,
      languages: ['en', 'hi'],
      purposes: const [
        'Keep treatment records',
        'Send appointment reminders',
        'Send bills and receipts',
      ],
      dataCollected:
          'Patient name, phone, email, appointment history, and treatment notes. Records stay in the clinic software. This app keeps consent, requests, and the leak plan.',
      onboarded: true,
      noticePublished: true,
      widgetCopied: true,
      plan: 'direct',
    );
    clinic.notices.addAll([
      NoticeVersion(
        version: 1,
        createdAt: now.subtract(const Duration(days: 40)),
        english: fillNotice(business: clinic, version: 1, language: 'en'),
        hindi: fillNotice(business: clinic, version: 1, language: 'hi'),
        published: true,
        publishedAt: now.subtract(const Duration(days: 40)),
      ),
      NoticeVersion(
        version: 2,
        createdAt: now.subtract(const Duration(days: 6)),
        english: fillNotice(business: clinic, version: 2, language: 'en'),
        hindi: fillNotice(business: clinic, version: 2, language: 'hi'),
        published: true,
        publishedAt: now.subtract(const Duration(days: 6)),
      ),
    ]);
    clinic.breachChecklist[0]
      ..done = true
      ..doneAt = now.subtract(const Duration(days: 5))
      ..note = 'Dr Nisha Rao is responsible.';
    clinic.breachChecklist[1]
      ..done = true
      ..doneAt = now.subtract(const Duration(days: 5))
      ..note = 'Clinic software, WhatsApp, email inbox, and branch backups.';
    clinic.reports.add(ReportRecord(
      id: 'rpt-seed-1',
      createdAt: now.subtract(const Duration(days: 12)),
      score: 70,
      summary: 'Notice published. Vault in use. Breach plan started.',
    ));
    businesses.add(clinic);
    users.addAll([
      UserAccount(
        id: 'usr-nisha',
        email: demoOwnerEmail,
        password: demoPassword,
        role: 'owner',
        businessId: clinic.id,
      ),
      UserAccount(
        id: 'usr-reception',
        email: demoStaffEmail,
        password: demoPassword,
        role: 'staff',
        businessId: clinic.id,
      ),
    ]);
    consents.addAll([
      ConsentRecord(
        id: 'cns-1',
        businessId: clinic.id,
        person: 'Asha Mehta',
        contact: 'asha.mehta@example.com',
        at: now.subtract(const Duration(days: 4, hours: 2)),
        purposes: clinic.purposes,
        action: 'accept',
        noticeVersion: 2,
        source: 'widget',
      ),
      ConsentRecord(
        id: 'cns-2',
        businessId: clinic.id,
        person: 'Rohit Sen',
        contact: '98111 22009',
        at: now.subtract(const Duration(days: 3)),
        purposes: const ['Send appointment reminders'],
        action: 'choose',
        noticeVersion: 2,
        source: 'widget',
      ),
      ConsentRecord(
        id: 'cns-3',
        businessId: clinic.id,
        person: 'Farah Khan',
        contact: 'farah.khan@example.com',
        at: now.subtract(const Duration(days: 2)),
        purposes: const [],
        action: 'reject',
        noticeVersion: 2,
        source: 'widget',
      ),
      ConsentRecord(
        id: 'cns-4',
        businessId: clinic.id,
        person: 'Asha Mehta',
        contact: 'asha.mehta@example.com',
        at: now.subtract(const Duration(hours: 20)),
        purposes: clinic.purposes,
        action: 'withdraw',
        noticeVersion: 2,
        source: 'notice',
      ),
      ConsentRecord(
        id: 'cns-5',
        businessId: clinic.id,
        person: 'Vikram Iyer',
        contact: 'vikram.iyer@example.com',
        at: now.subtract(const Duration(hours: 3)),
        purposes: clinic.purposes,
        action: 'accept',
        noticeVersion: 2,
        source: 'reception',
      ),
    ]);
    requests.addAll([
      DataRequest(
        id: 'req-1',
        businessId: clinic.id,
        reference: 'DR-1042',
        type: 'delete',
        source: 'public form',
        person: 'Meera Joshi',
        contact: 'meera.joshi@example.com',
        details: 'Please delete my appointment history from last year.',
        status: 'open',
        createdAt: now.subtract(const Duration(days: 2)),
        dueAt: now.add(const Duration(days: 28)),
        reminders: [
          '${now.subtract(const Duration(days: 2)).toIso8601String()} · Reminder recorded for $demoOwnerEmail about DR-1042 (stored locally; this demo does not send email).',
        ],
      ),
      DataRequest(
        id: 'req-2',
        businessId: clinic.id,
        reference: 'DR-1038',
        type: 'correct',
        source: 'reception · phone',
        person: 'Kabir Shah',
        contact: '99000 11882',
        details: 'Correct the phone number on the patient file.',
        status: 'closed',
        createdAt: now.subtract(const Duration(days: 18)),
        dueAt: now.subtract(const Duration(days: 0)).add(const Duration(days: 12)),
        identityChecked: true,
        identityNote: 'Called back on the number already on file.',
        actionTaken: 'Updated the phone number in clinic software.',
        closedAt: now.subtract(const Duration(days: 16)),
      ),
    ]);
    _publishWidgetConfig(clinic);
  }

  String _id(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}-${_rng.nextInt(999)}';

  String _reference() => 'DR-${1000 + _rng.nextInt(9000)}';
}
