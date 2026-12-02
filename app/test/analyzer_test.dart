// Behaviour tests of the complete detection engine (AI + rules).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:scamguard/core/analysis/analysis_models.dart';
import 'package:scamguard/core/analysis/scam_analyzer.dart';
import 'package:scamguard/core/analysis/url_rules.dart';
import 'package:scamguard/core/l10n/learn_content.dart';

Map<String, dynamic> _json(String path) => jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;

void main() {
  final analyzer = ScamAnalyzer.fromJson(
    config: _json('assets/data/shared_config.json'),
    message: _json('assets/models/message_model.json'),
    category: _json('assets/models/category_model.json'),
    url: _json('assets/models/url_model.json'),
  );

  Set<String> codes(AnalysisResult r) => r.allFindings.map((f) => f.code).toSet();

  group('messages', () {
    test('English bank phishing is dangerous', () {
      final r = analyzer.analyze(
          'URGENT: Your bank account has been suspended due to unusual activity. Verify your identity now at http://secure-bank-verify.xyz/login or your account will be closed!');
      expect(r.level, RiskLevel.dangerous);
      expect(r.aiReliable, isTrue);
      expect(r.aiProbabilities!['scam']!, greaterThan(0.5));
      expect(r.category, isNotNull);
      expect(r.urls, hasLength(1));
      expect(codes(r), containsAll(['msg_account_threat', 'msg_urgency', 'url_suspicious_tld']));
    });

    test('Arabic prize + OTP request is dangerous (expert rules)', () {
      final r = analyzer.analyze('مبروك! لقد ربحت جائزة 1,000,000 دينار من زين كاش. لاستلام جائزتك ارسل الرمز الذي وصلك على الرقم 07801234567');
      expect(r.language, 'ar');
      expect(r.level, RiskLevel.dangerous);
      expect(codes(r), containsAll(['msg_prize', 'msg_credential_request']));
      expect(r.highlights, isNotEmpty);
    });

    test('Iraqi dialect impersonation is detected', () {
      final r = analyzer.analyze('ماما هذا رقمي الجديد تلفوني انكسر، حوليلي 200 ألف ضروري');
      expect(r.level, isNot(RiskLevel.safe));
      expect(codes(r), contains('msg_impersonation'));
    });

    test('normal English message is safe', () {
      final r = analyzer.analyze('Hey, are we still meeting at the library at 4? I will bring the notes for the exam.');
      expect(r.level, RiskLevel.safe);
    });

    test('normal Arabic message is safe', () {
      final r = analyzer.analyze('هلو حبيبي، نلتقي بالمكتبة الساعة 4؟ راح أجيب الملخصات مال الامتحان.');
      expect(r.level, RiskLevel.safe);
    });

    test('genuine OTP notification is not dangerous', () {
      final r = analyzer.analyze('Your WhatsApp code: 482-913. Do not share this code with anyone.');
      expect(r.level, isNot(RiskLevel.dangerous));
      expect(codes(r), contains('msg_otp_warning'));
    });

    test('highlights point at the original text', () {
      const text = 'Please click here to claim your prize!';
      final r = analyzer.analyze(text);
      for (final h in r.highlights) {
        expect(h.start, greaterThanOrEqualTo(0));
        expect(h.end, lessThanOrEqualTo(text.length));
      }
      expect(r.highlights.any((h) => text.substring(h.start, h.end).toLowerCase() == 'click here'), isTrue);
    });
  });

  group('links', () {
    test('typosquatted PayPal link is dangerous', () {
      final r = analyzer.analyze('http://paypa1-secure-login.top/account/verify');
      expect(r.kind, InputKind.url);
      expect(r.level, RiskLevel.dangerous);
      expect(codes(r), anyOf(contains('url_typosquat'), contains('url_brand_impersonation')));
    });

    test('Google search link is safe and trusted', () {
      final r = analyzer.analyze('https://www.google.com/search?q=weather');
      expect(r.level, RiskLevel.safe);
      expect(r.urls.single.trusted, isTrue);
    });

    test('IP address login page is not safe', () {
      final r = analyzer.analyze('http://192.168.10.5/bank/login.php');
      expect(r.level, isNot(RiskLevel.safe));
      expect(codes(r), contains('url_ip_host'));
    });

    test('Apple brand on free hosting is dangerous', () {
      final r = analyzer.analyze('https://apple-id-support.web.app/unlock');
      expect(r.level, RiskLevel.dangerous);
      expect(codes(r), containsAll(['url_brand_impersonation', 'url_free_hosting']));
    });

    test('APK download is flagged', () {
      final r = analyzer.analyze('free-net-iq.click/app.apk');
      expect(codes(r), contains('url_dangerous_file'));
      expect(r.level, RiskLevel.dangerous);
    });

    test('"pineapple" is not Apple impersonation', () {
      final r = analyzer.analyze('https://www.pineapple-recipes.com/cake');
      expect(codes(r), isNot(contains('url_brand_impersonation')));
    });

    test('official PUBG top-up store is trusted, look-alikes are not', () {
      expect(analyzer.analyze('https://www.midasbuy.com/midasbuy/iq/buy/pubgm').level, RiskLevel.safe);
      final fake = analyzer.analyze('http://midasbuy-uc-free.top/pubgm/login');
      expect(fake.level, RiskLevel.dangerous);
      expect(codes(fake), contains('url_brand_impersonation'));
    });

    test('AI alone never marks a link suspicious when it predicts benign', () {
      for (final u in ['https://www.example-bakery.com/', 'https://news.example.org/2026/12/story']) {
        final r = analyzer.analyze(u);
        final ai = r.urls.single.aiProbability;
        if (ai < 0.5 && r.allFindings.every((f) => f.points <= 0)) expect(r.score, lessThan(30), reason: u);
      }
    });

    test('government domains are trusted', () {
      final r = analyzer.analyze('https://moedu.gov.iq/');
      expect(r.level, RiskLevel.safe);
    });
  });

  group('helpers', () {
    test('URL extraction from text', () {
      final urls = analyzer.fx.extractUrls('Visit https://a.com/x, or bit.ly/abc. Mail me: me@test.com and see www.b.org!');
      expect(urls, containsAll(['https://a.com/x', 'bit.ly/abc', 'www.b.org']));
      expect(urls.any((u) => u.contains('test.com')), isFalse);
    });

    test('registered domain', () {
      expect(registeredDomainOf('a.b.paypal.com').$1, 'paypal.com');
      expect(registeredDomainOf('www.bbc.co.uk').$1, 'bbc.co.uk');
      expect(registeredDomainOf('evil.web.app').$1, 'evil.web.app');
      expect(registeredDomainOf('uobaghdad.edu.iq').$2, 'edu.iq');
    });

    test('levenshtein & de-leet', () {
      expect(levenshtein('paypa1', 'paypal'), 1);
      expect(deLeet('g00gle'), 'google');
      expect(deLeet('rnicrosoft'), 'microsoft');
    });
  });

  test('the engine agrees with the quiz answers', () {
    for (final q in quizItems) {
      for (final lang in ['en', 'ar']) {
        final r = analyzer.analyze(q.text.of(lang));
        if (q.isScam) {
          expect(r.score, greaterThanOrEqualTo(30), reason: '[$lang] should be flagged: ${q.text.of(lang)}');
        } else {
          expect(r.score, lessThan(30), reason: '[$lang] should be safe: ${q.text.of(lang)}');
        }
      }
    }
  });

  test('tip examples are all flagged', () {
    for (final t in scamTips) {
      for (final lang in ['en', 'ar']) {
        final r = analyzer.analyze(t.example.of(lang));
        expect(r.score, greaterThanOrEqualTo(30), reason: '[$lang] ${t.example.of(lang)}');
      }
    }
  });

  test('results survive JSON round-trip (history storage)', () {
    final r = analyzer.analyze('Congratulations! You have won a \$1000 gift card. Claim your prize here: bit.ly/3xYzAbc');
    final back = AnalysisResult.fromJson(jsonDecode(jsonEncode(r.toJson())) as Map<String, dynamic>);
    expect(back.score, r.score);
    expect(back.allFindings.length, r.allFindings.length);
    expect(back.urls.first.url, r.urls.first.url);
  });
}
