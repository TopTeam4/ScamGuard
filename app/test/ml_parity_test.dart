// Proves that the on-device Dart implementation of the AI models gives the
// same results as scikit-learn (reference values exported by
// ml/export_for_app.py into test/fixtures/test_vectors.json).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scamguard/core/ml/feature_extractor.dart';
import 'package:scamguard/core/ml/models.dart';

Map<String, dynamic> _json(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  final fx = FeatureExtractor(SharedConfig.fromJson(_json('assets/data/shared_config.json')));
  final messageModel = TextClassifier.fromJson(_json('assets/models/message_model.json'), fx);
  final categoryModel = TextClassifier.fromJson(_json('assets/models/category_model.json'), fx);
  final urlModel = UrlClassifier.fromJson(_json('assets/models/url_model.json'), fx);
  final vectors = _json('test/fixtures/test_vectors.json');

  group('message model parity with scikit-learn', () {
    final messages = (vectors['messages'] as List).cast<Map<String, dynamic>>();
    test('tokenisation is identical', () {
      for (final m in messages) {
        expect(fx.messageTokens(m['text'] as String), (m['tokens'] as List).cast<String>(), reason: m['text'] as String);
        expect(fx.messageFeatures(m['text'] as String).length, m['n_features']);
      }
    });
    test('probabilities are identical', () {
      var maxDiff = 0.0;
      for (final m in messages) {
        final p = messageModel.predict(m['text'] as String).probabilities;
        final ref = (m['probs'] as List).map((e) => (e as num).toDouble()).toList();
        for (var i = 0; i < p.length; i++) {
          final d = (p[i] - ref[i]).abs();
          if (d > maxDiff) maxDiff = d;
        }
        final c = categoryModel.predict(m['text'] as String).probabilities;
        final cref = (m['category_probs'] as List).map((e) => (e as num).toDouble()).toList();
        for (var i = 0; i < c.length; i++) {
          expect(c[i], closeTo(cref[i], 1e-6));
        }
      }
      // ignore: avoid_print
      print('message model max |dart - sklearn| = $maxDiff over ${messages.length} messages');
      expect(maxDiff, lessThan(1e-6));
    });
  });

  group('URL model parity with scikit-learn', () {
    final urls = (vectors['urls'] as List).cast<Map<String, dynamic>>();
    test('normalisation and handcrafted features are identical', () {
      for (final u in urls) {
        final url = u['url'] as String;
        expect(FeatureExtractor.normalizeUrl(url), u['normalized'], reason: url);
        expect(FeatureExtractor.urlCharGrams(url).length, u['n_grams'], reason: url);
        final dense = fx.urlDenseFeatures(url);
        final ref = (u['dense'] as List).map((e) => (e as num).toDouble()).toList();
        for (var i = 0; i < dense.length; i++) {
          expect(dense[i], closeTo(ref[i], 1e-9), reason: '$url feature $i');
        }
      }
    });
    test('probabilities are identical', () {
      var maxDiff = 0.0;
      for (final u in urls) {
        final p = urlModel.predict(u['url'] as String);
        final d = (p - (u['prob'] as num).toDouble()).abs();
        if (d > maxDiff) maxDiff = d;
      }
      // ignore: avoid_print
      print('URL model max |dart - sklearn| = $maxDiff over ${urls.length} URLs');
      expect(maxDiff, lessThan(1e-6));
    });
  });
}
