import 'package:dpdp_compliance/app.dart';
import 'package:dpdp_compliance/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Landing page shows the five jobs and price band', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final store = AppStore();
    await store.load();
    await tester.pumpWidget(DpdpApp(store: store));
    await tester.pumpAndSettle();

    expect(find.textContaining('DPDP'), findsWidgets);
    expect(find.textContaining('₹2,000'), findsWidgets);
    expect(find.text('Collect consent and keep proof'), findsOneWidget);
  });

  test('Sample clinic is seeded with vault and inbox records', () async {
    SharedPreferences.setMockInitialValues({});
    final store = AppStore();
    await store.load();
    final clinic = store.businessBySlug('bright-smiles-dental');
    expect(clinic, isNotNull);
    expect(store.consentsFor(clinic!.id), isNotEmpty);
    expect(store.requestsFor(clinic.id), isNotEmpty);
    expect(clinic.publishedNotice?.hindi, contains('गोपनीयता'));
  });
}
