// On-device inference for the models trained in /ml (scikit-learn).
// The weights are shipped as JSON assets, so no internet and no native ML
// runtime are needed: everything runs in pure Dart on Android, iOS and web.
import 'dart:math' as math;

import 'feature_extractor.dart';

/// Sparse TF-IDF vector: feature index -> value (L2 normalised).
Map<int, double> _tfidf(
  List<String> features,
  Map<String, int> vocab,
  List<double> idf,
) {
  final counts = <int, int>{};
  for (final f in features) {
    final idx = vocab[f];
    if (idx != null) counts[idx] = (counts[idx] ?? 0) + 1;
  }
  final vec = <int, double>{};
  var norm = 0.0;
  counts.forEach((idx, c) {
    final v = (1 + math.log(c)) * idf[idx]; // sublinear_tf
    vec[idx] = v;
    norm += v * v;
  });
  if (norm > 0) {
    norm = math.sqrt(norm);
    vec.updateAll((_, v) => v / norm);
  }
  return vec;
}

List<double> _softmax(List<double> logits) {
  final maxL = logits.reduce(math.max);
  final exps = logits.map((l) => math.exp(l - maxL)).toList();
  final sum = exps.reduce((a, b) => a + b);
  return exps.map((e) => e / sum).toList();
}

double _sigmoid(double x) => 1 / (1 + math.exp(-x));

List<double> _doubles(dynamic list) =>
    (list as List).map((e) => (e as num).toDouble()).toList();

/// Words that pushed the decision, used to explain the AI result.
class TokenContribution {
  const TokenContribution(this.token, this.weight);
  final String token;
  final double weight;
}

class TextPrediction {
  const TextPrediction({
    required this.labels,
    required this.probabilities,
    required this.knownWordCount,
    required this.totalWordCount,
    required this.topTokens,
  });

  final List<String> labels;
  final List<double> probabilities;

  /// How many words of the text the model knows (its vocabulary is English).
  final int knownWordCount;
  final int totalWordCount;
  final List<TokenContribution> topTokens;

  double prob(String label) => probabilities[labels.indexOf(label)];

  String get bestLabel {
    var best = 0;
    for (var i = 1; i < probabilities.length; i++) {
      if (probabilities[i] > probabilities[best]) best = i;
    }
    return labels[best];
  }

  /// The model is only trusted when it recognises enough of the words.
  bool get isReliable =>
      knownWordCount >= 3 &&
      (totalWordCount == 0 || knownWordCount / totalWordCount >= 0.35);
}

/// Multiclass TF-IDF + logistic regression model (message & category models).
class TextClassifier {
  TextClassifier._(this.labels, this._vocab, this._idf, this._coef,
      this._intercept, this.useChars, this._fx);

  factory TextClassifier.fromJson(
      Map<String, dynamic> json, FeatureExtractor fx) {
    final terms = (json['terms'] as List).cast<String>();
    final vocab = <String, int>{
      for (var i = 0; i < terms.length; i++) terms[i]: i,
    };
    return TextClassifier._(
      (json['labels'] as List).cast<String>(),
      vocab,
      _doubles(json['idf']),
      (json['coef'] as List).map(_doubles).toList(),
      _doubles(json['intercept']),
      (json['analyzer'] as String).contains('chars'),
      fx,
    );
  }

  final List<String> labels;
  final Map<String, int> _vocab;
  final List<double> _idf;
  final List<List<double>> _coef;
  final List<double> _intercept;
  final bool useChars;
  final FeatureExtractor _fx;

  int get vocabularySize => _vocab.length;

  TextPrediction predict(String text, {String? explainLabel, String? againstLabel}) {
    final feats = _fx.messageFeatures(text, useChars: useChars);
    final vec = _tfidf(feats, _vocab, _idf);
    final logits = List<double>.generate(labels.length, (k) {
      var s = _intercept[k];
      final row = _coef[k];
      vec.forEach((idx, v) => s += row[idx] * v);
      return s;
    });
    final probs = _softmax(logits);

    final words = _fx.messageTokens(text);
    const placeholders = {'xurl', 'xnum', 'xphone', 'xemail', 'xcur', 'xexcl'};
    final realWords = words.where((w) => !placeholders.contains(w)).toList();
    final known = realWords.where(_vocab.containsKey).length;

    final contributions = <TokenContribution>[];
    if (explainLabel != null) {
      final a = labels.indexOf(explainLabel);
      final b = againstLabel == null ? -1 : labels.indexOf(againstLabel);
      final seen = <String>{};
      for (final w in words) {
        if (!seen.add(w)) continue;
        final idx = _vocab[w];
        if (idx == null || vec[idx] == null) continue;
        final diff = _coef[a][idx] - (b >= 0 ? _coef[b][idx] : 0);
        contributions.add(TokenContribution(w, diff * vec[idx]!));
      }
      contributions.sort((x, y) => y.weight.compareTo(x.weight));
    }
    return TextPrediction(
      labels: labels,
      probabilities: probs,
      knownWordCount: known,
      totalWordCount: realWords.length,
      topTokens: contributions.where((c) => c.weight > 0).take(12).toList(),
    );
  }
}

/// Binary TF-IDF(char n-grams) + handcrafted features logistic regression.
class UrlClassifier {
  UrlClassifier._(this._vocab, this._idf, this._coef, this._denseMean,
      this._denseStd, this._denseCoef, this._intercept, this.denseNames, this._fx);

  factory UrlClassifier.fromJson(Map<String, dynamic> json, FeatureExtractor fx) {
    final terms = (json['terms'] as List).cast<String>();
    return UrlClassifier._(
      {for (var i = 0; i < terms.length; i++) terms[i]: i},
      _doubles(json['idf']),
      _doubles(json['coef']),
      _doubles(json['dense_mean']),
      _doubles(json['dense_std']),
      _doubles(json['dense_coef']),
      (json['intercept'] as num).toDouble(),
      (json['dense_names'] as List).cast<String>(),
      fx,
    );
  }

  final Map<String, int> _vocab;
  final List<double> _idf;
  final List<double> _coef;
  final List<double> _denseMean;
  final List<double> _denseStd;
  final List<double> _denseCoef;
  final double _intercept;
  final List<String> denseNames;
  final FeatureExtractor _fx;

  int get vocabularySize => _vocab.length;

  /// Probability that [url] is malicious (0..1).
  double predict(String url) {
    final vec = _tfidf(FeatureExtractor.urlCharGrams(url), _vocab, _idf);
    var logit = _intercept;
    vec.forEach((idx, v) => logit += _coef[idx] * v);
    final dense = _fx.urlDenseFeatures(url);
    for (var i = 0; i < dense.length; i++) {
      logit += _denseCoef[i] * (dense[i] - _denseMean[i]) / _denseStd[i];
    }
    return _sigmoid(logit);
  }
}
