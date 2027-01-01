import 'package:dpdp_compliance/app.dart';
import 'package:dpdp_compliance/screens/public.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Dashboard vault search finds a seeded consent record', (tester) async {
    final store = await loggedInClinicStore();
    final router = createRouter(store);
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: store,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    router.go('/app/vault');
    await tester.pumpAndSettle();

    expect(find.text('Consent vault'), findsOneWidget);
    expect(find.textContaining('Asha Mehta'), findsWidgets);

    await tester.enterText(find.byType(TextField).first, 'Farah');
    await tester.pumpAndSettle();

    expect(find.textContaining('Farah Khan'), findsOneWidget);
    expect(find.textContaining('Asha Mehta'), findsNothing);
  });

  testWidgets('Public notice can switch to Hindi', (tester) async {
    final store = await loadedStore();
    await pumpPage(tester, store, const PublicNoticePage(slug: 'bright-smiles-dental'));

    expect(find.text('Privacy notice'), findsOneWidget);
    expect(find.textContaining('Privacy notice for Bright Smiles Dental'), findsOneWidget);

    await tester.tap(find.text('हिन्दी'));
    await tester.pumpAndSettle();

    expect(find.text('गोपनीयता सूचना'), findsOneWidget);
    expect(find.textContaining('की गोपनीयता सूचना'), findsOneWidget);
  });

  testWidgets('Public request form returns a reference number', (tester) async {
    final store = await loadedStore();
    await pumpPage(tester, store, const PublicRequestPage(slug: 'bright-smiles-dental'));

    await tester.enterText(find.widgetWithText(TextField, 'Your name'), 'Kiran Das');
    await tester.enterText(find.widgetWithText(TextField, 'Phone or email'), 'kiran@example.com');
    await tester.enterText(find.widgetWithText(TextField, 'What should change'), 'Delete old bills.');
    await tester.tap(find.text('Send request'));
    await tester.pumpAndSettle();

    expect(find.textContaining('Your reference number is DR-'), findsOneWidget);
    expect(
      store.requestsFor('biz-bright-smiles').any((r) => r.person == 'Kiran Das'),
      isTrue,
    );
  });

  testWidgets('Public withdraw page saves a vault withdrawal', (tester) async {
    final store = await loadedStore();
    await pumpPage(tester, store, const PublicWithdrawPage(slug: 'bright-smiles-dental'));

    await tester.enterText(find.widgetWithText(TextField, 'Your name'), 'Asha Mehta');
    await tester.enterText(find.widgetWithText(TextField, 'Phone or email'), 'asha.mehta@example.com');
    await tester.tap(find.widgetWithText(FilledButton, 'Withdraw'));
    await tester.pumpAndSettle();

    expect(find.text('Withdrawal saved.'), findsOneWidget);
    expect(
      store.consentsFor('biz-bright-smiles').first.action,
      'withdraw',
    );
  });

  testWidgets('Unknown public slug shows an unavailable notice', (tester) async {
    final store = await loadedStore();
    await pumpPage(tester, store, const PublicNoticePage(slug: 'missing-clinic'));
    expect(find.text('This notice is not available.'), findsOneWidget);
  });

  testWidgets('Inbox lists seeded requests and report page shows the score', (tester) async {
    final store = await loggedInClinicStore();
    final router = createRouter(store);
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: store,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pumpAndSettle();

    router.go('/app/requests');
    await tester.pumpAndSettle();
    expect(find.text('Request inbox'), findsOneWidget);
    expect(find.textContaining('DR-1042'), findsOneWidget);
    expect(find.textContaining('DR-1038'), findsOneWidget);

    router.go('/app/report');
    await tester.pumpAndSettle();
    expect(find.text('Compliance report'), findsOneWidget);
    expect(find.text('Score 90 / 100'), findsOneWidget);
  });
}
