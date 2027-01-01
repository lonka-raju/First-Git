import 'package:dpdp_compliance/app.dart';
import 'package:dpdp_compliance/store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<AppStore> loadedStore([Map<String, Object> values = const {}]) async {
  SharedPreferences.setMockInitialValues(values);
  final store = AppStore();
  await store.load();
  return store;
}

Future<AppStore> loggedInClinicStore() async {
  final store = await loadedStore();
  final err = await store.logIn(AppStore.demoOwnerEmail, AppStore.demoPassword);
  expect(err, isNull);
  return store;
}

Future<void> pumpApp(WidgetTester tester, AppStore store) async {
  tester.view.physicalSize = const Size(1400, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(DpdpApp(store: store));
  await tester.pumpAndSettle();
}

Future<void> pumpPage(WidgetTester tester, AppStore store, Widget page) async {
  tester.view.physicalSize = const Size(1400, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  await tester.pumpWidget(
    ChangeNotifierProvider.value(
      value: store,
      child: MaterialApp(home: page),
    ),
  );
  await tester.pumpAndSettle();
}
