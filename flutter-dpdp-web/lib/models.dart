class UserAccount {
  UserAccount({
    required this.id,
    required this.email,
    required this.password,
    required this.role,
    required this.businessId,
  });

  final String id;
  String email;
  String password;
  String role; // owner | staff
  String businessId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'password': password,
        'role': role,
        'businessId': businessId,
      };

  factory UserAccount.fromJson(Map<String, dynamic> j) => UserAccount(
        id: j['id'] as String,
        email: j['email'] as String,
        password: j['password'] as String,
        role: j['role'] as String,
        businessId: j['businessId'] as String,
      );
}

class NoticeVersion {
  NoticeVersion({
    required this.version,
    required this.createdAt,
    required this.english,
    required this.hindi,
    required this.published,
    this.publishedAt,
  });

  int version;
  DateTime createdAt;
  String english;
  String hindi;
  bool published;
  DateTime? publishedAt;

  Map<String, dynamic> toJson() => {
        'version': version,
        'createdAt': createdAt.toIso8601String(),
        'english': english,
        'hindi': hindi,
        'published': published,
        'publishedAt': publishedAt?.toIso8601String(),
      };

  factory NoticeVersion.fromJson(Map<String, dynamic> j) => NoticeVersion(
        version: j['version'] as int,
        createdAt: DateTime.parse(j['createdAt'] as String),
        english: j['english'] as String,
        hindi: j['hindi'] as String,
        published: j['published'] as bool? ?? false,
        publishedAt: j['publishedAt'] == null
            ? null
            : DateTime.parse(j['publishedAt'] as String),
      );
}

class ConsentRecord {
  ConsentRecord({
    required this.id,
    required this.businessId,
    required this.person,
    required this.contact,
    required this.at,
    required this.purposes,
    required this.action,
    required this.noticeVersion,
    required this.source,
  });

  final String id;
  final String businessId;
  String person;
  String contact;
  DateTime at;
  List<String> purposes;
  String action; // accept | reject | choose | withdraw
  int noticeVersion;
  String source;

  Map<String, dynamic> toJson() => {
        'id': id,
        'businessId': businessId,
        'person': person,
        'contact': contact,
        'at': at.toIso8601String(),
        'purposes': purposes,
        'action': action,
        'noticeVersion': noticeVersion,
        'source': source,
      };

  factory ConsentRecord.fromJson(Map<String, dynamic> j) => ConsentRecord(
        id: j['id'] as String,
        businessId: j['businessId'] as String,
        person: j['person'] as String? ?? '',
        contact: j['contact'] as String? ?? '',
        at: DateTime.parse(j['at'] as String),
        purposes: (j['purposes'] as List?)?.cast<String>() ?? const [],
        action: j['action'] as String,
        noticeVersion: j['noticeVersion'] as int,
        source: j['source'] as String? ?? 'widget',
      );
}

class DataRequest {
  DataRequest({
    required this.id,
    required this.businessId,
    required this.reference,
    required this.type,
    required this.source,
    required this.person,
    required this.contact,
    required this.details,
    required this.status,
    required this.createdAt,
    required this.dueAt,
    this.identityChecked = false,
    this.identityNote = '',
    this.actionTaken = '',
    this.closedAt,
    List<String>? reminders,
  }) : reminders = reminders ?? [];

  final String id;
  final String businessId;
  final String reference;
  String type; // delete | correct
  String source;
  String person;
  String contact;
  String details;
  String status; // open | identity | working | closed
  DateTime createdAt;
  DateTime dueAt;
  bool identityChecked;
  String identityNote;
  String actionTaken;
  DateTime? closedAt;
  List<String> reminders;

  bool get isOpen => status != 'closed';

  Map<String, dynamic> toJson() => {
        'id': id,
        'businessId': businessId,
        'reference': reference,
        'type': type,
        'source': source,
        'person': person,
        'contact': contact,
        'details': details,
        'status': status,
        'createdAt': createdAt.toIso8601String(),
        'dueAt': dueAt.toIso8601String(),
        'identityChecked': identityChecked,
        'identityNote': identityNote,
        'actionTaken': actionTaken,
        'closedAt': closedAt?.toIso8601String(),
        'reminders': reminders,
      };

  factory DataRequest.fromJson(Map<String, dynamic> j) => DataRequest(
        id: j['id'] as String,
        businessId: j['businessId'] as String,
        reference: j['reference'] as String,
        type: j['type'] as String,
        source: j['source'] as String,
        person: j['person'] as String? ?? '',
        contact: j['contact'] as String? ?? '',
        details: j['details'] as String? ?? '',
        status: j['status'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
        dueAt: DateTime.parse(j['dueAt'] as String),
        identityChecked: j['identityChecked'] as bool? ?? false,
        identityNote: j['identityNote'] as String? ?? '',
        actionTaken: j['actionTaken'] as String? ?? '',
        closedAt: j['closedAt'] == null
            ? null
            : DateTime.parse(j['closedAt'] as String),
        reminders: (j['reminders'] as List?)?.cast<String>() ?? [],
      );
}

class ChecklistItem {
  ChecklistItem({
    required this.id,
    required this.title,
    required this.hint,
    this.done = false,
    this.doneAt,
    this.note = '',
  });

  final String id;
  String title;
  String hint;
  bool done;
  DateTime? doneAt;
  String note;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'hint': hint,
        'done': done,
        'doneAt': doneAt?.toIso8601String(),
        'note': note,
      };

  factory ChecklistItem.fromJson(Map<String, dynamic> j) => ChecklistItem(
        id: j['id'] as String,
        title: j['title'] as String,
        hint: j['hint'] as String? ?? '',
        done: j['done'] as bool? ?? false,
        doneAt:
            j['doneAt'] == null ? null : DateTime.parse(j['doneAt'] as String),
        note: j['note'] as String? ?? '',
      );
}

class IncidentStep {
  IncidentStep({
    required this.id,
    required this.title,
    this.done = false,
    this.doneAt,
  });

  final String id;
  String title;
  bool done;
  DateTime? doneAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'done': done,
        'doneAt': doneAt?.toIso8601String(),
      };

  factory IncidentStep.fromJson(Map<String, dynamic> j) => IncidentStep(
        id: j['id'] as String,
        title: j['title'] as String,
        done: j['done'] as bool? ?? false,
        doneAt:
            j['doneAt'] == null ? null : DateTime.parse(j['doneAt'] as String),
      );
}

class Incident {
  Incident({
    required this.id,
    required this.whatLeaked,
    required this.foundAt,
    required this.peopleAffected,
    required this.informed,
    required this.openedAt,
    required this.steps,
    this.closed = false,
  });

  final String id;
  String whatLeaked;
  DateTime foundAt;
  int peopleAffected;
  String informed;
  DateTime openedAt;
  List<IncidentStep> steps;
  bool closed;

  Map<String, dynamic> toJson() => {
        'id': id,
        'whatLeaked': whatLeaked,
        'foundAt': foundAt.toIso8601String(),
        'peopleAffected': peopleAffected,
        'informed': informed,
        'openedAt': openedAt.toIso8601String(),
        'steps': steps.map((s) => s.toJson()).toList(),
        'closed': closed,
      };

  factory Incident.fromJson(Map<String, dynamic> j) => Incident(
        id: j['id'] as String,
        whatLeaked: j['whatLeaked'] as String? ?? '',
        foundAt: DateTime.parse(j['foundAt'] as String),
        peopleAffected: j['peopleAffected'] as int? ?? 0,
        informed: j['informed'] as String? ?? '',
        openedAt: DateTime.parse(j['openedAt'] as String),
        steps: (j['steps'] as List? ?? [])
            .map((e) => IncidentStep.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        closed: j['closed'] as bool? ?? false,
      );
}

class ReportRecord {
  ReportRecord({
    required this.id,
    required this.createdAt,
    required this.score,
    required this.summary,
  });

  final String id;
  DateTime createdAt;
  int score;
  String summary;

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'score': score,
        'summary': summary,
      };

  factory ReportRecord.fromJson(Map<String, dynamic> j) => ReportRecord(
        id: j['id'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
        score: j['score'] as int? ?? 0,
        summary: j['summary'] as String? ?? '',
      );
}

class Business {
  Business({
    required this.id,
    required this.slug,
    required this.name,
    this.type = '',
    this.website = '',
    this.contactName = '',
    this.contactEmail = '',
    this.contactPhone = '',
    this.notificationEmail = '',
    List<String>? languages,
    List<String>? purposes,
    this.dataCollected = '',
    this.onboarded = false,
    this.noticePublished = false,
    this.widgetCopied = false,
    this.plan = 'direct',
    List<NoticeVersion>? notices,
    List<ChecklistItem>? breachChecklist,
    List<Incident>? incidents,
    List<ReportRecord>? reports,
  })  : languages = languages ?? ['en', 'hi'],
        purposes = purposes ?? [],
        notices = notices ?? [],
        breachChecklist = breachChecklist ?? defaultChecklist(),
        incidents = incidents ?? [],
        reports = reports ?? [];

  final String id;
  String slug;
  String name;
  String type;
  String website;
  String contactName;
  String contactEmail;
  String contactPhone;
  String notificationEmail;
  List<String> languages;
  List<String> purposes;
  String dataCollected;
  bool onboarded;
  bool noticePublished;
  bool widgetCopied;
  String plan;
  List<NoticeVersion> notices;
  List<ChecklistItem> breachChecklist;
  List<Incident> incidents;
  List<ReportRecord> reports;

  NoticeVersion? get currentNotice {
    if (notices.isEmpty) return null;
    return notices.reduce((a, b) => a.version >= b.version ? a : b);
  }

  NoticeVersion? get publishedNotice {
    final published = notices.where((n) => n.published).toList();
    if (published.isEmpty) return null;
    published.sort((a, b) => b.version.compareTo(a.version));
    return published.first;
  }

  int get breachDoneCount => breachChecklist.where((c) => c.done).length;

  bool get breachPlanPresent =>
      breachChecklist.isNotEmpty && breachDoneCount == breachChecklist.length;

  Map<String, dynamic> toJson() => {
        'id': id,
        'slug': slug,
        'name': name,
        'type': type,
        'website': website,
        'contactName': contactName,
        'contactEmail': contactEmail,
        'contactPhone': contactPhone,
        'notificationEmail': notificationEmail,
        'languages': languages,
        'purposes': purposes,
        'dataCollected': dataCollected,
        'onboarded': onboarded,
        'noticePublished': noticePublished,
        'widgetCopied': widgetCopied,
        'plan': plan,
        'notices': notices.map((n) => n.toJson()).toList(),
        'breachChecklist': breachChecklist.map((c) => c.toJson()).toList(),
        'incidents': incidents.map((i) => i.toJson()).toList(),
        'reports': reports.map((r) => r.toJson()).toList(),
      };

  factory Business.fromJson(Map<String, dynamic> j) => Business(
        id: j['id'] as String,
        slug: j['slug'] as String,
        name: j['name'] as String,
        type: j['type'] as String? ?? '',
        website: j['website'] as String? ?? '',
        contactName: j['contactName'] as String? ?? '',
        contactEmail: j['contactEmail'] as String? ?? '',
        contactPhone: j['contactPhone'] as String? ?? '',
        notificationEmail: j['notificationEmail'] as String? ?? '',
        languages: (j['languages'] as List?)?.cast<String>() ?? ['en', 'hi'],
        purposes: (j['purposes'] as List?)?.cast<String>() ?? [],
        dataCollected: j['dataCollected'] as String? ?? '',
        onboarded: j['onboarded'] as bool? ?? false,
        noticePublished: j['noticePublished'] as bool? ?? false,
        widgetCopied: j['widgetCopied'] as bool? ?? false,
        plan: j['plan'] as String? ?? 'direct',
        notices: (j['notices'] as List? ?? [])
            .map((e) =>
                NoticeVersion.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        breachChecklist: (j['breachChecklist'] as List? ?? [])
            .map((e) =>
                ChecklistItem.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        incidents: (j['incidents'] as List? ?? [])
            .map((e) => Incident.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        reports: (j['reports'] as List? ?? [])
            .map((e) =>
                ReportRecord.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

List<ChecklistItem> defaultChecklist() => [
      ChecklistItem(
        id: 'who',
        title: 'Name who is responsible',
        hint: 'Write the person who leads if customer data leaks.',
      ),
      ChecklistItem(
        id: 'where',
        title: 'List where customer data lives',
        hint: 'Clinic software, WhatsApp, email, spreadsheets, backups.',
      ),
      ChecklistItem(
        id: 'call',
        title: 'Write whom to call',
        hint: 'Owner, IT helper, and any lawyer or CA you already use.',
      ),
      ChecklistItem(
        id: 'contain',
        title: 'Know how to contain access',
        hint: 'Change passwords, pause sharing, and stop the leak spreading.',
      ),
      ChecklistItem(
        id: 'people',
        title: 'Know how to tell affected people',
        hint: 'Keep a simple message ready. Exact legal clocks sit in the lawyer-reviewed template.',
      ),
      ChecklistItem(
        id: 'board',
        title: 'Know how to tell the authorities the law names',
        hint: 'The Data Protection Board accepts complaints. Follow the template for timing.',
      ),
    ];

List<IncidentStep> defaultIncidentSteps() => [
      IncidentStep(id: 'contain', title: 'Contain the leak'),
      IncidentStep(id: 'assess', title: 'Assess what leaked and how many people'),
      IncidentStep(id: 'inform-people', title: 'Inform the people affected'),
      IncidentStep(
        id: 'inform-auth',
        title: 'Inform the authorities the law names',
      ),
      IncidentStep(id: 'record', title: 'Record what was done and when'),
    ];

String slugify(String input) {
  final slug = input
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  return slug.isEmpty ? 'business' : slug;
}

String fillNotice({
  required Business business,
  required int version,
  required String language,
}) {
  final purposes = business.purposes.isEmpty
      ? (language == 'hi' ? 'अभी उद्देश्य नहीं लिखे गए।' : 'Purposes are not listed yet.')
      : business.purposes.map((p) => '• $p').join('\n');
  final data = business.dataCollected.trim().isEmpty
      ? (language == 'hi'
          ? 'नाम, फ़ोन नंबर, ईमेल, और सेवा से जुड़ा रिकॉर्ड।'
          : 'Name, phone number, email, and records tied to the service.')
      : business.dataCollected;
  final contact = [
    if (business.contactName.isNotEmpty) business.contactName,
    if (business.contactEmail.isNotEmpty) business.contactEmail,
    if (business.contactPhone.isNotEmpty) business.contactPhone,
  ].join(' · ');
  if (language == 'hi') {
    return '''
${business.name} की गोपनीयता सूचना

हम ${business.name} हैं। यह सूचना बताती है कि हम कौन-सा व्यक्तिगत डेटा लेते हैं, क्यों लेते हैं, और आप डेटा मिटाने या सुधारने के लिए कैसे कह सकते हैं।

हम कौन हैं
${business.type.isEmpty ? 'छोटा व्यवसाय' : business.type}
वेबसाइट: ${business.website.isEmpty ? '—' : business.website}
संपर्क: ${contact.isEmpty ? '—' : contact}

हम क्या लेते हैं
$data

हम इसका उपयोग क्यों करते हैं
$purposes

हम डेटा कितने समय रखते हैं
हम व्यक्तिगत डेटा केवल उसी काम के लिए रखते हैं जिसके लिए वह लिया गया, जब तक कानून लंबे समय तक रखने को न कहे।

आपकी पसंद
आप हमारी सहमति पट्टी पर स्वीकार, अस्वीकार, या उद्देश्य चुन सकते हैं। सहमति वापस लेना उतना ही आसान है जितना देना।

डेटा मिटाने या सुधारने के लिए कहें
सार्वजनिक फ़ॉर्म का उपयोग करें। हम अनुरोध का संदर्भ नंबर देते हैं और समय पर जवाब देते हैं।

यह सूचना संस्करण $version है। पुराने संस्करण रखे जाते हैं।
यह एक टेम्पलेट है जिसे इस व्यवसाय की जानकारी से भरा गया है। रोज़ के उपयोग के लिए वकील की ज़रूरत नहीं। यह कानूनी सलाह नहीं है।
''';
  }
  return '''
Privacy notice for ${business.name}

We are ${business.name}. This notice says what personal data we collect, why we use it, and how you can ask us to delete or correct it.

Who we are
${business.type.isEmpty ? 'Small business' : business.type}
Website: ${business.website.isEmpty ? '—' : business.website}
Contact: ${contact.isEmpty ? '—' : contact}

What we collect
$data

Why we use it
$purposes

How long we keep it
We keep personal data only as long as needed for the purpose, unless the law asks us to keep it longer.

Your choices
You can accept, reject, or choose purposes on our consent banner. You can withdraw consent as easily as you gave it.

Ask us to delete or correct data
Use the public request form. You get a reference number. We track the request until it is closed.

This notice is version $version. Older versions stay on file.
This is a template filled with this business’s details. Daily use of the app does not need a lawyer. This is not legal advice.
''';
}
