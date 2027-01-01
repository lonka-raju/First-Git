import 'package:dpdp_compliance/models.dart';
import 'package:dpdp_compliance/theme.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('slugify', () {
    test('turns a business name into a URL slug', () {
      expect(slugify('Bright Smiles Dental'), 'bright-smiles-dental');
    });

    test('falls back when the name has no letters or digits', () {
      expect(slugify('@@@'), 'business');
    });
  });

  group('fillNotice', () {
    late Business clinic;

    setUp(() {
      clinic = Business(
        id: 'biz-1',
        slug: 'city-clinic',
        name: 'City Clinic',
        type: 'Clinic',
        website: 'https://city.example',
        contactName: 'Asha Rao',
        contactEmail: 'asha@city.example',
        contactPhone: '99999 00000',
        purposes: const ['Keep records', 'Send reminders'],
        dataCollected: 'Name and phone.',
      );
    });

    test('fills the English notice with business details', () {
      final text = fillNotice(business: clinic, version: 2, language: 'en');
      expect(text, contains('Privacy notice for City Clinic'));
      expect(text, contains('Keep records'));
      expect(text, contains('This notice is version 2'));
      expect(text, contains('This is not legal advice.'));
    });

    test('fills the Hindi notice with business details', () {
      final text = fillNotice(business: clinic, version: 1, language: 'hi');
      expect(text, contains('City Clinic की गोपनीयता सूचना'));
      expect(text, contains('Keep records'));
      expect(text, contains('यह कानूनी सलाह नहीं है।'));
    });
  });

  group('Business notice helpers', () {
    test('publishedNotice returns the latest published version', () {
      final biz = Business(id: 'b', slug: 'b', name: 'B');
      biz.notices.addAll([
        NoticeVersion(
          version: 1,
          createdAt: DateTime(2026, 1, 1),
          english: 'v1',
          hindi: 'v1-hi',
          published: true,
        ),
        NoticeVersion(
          version: 2,
          createdAt: DateTime(2026, 2, 1),
          english: 'v2',
          hindi: 'v2-hi',
          published: false,
        ),
      ]);
      expect(biz.currentNotice?.version, 2);
      expect(biz.publishedNotice?.version, 1);
    });

    test('breachPlanPresent is true only when every checklist item is done', () {
      final biz = Business(id: 'b', slug: 'b', name: 'B');
      expect(biz.breachChecklist, hasLength(6));
      expect(biz.breachPlanPresent, isFalse);
      for (final item in biz.breachChecklist) {
        item.done = true;
      }
      expect(biz.breachDoneCount, 6);
      expect(biz.breachPlanPresent, isTrue);
    });
  });

  group('JSON round trip', () {
    test('UserAccount survives toJson and fromJson', () {
      final user = UserAccount(
        id: 'u1',
        email: 'owner@clinic.in',
        password: 'secret1',
        role: 'owner',
        businessId: 'biz-1',
      );
      final copy = UserAccount.fromJson(user.toJson());
      expect(copy.email, user.email);
      expect(copy.role, 'owner');
    });

    test('DataRequest stays open until status is closed', () {
      final req = DataRequest(
        id: 'r1',
        businessId: 'biz-1',
        reference: 'DR-1001',
        type: 'delete',
        source: 'public form',
        person: 'Meera',
        contact: 'meera@example.com',
        details: 'Delete history',
        status: 'working',
        createdAt: DateTime(2026, 1, 1),
        dueAt: DateTime(2026, 1, 31),
      );
      expect(req.isOpen, isTrue);
      final copy = DataRequest.fromJson(req.toJson());
      expect(copy.reference, 'DR-1001');
      copy.status = 'closed';
      expect(copy.isOpen, isFalse);
    });
  });

  group('labels', () {
    test('actionLabel maps vault actions to readable text', () {
      expect(actionLabel('accept'), 'Accepted');
      expect(actionLabel('reject'), 'Rejected');
      expect(actionLabel('choose'), 'Chose purposes');
      expect(actionLabel('withdraw'), 'Withdrew');
    });

    test('formatWhen writes a sortable local timestamp', () {
      final stamp = formatWhen(DateTime(2027, 1, 2, 9, 5));
      expect(stamp, contains('2027-01-02'));
      expect(stamp, contains('09:05'));
    });
  });
}
