import 'package:dpdp_compliance/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('seeds the sample clinic with owner, staff, vault, and inbox', () async {
    final store = await loadedStore();
    final clinic = store.businessBySlug('bright-smiles-dental');

    expect(clinic, isNotNull);
    expect(clinic!.onboarded, isTrue);
    expect(clinic.noticePublished, isTrue);
    expect(clinic.publishedNotice?.version, 2);
    expect(store.users.map((u) => u.email), containsAll([
      AppStore.demoOwnerEmail,
      AppStore.demoStaffEmail,
    ]));
    expect(store.consentsFor(clinic.id), hasLength(5));
    expect(store.requestsFor(clinic.id), hasLength(2));
    expect(store.scoreFor(clinic), 90);
  });

  test('rejects bad signup details and duplicate emails', () async {
    final store = await loadedStore();

    expect(
      await store.signUp(email: 'bad', password: 'secret1', businessName: 'Clinic'),
      'Enter a valid email.',
    );
    expect(
      await store.signUp(email: 'owner@clinic.in', password: '123', businessName: 'Clinic'),
      'Use a password of at least 6 characters.',
    );
    expect(
      await store.signUp(email: 'owner@clinic.in', password: 'secret1', businessName: '  '),
      'Enter the business name.',
    );
    expect(
      await store.signUp(
        email: AppStore.demoOwnerEmail,
        password: 'secret1',
        businessName: 'Other clinic',
      ),
      'That email already has an account. Log in instead.',
    );
  });

  test('signs up a new business and sends the owner to onboarding', () async {
    final store = await loadedStore();
    final err = await store.signUp(
      email: 'Owner@CityClinic.in',
      password: 'secret1',
      businessName: 'City Clinic',
    );

    expect(err, isNull);
    expect(store.currentUser?.email, 'owner@cityclinic.in');
    expect(store.currentUser?.role, 'owner');
    expect(store.currentBusiness?.slug, 'city-clinic');
    expect(store.currentBusiness?.onboarded, isFalse);
  });

  test('logs in with the sample clinic and rejects a wrong password', () async {
    final store = await loadedStore();

    expect(await store.logIn(AppStore.demoOwnerEmail, 'wrong-pass'), 'Email or password is wrong.');
    expect(store.currentUser, isNull);

    expect(await store.logIn('  NISHA@brightsmiles.clinic  ', AppStore.demoPassword), isNull);
    expect(store.currentBusiness?.name, 'Bright Smiles Dental');

    await store.logOut();
    expect(store.currentUser, isNull);
  });

  test('only the owner can add a staff login', () async {
    final store = await loadedStore();
    await store.logIn(AppStore.demoStaffEmail, AppStore.demoPassword);
    expect(await store.addStaff('nurse@brightsmiles.clinic', 'secret1'), 'Only the owner can add staff.');

    await store.logIn(AppStore.demoOwnerEmail, AppStore.demoPassword);
    expect(await store.addStaff('nurse@brightsmiles.clinic', 'secret1'), isNull);
    expect(store.users.any((u) => u.email == 'nurse@brightsmiles.clinic' && u.role == 'staff'), isTrue);
  });

  test('adds a vault record and exports it in the auditor CSV', () async {
    final store = await loggedInClinicStore();
    final clinic = store.currentBusiness!;

    await store.addConsent(
      businessId: clinic.id,
      person: 'Leela Nair',
      contact: 'leela@example.com',
      action: 'accept',
      purposes: clinic.purposes,
      source: 'reception',
    );

    expect(store.consentsFor(clinic.id).first.person, 'Leela Nair');
    final csv = store.vaultCsv(clinic);
    expect(csv, contains('person,contact,time,purposes,action,notice_version,source'));
    expect(csv, contains('Leela Nair'));
    expect(csv, contains('reception'));
  });

  test('opens a public delete request with a 30-day due date', () async {
    final store = await loadedStore();
    final clinic = store.businessBySlug('bright-smiles-dental')!;
    final before = DateTime.now();

    final req = await store.addRequest(
      businessId: clinic.id,
      type: 'delete',
      source: 'public form',
      person: 'Kiran Das',
      contact: 'kiran@example.com',
      details: 'Delete old bills.',
    );

    expect(req.reference, startsWith('DR-'));
    expect(req.isOpen, isTrue);
    expect(req.dueAt.difference(before).inHours, greaterThanOrEqualTo(29 * 24));
    expect(req.dueAt.difference(DateTime.now()).inDays, lessThanOrEqualTo(AppStore.requestDueDays));
    expect(req.reminders, isNotEmpty);

    await store.closeRequest(req, 'Deleted from clinic software.');
    expect(req.isOpen, isFalse);
    expect(req.actionTaken, 'Deleted from clinic software.');
  });

  test('saving a published notice creates a new draft version', () async {
    final store = await loggedInClinicStore();
    final clinic = store.currentBusiness!;
    expect(clinic.currentNotice?.version, 2);

    await store.saveNoticeDraft(english: 'Draft EN', hindi: 'Draft HI');
    expect(clinic.currentNotice?.version, 3);
    expect(clinic.currentNotice?.published, isFalse);
    expect(clinic.publishedNotice?.version, 2);

    await store.publishNotice();
    expect(clinic.noticePublished, isTrue);
    expect(clinic.publishedNotice?.version, 3);
    expect(clinic.publishedNotice?.english, contains('Bright Smiles Dental'));
  });

  test('ticks the breach checklist and closes an incident after every step', () async {
    final store = await loggedInClinicStore();
    final clinic = store.currentBusiness!;
    final openItem = clinic.breachChecklist.firstWhere((item) => !item.done);

    await store.tickChecklist(openItem, note: 'Named the owner.');
    expect(openItem.done, isTrue);

    final incident = await store.openIncident(
      whatLeaked: 'Appointment list emailed to the wrong person',
      foundAt: DateTime.now(),
      peopleAffected: 2,
      informed: 'Called both patients',
    );
    expect(incident.closed, isFalse);

    for (final step in incident.steps) {
      await store.tickIncidentStep(incident, step);
    }
    expect(incident.closed, isTrue);
  });

  test('resetDemo restores the sample clinic without removing other businesses', () async {
    final store = await loadedStore();
    await store.signUp(
      email: 'owner@cityclinic.in',
      password: 'secret1',
      businessName: 'City Clinic',
    );
    final clinic = store.businessBySlug('bright-smiles-dental')!;
    await store.addConsent(
      businessId: clinic.id,
      person: 'Temp Person',
      contact: 'temp@example.com',
      action: 'accept',
      purposes: clinic.purposes,
    );

    await store.resetDemo();

    expect(store.businessBySlug('city-clinic'), isNotNull);
    expect(store.consentsFor('biz-bright-smiles').any((c) => c.person == 'Temp Person'), isFalse);
    expect(store.consentsFor('biz-bright-smiles'), hasLength(5));
    expect(store.businessBySlug('bright-smiles-dental')?.name, 'Bright Smiles Dental');
  });

  test('persists state across a reload', () async {
    SharedPreferences.setMockInitialValues({});
    final store = AppStore();
    await store.load();
    await store.signUp(
      email: 'owner@cityclinic.in',
      password: 'secret1',
      businessName: 'City Clinic',
    );

    final reloaded = AppStore();
    await reloaded.load();
    expect(reloaded.currentUser?.email, 'owner@cityclinic.in');
    expect(reloaded.businessBySlug('city-clinic')?.name, 'City Clinic');
    expect(reloaded.businessBySlug('bright-smiles-dental'), isNotNull);
  });

  test('snippetFor includes the business slug and public links', () async {
    final store = await loadedStore();
    final clinic = store.businessBySlug('bright-smiles-dental')!;
    final snippet = store.snippetFor(clinic);

    expect(snippet, contains('consent.js'));
    expect(snippet, contains('data-business="bright-smiles-dental"'));
    expect(snippet, contains('/#/p/bright-smiles-dental/notice'));
    expect(snippet, contains('/#/p/bright-smiles-dental/request'));
  });
}
