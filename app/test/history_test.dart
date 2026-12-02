// Scan history: repeated scans of the same link / message are stored once.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:scamguard/core/storage/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<AppState> freshState([Map<String, Object> prefs = const {}]) async {
    SharedPreferences.setMockInitialValues(prefs);
    return AppState.load();
  }

  test('the same link scanned again is not saved twice', () async {
    final app = await freshState();
    app.analyze('https://www.midasbuy.com/midasbuy/iq/buy/pubgm');
    app.analyze('https://www.midasbuy.com/midasbuy/iq/buy/pubgm');
    app.analyze('midasbuy.com/midasbuy/iq/buy/pubgm/'); // same link, other spelling
    expect(app.history, hasLength(1));
  });

  test('a repeated scan moves to the top of the history', () async {
    final app = await freshState();
    app.analyze('https://a-example.com/login');
    app.analyze('https://b-example.com/');
    app.analyze('https://a-example.com/login');
    expect(app.history.map((h) => h.input).toList(), ['https://a-example.com/login', 'https://b-example.com/']);
    expect(app.levelCounts.values.fold<int>(0, (a, b) => a + b), 2);
  });

  test('the same message (different spacing) is saved once', () async {
    final app = await freshState();
    app.analyze('Your parcel is waiting.  Pay the fee here: dhl-fee.top');
    app.analyze('Your parcel is waiting. Pay the fee here:\ndhl-fee.top');
    expect(app.history, hasLength(1));
  });

  test('duplicates saved by older versions are cleaned on start', () async {
    final first = await freshState();
    final r1 = first.analyze('https://www.midasbuy.com/');
    final r2 = first.analyze('https://example.org/page');
    final stored = jsonEncode([r1.toJson(), r2.toJson(), r1.toJson(), r1.toJson()]);
    final app = await freshState({'history_v1': stored});
    expect(app.history, hasLength(2));
  });
}
