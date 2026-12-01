// Educational content: scam types, examples and a quiz (Arabic + English).
import 'package:material_ui/material_ui.dart';

class Bi {
  const Bi(this.en, this.ar);
  final String en;
  final String ar;
  String of(String lang) => lang == 'ar' ? ar : en;
}

class ScamTip {
  const ScamTip({required this.icon, required this.color, required this.title,
      required this.description, required this.example, required this.protect});
  final IconData icon;
  final Color color;
  final Bi title;
  final Bi description;
  final Bi example;
  final List<Bi> protect;
}

const List<ScamTip> scamTips = [
  ScamTip(
    icon: Icons.phishing,
    color: Color(0xFFE53935),
    title: Bi('Phishing links (fake login pages)', 'روابط التصيّد (صفحات دخول مزيفة)'),
    description: Bi(
      'A message sends you to a page that copies Facebook, Instagram, your bank or e-mail. Whatever you type goes to the scammer.',
      'رسالة توديك لصفحة تقلّد فيسبوك أو انستغرام أو المصرف أو البريد. أي شي تكتبه يروح للمحتال.',
    ),
    example: Bi(
      'Your Instagram account will be deleted for copyright violation. Appeal here: instagram-help-center.site/appeal',
      'سيتم حذف حسابك في انستغرام بسبب انتهاك حقوق النشر. قدّم اعتراض عبر الرابط: instagram-help-center.site/appeal',
    ),
    protect: [
      Bi('Check the real domain: instagram.com, not instagram-help-center.site.', 'تأكد من النطاق الحقيقي: instagram.com مو instagram-help-center.site.'),
      Bi('Open the official app yourself instead of clicking links.', 'افتح التطبيق الرسمي بنفسك بدل ما تضغط على الروابط.'),
      Bi('Turn on two-factor authentication.', 'فعّل التحقق بخطوتين.'),
    ],
  ),
  ScamTip(
    icon: Icons.password,
    color: Color(0xFF8E24AA),
    title: Bi('Stealing your OTP / verification code', 'سرقة رمز التحقق (OTP)'),
    description: Bi(
      'The scammer tries to log into your WhatsApp, Telegram or bank account and asks you to send them the code you just received.',
      'المحتال يحاول يدخل على حسابك بالواتساب أو التلغرام أو المصرف ويطلب منك ترسله الرمز اللي وصلك.',
    ),
    example: Bi(
      'Hello, I sent you a 6-digit code by mistake, please send it back to me.',
      'هلو، دزيتلك رمز من 6 أرقام بالغلط، ممكن تدزه إلي؟',
    ),
    protect: [
      Bi('Never share a verification code with anyone — ever.', 'لا تشارك رمز التحقق مع أي أحد أبداً.'),
      Bi('Banks and telecom companies never ask for your code.', 'المصارف وشركات الاتصالات ما تطلب الرمز أبداً.'),
      Bi('Enable a PIN for WhatsApp two-step verification.', 'فعّل رمز PIN للتحقق بخطوتين بالواتساب.'),
    ],
  ),
  ScamTip(
    icon: Icons.card_giftcard,
    color: Color(0xFFF59E0B),
    title: Bi('Fake prizes & free credit', 'جوائز وهمية ورصيد مجاني'),
    description: Bi(
      'You are told you won a car, money or free internet from a telecom company — but first you must pay a fee or send recharge cards.',
      'يكولون لك ربحت سيارة أو فلوس أو إنترنت مجاني من شركة اتصالات — بس لازم تدفع رسوم أو ترسل كارتات أول.',
    ),
    example: Bi(
      'Congratulations! Your number won 10,000,000 IQD. To receive the prize send a 25,000 recharge card to 07701234567',
      'مبروك! رقمك ربح 10,000,000 دينار. لاستلام الجائزة ارسل كارت شحن 25 ألف إلى 07701234567',
    ),
    protect: [
      Bi("You can't win a contest you never entered.", 'ما تقدر تربح بمسابقة ما مشترك بيها.'),
      Bi('Real prizes never require a fee.', 'الجوائز الحقيقية ما تحتاج رسوم.'),
      Bi('Call the company only on its official number.', 'اتصل بالشركة على رقمها الرسمي فقط.'),
    ],
  ),
  ScamTip(
    icon: Icons.credit_card,
    color: Color(0xFF1E88E5),
    title: Bi('Bank & card fraud', 'احتيال المصارف والبطاقات'),
    description: Bi(
      'Messages pretending to be from your bank or card provider (MasterCard, Qi Card…) say your card is blocked and ask you to "update" your data.',
      'رسائل تدّعي إنها من مصرفك أو شركة البطاقة (ماستر كارد، كي كارد…) تكول بطاقتك موقوفة وتطلب "تحديث" بياناتك.',
    ),
    example: Bi(
      'Your card has been suspended due to unusual activity. Update your card details within 24 hours: qicard-verify.top',
      'تم ايقاف بطاقتك بسبب نشاط غير معتاد. حدّث بيانات البطاقة خلال 24 ساعة عبر الرابط: qicard-verify.top',
    ),
    protect: [
      Bi('Never enter card numbers or CVV from a link in a message.', 'لا تدخل رقم البطاقة أو CVV من رابط برسالة.'),
      Bi('Call the number printed on the back of your card.', 'اتصل بالرقم المطبوع على ظهر بطاقتك.'),
    ],
  ),
  ScamTip(
    icon: Icons.local_shipping,
    color: Color(0xFF00897B),
    title: Bi('Fake parcel delivery', 'توصيل طرود وهمي'),
    description: Bi(
      'A "courier" says your parcel is waiting and asks for a tiny fee. The goal is your card number.',
      '"شركة توصيل" تكول طردك ينتظر وتطلب رسوم بسيطة. الهدف رقم بطاقتك.',
    ),
    example: Bi(
      'DHL: Your parcel is held at customs. Pay the \$1.99 fee: dhl-redelivery.xyz',
      'DHL: شحنتك محجوزة بالجمارك. ادفع رسوم 1.99\$ عبر الرابط: dhl-redelivery.xyz',
    ),
    protect: [
      Bi('Track parcels only on the official courier website.', 'تابع الطرود من موقع شركة الشحن الرسمي فقط.'),
      Bi('Ask yourself: did I order anything?', 'اسأل نفسك: آني طالب شي؟'),
    ],
  ),
  ScamTip(
    icon: Icons.family_restroom,
    color: Color(0xFFD81B60),
    title: Bi('"Hi mum, this is my new number"', '"ماما هذا رقمي الجديد"'),
    description: Bi(
      'Someone pretends to be your son, daughter or friend with a new number and urgently needs money.',
      'شخص يدّعي إنه ابنك أو بنتك أو صديقك برقم جديد ويحتاج فلوس بسرعة.',
    ),
    example: Bi(
      "Hi mum, my phone broke, this is my new number. Can you transfer me 200,000 dinars? I can't talk now.",
      'ماما هذا رقمي الجديد تلفوني انكسر، ممكن تحولين لي 200 ألف ضروري؟ ما أكدر أحچي هسه.',
    ),
    protect: [
      Bi('Call the person on their old number before sending anything.', 'اتصل بالشخص على رقمه القديم قبل ما ترسل أي شي.'),
      Bi('Ask a question only the real person would know.', 'اسأله سؤال ما يعرف جوابه غير الشخص الحقيقي.'),
    ],
  ),
  ScamTip(
    icon: Icons.trending_up,
    color: Color(0xFF43A047),
    title: Bi('Investment, crypto & easy-job scams', 'احتيال الاستثمار والعملات الرقمية والشغل السهل'),
    description: Bi(
      'Promises of guaranteed daily profits or money for "liking videos". After small payouts they ask for a big deposit.',
      'وعود بأرباح يومية مضمونة أو فلوس مقابل "لايكات". بعد أرباح بسيطة يطلبون إيداع كبير.',
    ),
    example: Bi(
      'Earn \$300 daily from home! Guaranteed profit with our crypto trading bot. Contact our manager on Telegram.',
      'اربح 300\$ يومياً من البيت! ربح مضمون مع بوت تداول العملات الرقمية. راسل المدير على التلغرام.',
    ),
    protect: [
      Bi('Guaranteed profit does not exist.', 'ماكو شي اسمه ربح مضمون.'),
      Bi('Never pay to get a job.', 'لا تدفع فلوس حتى تحصل شغل.'),
    ],
  ),
  ScamTip(
    icon: Icons.qr_code_2,
    color: Color(0xFF5E35B1),
    title: Bi('QR code scams (quishing)', 'احتيال رموز QR'),
    description: Bi(
      'Fake QR stickers on posters, parking meters or flyers lead to phishing pages or payment pages.',
      'ملصقات QR مزيفة على الإعلانات أو المنشورات توديك لصفحات تصيّد أو دفع.',
    ),
    example: Bi(
      'A QR code that opens http://192.168.4.20/pay/parking.php',
      'رمز QR يفتح http://192.168.4.20/pay/parking.php',
    ),
    protect: [
      Bi('Scan QR codes with ScamGuard first to see the real link.', 'امسح رموز QR بـ ScamGuard أول حتى تشوف الرابط الحقيقي.'),
      Bi('Check whether the sticker was placed over another one.', 'تأكد إذا الملصق ملصوق فوك ملصق ثاني.'),
    ],
  ),
  ScamTip(
    icon: Icons.android,
    color: Color(0xFF6D4C41),
    title: Bi('Fake apps (APK files)', 'تطبيقات مزيفة (ملفات APK)'),
    description: Bi(
      'You are asked to install an app from a link ("wedding invitation", "bank update", "free internet"). It reads your SMS codes and steals your accounts.',
      'يطلبون منك تنزّل تطبيق من رابط ("دعوة عرس"، "تحديث المصرف"، "نت مجاني"). التطبيق يقرأ رسائلك ويسرق حساباتك.',
    ),
    example: Bi(
      'Download the new app to get free internet: free-net-iq.click/app.apk',
      'نزّل التطبيق الجديد حتى تحصل إنترنت مجاني: free-net-iq.click/app.apk',
    ),
    protect: [
      Bi('Install apps only from Google Play or the App Store.', 'نزّل التطبيقات من Google Play أو App Store فقط.'),
      Bi('Never allow "install unknown apps" for a link from a message.', 'لا تسمح "بتثبيت تطبيقات غير معروفة" لرابط من رسالة.'),
    ],
  ),
  ScamTip(
    icon: Icons.account_balance,
    color: Color(0xFF3949AB),
    title: Bi('Fake grants & government offers', 'منح وعروض حكومية وهمية'),
    description: Bi(
      'Links to "register for a grant", "social welfare salary" or "student grant" collect your ID, phone number and codes.',
      'روابط "التسجيل على المنحة" أو "راتب الرعاية" أو "منحة الطلبة" تجمع هويتك ورقمك ورموزك.',
    ),
    example: Bi(
      'Registration for the student grant is now open. Fill in your details here: student-grant-iq.web.app',
      'تم فتح التسجيل على منحة الطلبة. املأ معلوماتك عبر الرابط: student-grant-iq.web.app',
    ),
    protect: [
      Bi('Official sites end with .gov.iq — check the address.', 'المواقع الرسمية تنتهي بـ .gov.iq — تأكد من العنوان.'),
      Bi('Follow announcements only from official pages and news.', 'تابع الإعلانات من الصفحات الرسمية والأخبار فقط.'),
    ],
  ),
];

class QuizItem {
  const QuizItem(this.text, this.isScam, this.explanation);
  final Bi text;
  final bool isScam;
  final Bi explanation;
}

const List<QuizItem> quizItems = [
  QuizItem(
    Bi('Congratulations! Your number won 5,000,000 IQD in our annual draw. To receive it, send a 25,000 recharge card to 07701234567',
        'مبروك! رقمك ربح 5,000,000 دينار بالسحب السنوي. لاستلام الجائزة ارسل كارت شحن 25 ألف إلى 07701234567'),
    true,
    Bi('Fake prize + asking for recharge cards = classic scam.', 'جائزة وهمية + طلب كارتات شحن = احتيال معروف.'),
  ),
  QuizItem(
    Bi('Your WhatsApp code: 482-913. Do not share this code with anyone.',
        'رمز واتساب الخاص بك: 482-913. لا تشارك هذا الرمز مع أي أحد.'),
    false,
    Bi('A genuine code message that warns you not to share it. Just never forward the code.',
        'رسالة رمز حقيقية تحذرك من مشاركته. فقط لا ترسل الرمز لأي أحد.'),
  ),
  QuizItem(
    Bi('Your card has been suspended due to suspicious activity. Update your details now: qicard-update.top/login',
        'تم تعليق بطاقتك بسبب نشاط مشبوه. حدّث بياناتك الآن عبر الرابط: qicard-update.top/login'),
    true,
    Bi('Threat + urgency + a fake ".top" domain that imitates Qi Card.', 'تهديد + استعجال + نطاق ".top" مزيف يقلّد كي كارد.'),
  ),
  QuizItem(
    Bi("Hi, I'm running 10 minutes late to the lecture, save me a seat please 🙏",
        'هلو، راح أتأخر 10 دقايق على المحاضرة، احجزلي مكان رجاءً 🙏'),
    false,
    Bi('A normal personal message: no link, no request for money or data.', 'رسالة شخصية طبيعية: ماكو رابط ولا طلب فلوس أو بيانات.'),
  ),
  QuizItem(
    Bi("Mum, this is my new number, my phone broke. Transfer me 200,000 dinars urgently, I can't talk now.",
        'ماما هذا رقمي الجديد، تلفوني انكسر. حوليلي 200 ألف دينار ضروري، ما أكدر أحچي هسه.'),
    true,
    Bi('New number + urgent money + "can\'t talk" = impersonation scam. Call the old number!',
        'رقم جديد + فلوس مستعجلة + "ما أكدر أحچي" = انتحال شخصية. اتصل على الرقم القديم!'),
  ),
  QuizItem(
    Bi('DHL: Your parcel is held at customs. Pay the \$1.99 delivery fee within 24 hours: dhl-redelivery.xyz',
        'DHL: شحنتك محجوزة بالجمارك. ادفع رسوم توصيل 1.99\$ خلال 24 ساعة: dhl-redelivery.xyz'),
    true,
    Bi('Small fee + urgency + a domain that is not dhl.com.', 'رسوم بسيطة + استعجال + نطاق مو dhl.com.'),
  ),
  QuizItem(
    Bi('Your order #4521 has been delivered. Enjoy your meal! Rate your order in the app.',
        'تم توصيل طلبك رقم 4521. بالعافية! قيّم طلبك من التطبيق.'),
    false,
    Bi('An expected notification that sends you to the official app, not to a link.',
        'إشعار متوقع يوجهك للتطبيق الرسمي مو لرابط.'),
  ),
  QuizItem(
    Bi('Earn \$300 daily from home! Just like videos on TikTok. Message our manager on Telegram.',
        'اربح 300\$ يومياً من البيت! بس سوي لايكات على فيديوهات تيك توك. راسل المدير على التلغرام.'),
    true,
    Bi('Easy money for simple tasks always ends with a request for a deposit.', 'الفلوس السهلة مقابل مهام بسيطة دائماً تنتهي بطلب إيداع.'),
  ),
  QuizItem(
    Bi('Registration for the 2026 student grant is open. Fill in your information through the link: student-grant-iq.web.app',
        'تم فتح التسجيل على منحة الطلبة 2026. املأ معلوماتك عبر الرابط: student-grant-iq.web.app'),
    true,
    Bi('Government services use .gov.iq domains, not free hosting like web.app.', 'الخدمات الحكومية تستخدم نطاقات .gov.iq مو استضافة مجانية مثل web.app.'),
  ),
  QuizItem(
    Bi('Your appointment at the dental clinic is confirmed for Sunday at 10:00 AM. Reply C to cancel.',
        'تم تأكيد موعدك بعيادة الأسنان يوم الأحد الساعة 10 صباحاً. للإلغاء أرسل C.'),
    false,
    Bi('A simple reminder without links, money or codes.', 'تذكير بسيط بدون روابط أو فلوس أو رموز.'),
  ),
];

/// Ready-made examples for the scan screen.
const List<Bi> messageExamples = [
  Bi('URGENT: Your bank account has been suspended due to unusual activity. Verify your identity now at http://secure-bank-verify.xyz/login or your account will be closed!',
      'عاجل: تم تعليق حسابك المصرفي بسبب نشاط غير معتاد. أكد هويتك الآن عبر الرابط http://secure-bank-verify.xyz/login وإلا سيتم إغلاق حسابك!'),
  Bi('Congratulations! You have won a \$1000 Amazon gift card. Claim your prize here: bit.ly/3xYzAbc',
      'مبروك! لقد ربحت جائزة 1,000,000 دينار من زين كاش. لاستلام جائزتك ارسل الرمز الذي وصلك على الرقم 07801234567'),
  Bi('Hey, are we still meeting at the library at 4? I will bring the notes for the exam.',
      'هلو حبيبي، نلتقي بالمكتبة الساعة 4؟ راح أجيب الملخصات مال الامتحان.'),
];

const List<String> linkExamples = [
  'http://paypa1-secure-login.top/account/verify',
  'https://www.google.com/search?q=weather',
  'http://192.168.10.5/bank/login.php',
  'https://apple-id-support.web.app/unlock',
];
