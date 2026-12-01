// Expert rules for message text in Arabic (including Iraqi dialect) and
// English. They catch the classic social-engineering tricks: fake prizes,
// requests for OTP codes, urgency, impersonation of relatives, fake
// investments, fake government grants...
import '../ml/feature_extractor.dart';
import 'analysis_models.dart';

class MessageRule {
  const MessageRule(this.code, this.severity, this.points, this.phrases,
      {this.category});

  final String code;
  final Severity severity;
  final int points;
  final List<String> phrases;

  /// Scam category suggested when this rule fires.
  final String? category;
}

class RuleMatch {
  RuleMatch(this.rule, this.spans, this.phrase);
  final MessageRule rule;
  final List<(int, int)> spans;
  final String phrase;
}

const List<MessageRule> messageRules = [
  MessageRule('msg_credential_request', Severity.critical, 38, [
    'send the code', 'send me the code', 'send us the code', 'share the code',
    'forward the code', 'tell me the code', 'give me the code', 'reply with the code',
    'sent you a code', 'sent you a 6-digit code', 'code by mistake', 'send it back to me', 'send the code back',
    'send your otp', 'share your otp', 'send the otp', 'send me the otp', 'enter your pin',
    'confirm your password', 'enter your password', 'enter your card', 'card details',
    'bank details', 'cvv', 'full card number', 'login details', 'provide your password',
    'ارسل الرمز', 'ارسل الكود', 'ارسلي الرمز', 'ارسلي الكود', 'ارسل لي الرمز', 'ارسل لي الكود',
    'دزيتلك رمز', 'دزيتلك كود', 'ارسلتلك رمز', 'ارسلت لك رمز', 'ارسلت لك كود', 'رمز بالغلط', 'كود بالغلط',
    'تدزه الي', 'تدزه لي', 'ترسله لي', 'ارجعلي الرمز', 'رجعلي الكود', 'رمز من 6 ارقام', 'كود من 6 ارقام',
    'دزلي الرمز', 'دزلي الكود', 'دز الرمز', 'دز الكود', 'ابعث الرمز', 'ابعثلي الرمز', 'ابعثلي الكود',
    'شارك الرمز', 'الرمز الذي وصلك', 'الرمز اللي وصلك', 'الرمز الي وصلك', 'الكود الذي وصلك',
    'الكود اللي وصلك', 'الكود الي وصلك', 'الرمز المرسل اليك', 'ادخل رقم البطاقة', 'رقم البطاقة',
    'معلومات البطاقة', 'بيانات البطاقة', 'تحديث بيانات البطاقة', 'الرقم السري للبطاقة', 'رمز cvv',
  ], category: 'banking'),
  MessageRule('msg_sensitive_terms', Severity.medium, 10, [
    'verification code', 'otp', 'one-time password', 'one time password', 'password', 'pin code',
    'رمز التحقق', 'رمز التفعيل', 'كود التفعيل', 'كود التحقق', 'الرمز السري', 'الرقم السري',
    'كلمة المرور', 'كلمة السر', 'رمز الامان',
  ]),
  MessageRule('msg_prize', Severity.high, 25, [
    'you have won', "you've won", 'you won', 'winner', 'claim your prize', 'claim your reward',
    'lucky draw', 'selected to receive', 'free gift', 'jackpot', 'lottery', 'cash prize',
    'you have been selected', 'won a', 'claim now',
    'ربحت', 'فزت', 'جائزة', 'جائزتك', 'الجائزة', 'الفائز', 'فائز', 'سحب على',
    'هدية مجانية', 'قسيمة شراء', 'مليون دينار', 'تم اختيارك', 'تم اختيار رقمك', 'استلام جائزتك',
    'لقد ربحت', 'ربح سيارة', 'ربحت سيارة', 'كسبت',
  ], category: 'prize'),
  MessageRule('msg_congrats', Severity.low, 6, [
    'congratulations', 'congrats', 'مبروك', 'مبارك لك', 'الف مبروك', 'تهانينا',
  ]),
  MessageRule('msg_account_threat', Severity.high, 20, [
    'account has been suspended', 'account will be suspended', 'account is suspended',
    'account has been locked', 'account is locked', 'account will be closed', 'unusual activity',
    'suspicious activity', 'unauthorized', 'verify your account', 'verify your identity',
    'confirm your identity', 'update your information', 'update your account', 'update your details',
    'account has been limited', 'account blocked', 'restore access',
    'تم تعليق حسابك', 'تم ايقاف حسابك', 'سيتم ايقاف حسابك', 'سيتم اغلاق حسابك', 'سيتم حظر حسابك',
    'حسابك معلق', 'حسابك موقوف', 'نشاط مشبوه', 'نشاط غير معتاد', 'تاكيد هويتك', 'تحديث بياناتك',
    'تحديث معلوماتك', 'توثيق حسابك', 'تفعيل حسابك', 'حماية حسابك', 'استعادة حسابك',
  ], category: 'account'),
  MessageRule('msg_urgency', Severity.medium, 12, [
    'urgent', 'immediately', 'act now', 'within 24 hours', 'within 24h', 'within 48 hours',
    'expires today', 'last chance', 'final notice', 'final warning', 'will be closed',
    'will be blocked', 'deactivated', 'limited time', 'respond now', 'asap',
    'عاجل', 'فورا', 'خلال 24 ساعه', 'خلال ساعه', 'اخر فرصه', 'اخر موعد', 'تحذير نهائي',
    'سيتم ايقاف', 'سيتم اغلاق', 'سيتم حظر', 'سيتم تعليق', 'قبل فوات الاوان', 'لفتره محدوده',
    'ينتهي اليوم', 'بسرعه', 'هسه فورا',
  ]),
  MessageRule('msg_money_request', Severity.high, 22, [
    'wire transfer', 'transfer the money', 'send money', 'pay a fee', 'processing fee',
    'delivery fee', 'customs fee', 'small fee', 'release fee', 'gift cards', 'itunes card',
    'google play card', 'western union', 'moneygram', 'usdt', 'crypto wallet', 'pay now',
    'حول مبلغ', 'تحويل مبلغ', 'ارسل مبلغ', 'دفع رسوم', 'رسوم توصيل', 'رسوم جمركيه', 'رسوم التسجيل',
    'رسوم رمزيه', 'اشحن رصيد', 'كارت شحن', 'بطاقه شحن', 'كارتات', 'حواله', 'حولي', 'حولي رصيد',
    'دزلي رصيد', 'دزلي كارت', 'ادفع',
  ], category: 'prize'),
  MessageRule('msg_link_cta', Severity.medium, 14, [
    'click the link', 'click here', 'click below', 'tap the link', 'tap here', 'follow the link',
    'visit the link', 'log in here', 'login here', 'open the link', 'use the link',
    'اضغط على الرابط', 'اضغط الرابط', 'اضغط هنا', 'انقر هنا', 'انقر على الرابط',
    'ادخل على الرابط', 'ادخل الرابط', 'عبر الرابط', 'من خلال الرابط', 'افتح الرابط',
    'الرابط التالي', 'الرابط ادناه', 'سجل عبر', 'دوس على الرابط', 'اكبس على الرابط', 'فوت على الرابط',
  ]),
  MessageRule('msg_impersonation', Severity.high, 25, [
    'hi mum', 'hi mom', 'hi dad', 'this is my new number', 'my new number', 'lost my phone',
    'broke my phone', 'new phone number',
    'انا ابنك', 'انا بنتك', 'هذا رقمي الجديد', 'رقمي الجديد', 'ضاع تلفوني', 'ضاع موبايلي',
    'تلفوني خربان', 'انكسر تلفوني', 'ماما هذا رقمي', 'بابا هذا رقمي', 'هذا رقم جديد الي',
  ], category: 'impersonation'),
  MessageRule('msg_investment', Severity.high, 22, [
    'guaranteed profit', 'guaranteed return', 'double your money', 'daily profit', 'passive income',
    'investment opportunity', 'forex', 'trading signals', 'airdrop', 'risk free', 'risk-free',
    'ارباح مضمونه', 'ربح مضمون', 'ربح يومي', 'ارباح يوميه', 'دخل يومي', 'استثمار مضمون',
    'فرصه استثمار', 'فرصه استثماريه', 'مضاعفه', 'عملات رقميه', 'بيتكوين', 'الفوركس', 'تداول',
    'اربح من', 'سجل واربح', 'بدون راس مال', 'اربح', 'ارباح', 'دولار يوميا', 'يوميا من البيت',
  ], category: 'investment'),
  MessageRule('msg_job', Severity.medium, 15, [
    'work from home', 'part-time job', 'part time job', 'easy money', 'earn money', 'hiring now',
    'daily salary', 'earn up to', 'like and earn', 'tasks and earn',
    'عمل من المنزل', 'عمل من البيت', 'شغل من البيت', 'وظيفه من البيت', 'راتب يومي', 'وظيفه براتب',
    'مطلوب موظفين', 'ربح من الهاتف', 'ربح من الموبايل', 'من البيت', 'من المنزل', 'لايكات',
    'راسل المدير', 'تواصل مع المدير', 'like videos', 'message our manager', 'contact our manager',
  ], category: 'job'),
  MessageRule('msg_gov_grant', Severity.medium, 15, [
    'tax refund', 'government grant', 'stimulus', 'you are eligible', 'eligible for a',
    'refund of', 'compensation',
    'منحه', 'المنحه', 'استماره التسجيل', 'التقديم على المنحه', 'الرعايه الاجتماعيه',
    'منحه الطلبه', 'منحه العاطلين', 'راتب الرعايه', 'استرداد ضريبي', 'تعويض',
    'سلفه', 'قرض بدون فوائد', 'قروض ميسره',
  ], category: 'government'),
  MessageRule('msg_delivery', Severity.medium, 12, [
    'your package', 'your parcel', 'delivery failed', 'redelivery', 'redeliver', 'held at customs',
    'shipment', 'unable to deliver', 'delivery attempt',
    'شحنتك', 'طردك', 'الطرد', 'شحنه', 'اعاده التوصيل', 'فشل التوصيل', 'تعذر التوصيل', 'الجمارك',
  ], category: 'delivery'),
  MessageRule('msg_legal_threat', Severity.high, 20, [
    'arrest', 'warrant', 'legal action', 'lawsuit', 'court case', 'penalty', 'unpaid fine',
    'مذكره قبض', 'القبض عليك', 'اجراءات قانونيه', 'دعوى', 'غرامه', 'مخالفه مروريه', 'استدعاء',
  ], category: 'government'),
  MessageRule('msg_free_offer', Severity.medium, 15, [
    'free internet', 'free data', 'bonus credit', 'free recharge', 'free followers', 'free iphone',
    'رصيد مجاني', 'انترنت مجاني', 'نت مجاني', 'باقه مجانيه', 'رصيد هديه', 'شحن مجاني', 'متابعين مجانا',
    'ايفون مجانا', 'مجانا',
  ], category: 'telecom'),
  MessageRule('msg_install_app', Severity.medium, 14, [
    'download the app', 'install the app', 'install this app', '.apk', 'apk file',
    'تحميل التطبيق', 'نزل التطبيق', 'حمل التطبيق', 'ثبت التطبيق', 'نزل البرنامج', 'ملف apk',
  ]),
  MessageRule('msg_secrecy', Severity.medium, 12, [
    "don't tell anyone", 'do not tell anyone', 'keep this secret', 'keep it confidential',
    'لا تخبر احد', 'لا تكول لاحد', 'لا تكلي لاحد', 'بسريه', 'بيني وبينك',
  ]),
  MessageRule('msg_otp_warning', Severity.positive, -15, [
    'do not share', "don't share", 'never share', 'never ask', 'will never ask',
    'لا تشارك', 'لا تعطي', 'لا تفصح', 'لا تشاركه', 'لا تعطيه', 'لن نطلب',
  ]),
];

/// Text normalised for matching, with a map back to original positions so
/// that matches can be highlighted in the text the user typed.
class _IndexedText {
  _IndexedText(String original) {
    final sb = StringBuffer();
    var pos = 0;
    for (final rune in original.runes) {
      final ch = String.fromCharCode(rune);
      final norm = FeatureExtractor.normalizeArabic(ch.toLowerCase());
      for (final unit in norm.codeUnits) {
        sb.writeCharCode(unit);
        map.add(pos);
      }
      pos += ch.length;
    }
    map.add(pos);
    text = sb.toString();
  }

  late final String text;
  final List<int> map = [];
}

final RegExp _latin = RegExp('[a-z]');

class MessageRuleEngine {
  MessageRuleEngine() {
    for (final rule in messageRules) {
      final patterns = <RegExp>[];
      for (final phrase in rule.phrases) {
        final norm = FeatureExtractor.normalizeArabic(phrase.toLowerCase());
        final escaped = RegExp.escape(norm);
        // English phrases need word boundaries ("pin" must not match "spinning").
        final pattern = _latin.hasMatch(norm)
            ? '(?<![a-z0-9])$escaped(?![a-z0-9])'
            : escaped;
        patterns.add(RegExp(pattern));
      }
      _compiled[rule] = patterns;
    }
  }

  final Map<MessageRule, List<RegExp>> _compiled = {};

  List<RuleMatch> evaluate(String original) {
    final idx = _IndexedText(original);
    final matches = <RuleMatch>[];
    _compiled.forEach((rule, patterns) {
      final spans = <(int, int)>[];
      String? first;
      for (var i = 0; i < patterns.length; i++) {
        for (final m in patterns[i].allMatches(idx.text)) {
          spans.add((idx.map[m.start], idx.map[m.end]));
          first ??= rule.phrases[i];
        }
      }
      if (spans.isNotEmpty) matches.add(RuleMatch(rule, spans, first!));
    });
    return matches;
  }

  /// Style based signals: SHOUTING and many exclamation marks.
  List<Finding> styleFindings(String text) {
    final f = <Finding>[];
    final letters = text.runes.where((r) => (r >= 65 && r <= 90) || (r >= 97 && r <= 122)).toList();
    if (letters.length >= 15) {
      final upper = letters.where((r) => r >= 65 && r <= 90).length;
      if (upper / letters.length > 0.5) {
        f.add(const Finding(code: 'msg_all_caps', severity: Severity.low, points: 6));
      }
    }
    if ('!'.allMatches(text).length >= 3 || text.contains('!!')) {
      f.add(const Finding(code: 'msg_exclamations', severity: Severity.low, points: 5));
    }
    return f;
  }
}
