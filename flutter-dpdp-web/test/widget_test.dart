import 'package:dpdp_compliance/app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Landing page shows the five jobs, price band, and copyright', (tester) async {
    final store = await loadedStore();
    await pumpApp(tester, store);

    expect(find.textContaining('DPDP'), findsWidgets);
    expect(find.textContaining('₹2,000'), findsWidgets);
    expect(find.text('Collect consent and keep proof'), findsOneWidget);
    expect(find.text('Publish a privacy notice'), findsOneWidget);
    expect(find.text('Handle delete and correct requests'), findsOneWidget);
    expect(find.text('Prepare for a data leak'), findsOneWidget);
    expect(find.text('Print a compliance report'), findsOneWidget);
    expect(find.textContaining('© 2027 Lonka'), findsOneWidget);
  });

  testWidgets('Pricing page lists the direct and partner plans', (tester) async {
    final store = await loadedStore();
    await pumpApp(tester, store);

    await tester.tap(find.text('Pricing'));
    await tester.pumpAndSettle();

    expect(find.text('Direct plan'), findsOneWidget);
    expect(find.text('₹2,999 / month'), findsOneWidget);
    expect(find.text('Partner plan'), findsOneWidget);
    expect(find.text('₹20,000 / month'), findsOneWidget);
  });

  testWidgets('Wrong password stays on the login page', (tester) async {
    final store = await loadedStore();
    await pumpApp(tester, store);

    await tester.tap(find.text('Open the sample clinic'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Email'), 'nisha@brightsmiles.clinic');
    await tester.enterText(find.widgetWithText(TextField, 'Password'), 'bad-password');
    await tester.tap(find.widgetWithText(FilledButton, 'Log in'));
    await tester.pumpAndSettle();

    expect(find.text('Email or password is wrong.'), findsOneWidget);
    expect(find.text('Are we okay?'), findsNothing);
  });

  testWidgets('Sample clinic login opens the dashboard', (tester) async {
    final store = await loadedStore();
    await pumpApp(tester, store);

    await tester.tap(find.text('Open the sample clinic'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log in as Bright Smiles Dental'));
    await tester.pumpAndSettle();

    expect(find.text('Are we okay?'), findsOneWidget);
    expect(find.text('Notice live'), findsOneWidget);
    expect(find.textContaining('Vault ready'), findsOneWidget);
    expect(store.currentBusiness?.slug, 'bright-smiles-dental');
  });

  testWidgets('Signed-out users are sent to login when opening the dashboard', (tester) async {
    final store = await loadedStore();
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

    expect(find.text('Log in'), findsWidgets);
    expect(find.text('Consent vault'), findsNothing);
  });

  testWidgets('New signup opens onboarding', (tester) async {
    final store = await loadedStore();
    await pumpApp(tester, store);

    await tester.tap(find.text('Start free setup'));
    await tester.pumpAndSettle();
    await tester.enterText(find.widgetWithText(TextField, 'Business name'), 'City Clinic');
    await tester.enterText(find.widgetWithText(TextField, 'Email'), 'owner@cityclinic.in');
    await tester.enterText(find.widgetWithText(TextField, 'Password'), 'secret1');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign up').last);
    await tester.pumpAndSettle();

    expect(find.text('Set up in a day'), findsOneWidget);
    expect(store.currentBusiness?.name, 'City Clinic');
  });
}
