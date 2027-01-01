import 'package:dpdp_compliance/pdf_report.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('scorecard PDF is generated for the sample clinic', () async {
    final store = await loggedInClinicStore();
    final clinic = store.currentBusiness!;
    final bytes = await buildScorecardPdf(store, clinic);

    expect(bytes.length, greaterThan(100));
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}
