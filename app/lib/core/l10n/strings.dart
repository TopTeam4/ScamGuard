// Arabic / English translations.
import 'package:flutter/widgets.dart';

const Map<String, Map<String, String>> _strings = {
  // ------------------------------------------------------------------ app
  'app_name': {'en': 'ScamGuard AI', 'ar': 'ScamGuard AI'},
  'app_tagline': {
    'en': 'AI-powered scam & malicious link detector',
    'ar': 'كاشف الاحتيال والروابط الخبيثة بالذكاء الاصطناعي',
  },
  'nav_home': {'en': 'Home', 'ar': 'الرئيسية'},
  'nav_history': {'en': 'History', 'ar': 'السجل'},
  'nav_learn': {'en': 'Learn', 'ar': 'تعلّم'},
  'nav_settings': {'en': 'Settings', 'ar': 'الإعدادات'},
  'cancel': {'en': 'Cancel', 'ar': 'إلغاء'},
  'confirm': {'en': 'Confirm', 'ar': 'تأكيد'},
  'delete': {'en': 'Delete', 'ar': 'حذف'},
  'undo': {'en': 'Undo', 'ar': 'تراجع'},
  'close': {'en': 'Close', 'ar': 'إغلاق'},

  // ----------------------------------------------------------------- home
  'home_greeting': {'en': 'Stay safe from scams', 'ar': 'خلّيك بأمان من الاحتيال'},
  'home_sub': {
    'en': 'Check any suspicious message, link or QR code before you trust it.',
    'ar': 'افحص أي رسالة أو رابط أو رمز QR مشبوه قبل ما تثق بيه.',
  },
  'action_scan_message': {'en': 'Check a message', 'ar': 'فحص رسالة'},
  'action_desc_message': {'en': 'SMS, WhatsApp, e-mail…', 'ar': 'SMS، واتساب، بريد…'},
  'action_scan_link': {'en': 'Check a link', 'ar': 'فحص رابط'},
  'action_desc_link': {'en': 'Websites & short links', 'ar': 'المواقع والروابط المختصرة'},
  'action_scan_qr': {'en': 'Scan QR code', 'ar': 'مسح رمز QR'},
  'action_desc_qr': {'en': 'Use your camera', 'ar': 'باستخدام الكاميرا'},
  'action_paste': {'en': 'Paste & check', 'ar': 'لصق وفحص'},
  'action_desc_paste': {'en': 'Analyze what you copied', 'ar': 'افحص النص المنسوخ'},
  'clipboard_empty': {'en': 'The clipboard is empty', 'ar': 'الحافظة فارغة'},
  'home_stats_title': {'en': 'Your protection', 'ar': 'إحصائيات الحماية'},
  'stat_total': {'en': 'Scans', 'ar': 'عمليات الفحص'},
  'stat_dangerous': {'en': 'Dangerous', 'ar': 'خطيرة'},
  'stat_suspicious': {'en': 'Suspicious', 'ar': 'مشبوهة'},
  'stat_safe': {'en': 'Safe', 'ar': 'آمنة'},
  'home_recent': {'en': 'Recent scans', 'ar': 'آخر عمليات الفحص'},
  'home_see_all': {'en': 'See all', 'ar': 'عرض الكل'},
  'home_empty': {
    'en': 'No scans yet. Try checking a message or a link.',
    'ar': 'ماكو عمليات فحص بعد. جرّب تفحص رسالة أو رابط.',
  },
  'home_tip_title': {'en': 'Tip of the day', 'ar': 'نصيحة اليوم'},
  'protected_by': {'en': 'On-device AI • Works offline', 'ar': 'ذكاء اصطناعي على الجهاز • يعمل بدون إنترنت'},

  // ----------------------------------------------------------------- scan
  'scan_title_message': {'en': 'Check a message', 'ar': 'فحص رسالة'},
  'scan_title_link': {'en': 'Check a link', 'ar': 'فحص رابط'},
  'scan_hint_message': {
    'en': 'Paste or type the message you received…',
    'ar': 'الصق أو اكتب الرسالة اللي وصلتك…',
  },
  'scan_hint_link': {
    'en': 'Paste the link, e.g. bit.ly/abc or https://…',
    'ar': 'الصق الرابط، مثل bit.ly/abc أو https://…',
  },
  'scan_button': {'en': 'Analyze now', 'ar': 'افحص الآن'},
  'scan_paste': {'en': 'Paste', 'ar': 'لصق'},
  'scan_clear': {'en': 'Clear', 'ar': 'مسح'},
  'scan_examples': {'en': 'Try an example', 'ar': 'جرّب مثال'},
  'scan_empty_error': {'en': 'Please enter some text first', 'ar': 'اكتب أو الصق نص أولاً'},
  'scan_privacy': {
    'en': 'The analysis runs on your phone. Your message is never uploaded.',
    'ar': 'التحليل يتم على جهازك. رسالتك ما تنرفع لأي سيرفر.',
  },
  'analyzing': {'en': 'Analyzing…', 'ar': 'جاري التحليل…'},

  // --------------------------------------------------------------- result
  'result_title': {'en': 'Analysis result', 'ar': 'نتيجة الفحص'},
  'level_safe': {'en': 'Looks safe', 'ar': 'يبدو آمناً'},
  'level_suspicious': {'en': 'Suspicious', 'ar': 'مشبوه'},
  'level_dangerous': {'en': 'Dangerous', 'ar': 'خطير'},
  'level_safe_desc': {
    'en': 'No strong signs of a scam were found. Stay careful anyway.',
    'ar': 'ما لقينا علامات احتيال قوية. بس ابقَ حذر دائماً.',
  },
  'level_suspicious_desc': {
    'en': 'Some warning signs were found. Do not click links or share information until you verify the sender.',
    'ar': 'لقينا بعض العلامات المقلقة. لا تفتح الروابط ولا تشارك معلومات قبل ما تتأكد من المرسل.',
  },
  'level_dangerous_desc': {
    'en': 'This is very likely a scam or a malicious link. Do not open it and do not reply.',
    'ar': 'على الأغلب هذا احتيال أو رابط خبيث. لا تفتحه ولا ترد عليه.',
  },
  'risk_score': {'en': 'Risk score', 'ar': 'درجة الخطورة'},
  'result_category': {'en': 'Scam type', 'ar': 'نوع الاحتيال'},
  'result_reasons': {'en': 'Why this verdict?', 'ar': 'ليش هذه النتيجة؟'},
  'result_no_reasons': {'en': 'No warning signs detected.', 'ar': 'ما تم اكتشاف أي علامات تحذيرية.'},
  'result_ai_title': {'en': 'AI model analysis', 'ar': 'تحليل نموذج الذكاء الاصطناعي'},
  'ai_safe': {'en': 'Safe', 'ar': 'آمن'},
  'ai_spam': {'en': 'Spam', 'ar': 'إعلان مزعج'},
  'ai_scam': {'en': 'Scam', 'ar': 'احتيال'},
  'ai_keywords': {'en': 'Words that raised suspicion', 'ar': 'كلمات زادت الشك'},
  'ai_not_reliable': {
    'en': 'The text model mainly understands English. Arabic text is analyzed by expert rules and the link model.',
    'ar': 'نموذج النصوص مدرّب على الإنكليزي، فالنص العربي يتحلل بالقواعد الخبيرة ونموذج الروابط.',
  },
  'result_links': {'en': 'Links found', 'ar': 'الروابط الموجودة'},
  'link_ai': {'en': 'AI: {p}% malicious', 'ar': 'الذكاء الاصطناعي: {p}% خبيث'},
  'result_actions': {'en': 'What should you do?', 'ar': 'شنو لازم تسوي؟'},
  'result_text': {'en': 'Analyzed text', 'ar': 'النص المفحوص'},
  'result_share': {'en': 'Share report', 'ar': 'مشاركة التقرير'},
  'result_copy': {'en': 'Copy report', 'ar': 'نسخ التقرير'},
  'result_copied': {'en': 'Report copied', 'ar': 'تم نسخ التقرير'},
  'result_online_title': {'en': 'Deep online check', 'ar': 'فحص أونلاين متقدم'},
  'online_desc': {
    'en': 'Checks the domain age (RDAP) and reveals where short links really go. Only the domain name is sent.',
    'ar': 'يفحص عمر النطاق (RDAP) ويكشف وين توديك الروابط المختصرة. يُرسل اسم النطاق فقط.',
  },
  'online_running': {'en': 'Checking domain age and redirects…', 'ar': 'جاري فحص عمر النطاق والتحويلات…'},
  'online_done': {'en': 'Online check completed', 'ar': 'اكتمل الفحص الأونلاين'},
  'online_run': {'en': 'Run online check', 'ar': 'تشغيل الفحص الأونلاين'},
  'online_nothing': {
    'en': 'No extra information was found online (offline or unknown domain).',
    'ar': 'ما لقينا معلومات إضافية (ماكو إنترنت أو النطاق غير معروف).',
  },
  'domain_age': {'en': 'Domain age: {days} days', 'ar': 'عمر النطاق: {days} يوم'},
  'expanded_to': {'en': 'Real destination: {target}', 'ar': 'الوجهة الحقيقية: {target}'},
  'source_ai': {'en': 'AI', 'ar': 'ذكاء اصطناعي'},
  'source_rules': {'en': 'Rule', 'ar': 'قاعدة'},
  'source_online': {'en': 'Online', 'ar': 'أونلاين'},
  'scan_another': {'en': 'Scan another', 'ar': 'فحص جديد'},
  'report_header': {'en': 'ScamGuard AI report', 'ar': 'تقرير ScamGuard AI'},
  'report_verdict': {'en': 'Verdict', 'ar': 'النتيجة'},
  'trusted_badge': {'en': 'Trusted', 'ar': 'موثوق'},

  'rec_dangerous_1': {'en': 'Do not open the link or download anything.', 'ar': 'لا تفتح الرابط ولا تنزّل أي شي.'},
  'rec_dangerous_2': {
    'en': 'Never share verification codes (OTP), passwords or card details.',
    'ar': 'لا تشارك رمز التحقق (OTP) أو الرقم السري أو معلومات البطاقة أبداً.',
  },
  'rec_dangerous_3': {'en': 'Block the sender and report the message.', 'ar': 'احظر المرسل وبلّغ عن الرسالة.'},
  'rec_dangerous_4': {
    'en': 'If you already entered data, change your password and call your bank immediately.',
    'ar': 'إذا دخلت معلوماتك، غيّر كلمة المرور واتصل بالمصرف فوراً.',
  },
  'rec_suspicious_1': {
    'en': 'Verify the sender through an official channel (official app or phone number).',
    'ar': 'تأكد من المرسل عن طريق قناة رسمية (التطبيق الرسمي أو رقم الشركة).',
  },
  'rec_suspicious_2': {
    'en': "Don't click the link — type the official website address yourself.",
    'ar': 'لا تضغط على الرابط — اكتب عنوان الموقع الرسمي بنفسك.',
  },
  'rec_suspicious_3': {
    'en': 'Be careful with any request for money, codes or personal data.',
    'ar': 'انتبه لأي طلب فلوس أو رموز أو معلومات شخصية.',
  },
  'rec_safe_1': {'en': 'No strong warning signs, but always stay alert.', 'ar': 'ماكو علامات خطر قوية، بس خليك منتبه دائماً.'},
  'rec_safe_2': {
    'en': 'Never share OTP codes, even with someone claiming to be your bank or telecom company.',
    'ar': 'لا تشارك رمز OTP حتى لو واحد يدّعي إنه من المصرف أو شركة الاتصالات.',
  },

  // ----------------------------------------------------------- categories
  'cat_banking': {'en': 'Banking / card fraud', 'ar': 'احتيال مصرفي / بطاقات'},
  'cat_account': {'en': 'Account phishing (fake login)', 'ar': 'تصيّد حسابات (تسجيل دخول مزيف)'},
  'cat_delivery': {'en': 'Fake delivery / parcel', 'ar': 'شحنة / توصيل مزيف'},
  'cat_government': {'en': 'Fake government / fines', 'ar': 'جهة حكومية / غرامات مزيفة'},
  'cat_telecom': {'en': 'Telecom / free credit scam', 'ar': 'احتيال اتصالات / رصيد مجاني'},
  'cat_prize': {'en': 'Fake prize / lottery', 'ar': 'جائزة / سحب وهمي'},
  'cat_job': {'en': 'Fake job offer', 'ar': 'عرض عمل وهمي'},
  'cat_investment': {'en': 'Investment / crypto scam', 'ar': 'احتيال استثمار / عملات رقمية'},
  'cat_impersonation': {'en': 'Impersonation (relative / friend)', 'ar': 'انتحال شخصية (قريب / صديق)'},
  'cat_shopping': {'en': 'Shopping / marketplace scam', 'ar': 'احتيال تسوق / بيع وشراء'},
  'cat_business': {'en': 'Business e-mail scam', 'ar': 'احتيال بريد الأعمال'},
  'cat_charity': {'en': 'Fake charity / health', 'ar': 'تبرعات / صحة مزيفة'},
  'cat_phishing': {'en': 'Phishing link', 'ar': 'رابط تصيّد'},
  'cat_malware': {'en': 'Malware download', 'ar': 'تنزيل برنامج خبيث'},

  // ------------------------------------------------------------- findings
  'f_ai_message_scam_t': {'en': 'AI model: scam message ({p}%)', 'ar': 'الذكاء الاصطناعي: رسالة احتيال ({p}%)'},
  'f_ai_message_scam_d': {
    'en': 'Our machine-learning model, trained on 44,000+ real messages, classified this text as a scam with {p}% confidence.',
    'ar': 'نموذج تعلّم الآلة المدرّب على أكثر من 44 ألف رسالة حقيقية صنّف النص كاحتيال بنسبة ثقة {p}%.',
  },
  'f_ai_message_spam_t': {'en': 'AI model: advertising spam ({p}%)', 'ar': 'الذكاء الاصطناعي: إعلان مزعج ({p}%)'},
  'f_ai_message_spam_d': {
    'en': 'The model thinks this is an unwanted promotional message.',
    'ar': 'النموذج يعتبرها رسالة ترويجية غير مرغوب بيها.',
  },
  'f_ai_message_safe_t': {'en': 'AI model: normal message ({p}%)', 'ar': 'الذكاء الاصطناعي: رسالة طبيعية ({p}%)'},
  'f_ai_message_safe_d': {
    'en': 'The wording of this message resembles normal, legitimate messages.',
    'ar': 'صياغة الرسالة تشبه الرسائل الطبيعية والموثوقة.',
  },
  'f_ai_language_limited_t': {'en': 'Analyzed with expert rules', 'ar': 'تم التحليل بالقواعد الخبيرة'},
  'f_ai_language_limited_d': {
    'en': 'The text AI model was trained on English, so this message was analyzed mainly by our Arabic/English expert rules and the link AI model.',
    'ar': 'نموذج النصوص مدرّب على الإنكليزي، لذلك تم تحليل الرسالة بالقواعد الخبيرة (عربي/إنكليزي) ونموذج الروابط.',
  },
  'f_ai_url_malicious_t': {'en': 'AI model: malicious link ({p}%)', 'ar': 'الذكاء الاصطناعي: رابط خبيث ({p}%)'},
  'f_ai_url_malicious_d': {
    'en': 'The URL model (trained on 360,000+ links) found patterns typical of phishing and malware links.',
    'ar': 'نموذج الروابط (مدرّب على أكثر من 360 ألف رابط) لقى أنماط تشبه روابط التصيّد والبرامج الخبيثة.',
  },
  'f_ai_url_benign_t': {'en': 'AI model: link structure looks normal ({p}%)', 'ar': 'الذكاء الاصطناعي: بنية الرابط طبيعية ({p}%)'},
  'f_ai_url_benign_d': {
    'en': 'The structure of this address resembles legitimate websites.',
    'ar': 'بنية العنوان تشبه المواقع الشرعية.',
  },
  'f_url_script_scheme_t': {'en': 'Dangerous "{scheme}:" link', 'ar': 'رابط خطير من نوع "{scheme}:"'},
  'f_url_script_scheme_d': {'en': 'This kind of link can run code directly. Never open it.', 'ar': 'هذا النوع من الروابط يقدر يشغّل كود مباشرة. لا تفتحه أبداً.'},
  'f_url_invalid_t': {'en': 'Unrecognized address', 'ar': 'عنوان غير مفهوم'},
  'f_url_invalid_d': {'en': 'This does not look like a valid web address.', 'ar': 'هذا ما يبدو عنوان موقع صحيح.'},
  'f_url_ip_host_t': {'en': 'Uses a raw IP address', 'ar': 'يستخدم عنوان IP بدل اسم موقع'},
  'f_url_ip_host_d': {
    'en': 'Legitimate companies use domain names, not numbers like {host}.',
    'ar': 'الشركات الحقيقية تستخدم أسماء مواقع، مو أرقام مثل {host}.',
  },
  'f_url_at_symbol_t': {'en': "Hides the real site with '@'", 'ar': "يخفي الموقع الحقيقي بعلامة '@'"},
  'f_url_at_symbol_d': {
    'en': "The browser ignores everything before '@' — the real destination is {host}.",
    'ar': "المتصفح يتجاهل كل شي قبل '@' — الوجهة الحقيقية هي {host}.",
  },
  'f_url_homograph_t': {'en': 'Look-alike characters', 'ar': 'أحرف مشابهة (خداع بصري)'},
  'f_url_homograph_d': {
    'en': 'The domain uses special characters that can imitate a real brand: {host}.',
    'ar': 'النطاق يستخدم أحرف خاصة تقلّد اسم شركة حقيقية: {host}.',
  },
  'f_url_brand_impersonation_t': {'en': 'Pretends to be {brand}', 'ar': 'ينتحل اسم {brand}'},
  'f_url_brand_impersonation_d': {
    'en': 'The link uses the name {brand} but the real domain is {domain}, which does not belong to {brand}.',
    'ar': 'الرابط يستخدم اسم {brand} بس النطاق الحقيقي هو {domain} وهو مو تابع لـ {brand}.',
  },
  'f_url_typosquat_t': {'en': 'Misspelled copy of {brand}', 'ar': 'نسخة مزوّرة من اسم {brand}'},
  'f_url_typosquat_d': {
    'en': '{domain} imitates {brand} with a tiny spelling change — a classic phishing trick.',
    'ar': '{domain} يقلّد {brand} بتغيير بسيط بالحروف — حيلة تصيّد معروفة.',
  },
  'f_url_brand_in_path_t': {'en': 'Uses the {brand} name on an unrelated site', 'ar': 'يستخدم اسم {brand} على موقع غريب'},
  'f_url_brand_in_path_d': {
    'en': 'The page address mentions {brand}, but the site {domain} is not owned by {brand}.',
    'ar': 'عنوان الصفحة يذكر {brand} بس الموقع {domain} مو مملوك لـ {brand}.',
  },
  'f_url_shortener_t': {'en': 'Shortened link', 'ar': 'رابط مختصر'},
  'f_url_shortener_d': {
    'en': 'Short links ({host}) hide the real destination. Use the online check to reveal it.',
    'ar': 'الروابط المختصرة ({host}) تخفي الوجهة الحقيقية. استخدم الفحص الأونلاين لكشفها.',
  },
  'f_url_suspicious_tld_t': {'en': 'High-risk domain ending ({tld})', 'ar': 'امتداد نطاق عالي الخطورة ({tld})'},
  'f_url_suspicious_tld_d': {
    'en': 'Cheap domain endings like {tld} are frequently used for scam sites.',
    'ar': 'الامتدادات الرخيصة مثل {tld} تُستخدم كثير لمواقع الاحتيال.',
  },
  'f_url_free_hosting_t': {'en': 'Free hosting service', 'ar': 'استضافة مجانية'},
  'f_url_free_hosting_d': {
    'en': 'The page is hosted on {host}, where anyone can create a site in minutes — often abused for phishing.',
    'ar': 'الصفحة مستضافة على {host} وأي شخص يقدر يسوي موقع بيها بدقائق — تُستغل كثير للتصيّد.',
  },
  'f_url_many_subdomains_t': {'en': 'Too many sub-domains', 'ar': 'نطاقات فرعية كثيرة'},
  'f_url_many_subdomains_d': {
    'en': 'Long chains of sub-domains ({count}) make fake addresses look official.',
    'ar': 'سلسلة نطاقات فرعية طويلة ({count}) تخلي العنوان المزيف يبين رسمي.',
  },
  'f_url_many_hyphens_t': {'en': 'Many hyphens in the domain', 'ar': 'شرطات كثيرة بالنطاق'},
  'f_url_many_hyphens_d': {
    'en': 'Names like secure-login-update are typical of phishing.',
    'ar': 'أسماء مثل secure-login-update شائعة بمواقع التصيّد.',
  },
  'f_url_port_t': {'en': 'Unusual port number', 'ar': 'رقم منفذ غير معتاد'},
  'f_url_port_d': {'en': "Normal websites don't put a port number in the address.", 'ar': 'المواقع الطبيعية ما تحط رقم منفذ بالعنوان.'},
  'f_url_no_https_t': {'en': 'Not encrypted (HTTP)', 'ar': 'غير مشفّر (HTTP)'},
  'f_url_no_https_d': {'en': 'Data sent to this page is not protected. Never enter passwords here.', 'ar': 'البيانات المرسلة لهذه الصفحة غير محمية. لا تدخل كلمات مرور بيها.'},
  'f_url_dangerous_file_t': {'en': 'Downloads an app / program ({ext})', 'ar': 'ينزّل تطبيق / برنامج ({ext})'},
  'f_url_dangerous_file_d': {
    'en': 'The link downloads an executable file. Fake apps (APK) are used to steal bank data and messages.',
    'ar': 'الرابط ينزّل ملف تنفيذي. التطبيقات المزيفة (APK) تُستخدم لسرقة بيانات المصارف والرسائل.',
  },
  'f_url_archive_file_t': {'en': 'Downloads a compressed file ({ext})', 'ar': 'ينزّل ملف مضغوط ({ext})'},
  'f_url_archive_file_d': {'en': 'Archives can hide malware.', 'ar': 'الملفات المضغوطة ممكن تخفي برامج خبيثة.'},
  'f_url_sensitive_words_t': {'en': 'Sensitive words in the link', 'ar': 'كلمات حساسة بالرابط'},
  'f_url_sensitive_words_d': {'en': 'The address contains words like: {words}.', 'ar': 'العنوان يحتوي كلمات مثل: {words}.'},
  'f_url_very_long_t': {'en': 'Unusually long link', 'ar': 'رابط طويل بشكل غير طبيعي'},
  'f_url_very_long_d': {'en': 'Very long links ({length} characters) are used to hide the real address.', 'ar': 'الروابط الطويلة جداً ({length} حرف) تُستخدم لإخفاء العنوان الحقيقي.'},
  'f_url_redirect_param_t': {'en': 'Contains another address inside', 'ar': 'يحتوي عنوان ثاني بداخله'},
  'f_url_redirect_param_d': {'en': 'The link may redirect you to a different website.', 'ar': 'الرابط ممكن يحوّلك لموقع ثاني.'},
  'f_url_trusted_domain_t': {'en': 'Known legitimate domain', 'ar': 'نطاق شرعي معروف'},
  'f_url_trusted_domain_d': {'en': '{domain} belongs to a well-known service.', 'ar': '{domain} تابع لخدمة معروفة وموثوقة.'},
  'f_online_expanded_t': {'en': 'Short link revealed', 'ar': 'تم كشف الرابط المختصر'},
  'f_online_expanded_d': {'en': 'This short link actually leads to: {target}', 'ar': 'هذا الرابط المختصر يوديك فعلياً إلى: {target}'},
  'f_online_new_domain_t': {'en': 'Domain created only {days} days ago', 'ar': 'النطاق مسجّل قبل {days} يوم فقط'},
  'f_online_new_domain_d': {'en': 'Brand-new domains are a strong sign of a scam site.', 'ar': 'النطاقات الجديدة جداً علامة قوية على موقع احتيال.'},
  'f_online_young_domain_t': {'en': 'Recently registered domain ({days} days)', 'ar': 'نطاق مسجّل حديثاً ({days} يوم)'},
  'f_online_young_domain_d': {'en': 'The website is less than 6 months old.', 'ar': 'عمر الموقع أقل من 6 أشهر.'},
  'f_online_old_domain_t': {'en': 'Domain is {years}+ years old', 'ar': 'عمر النطاق أكثر من {years} سنة'},
  'f_online_old_domain_d': {'en': 'Long-lived domains are less likely to be throw-away scam sites.', 'ar': 'النطاقات القديمة احتمال قليل تكون مواقع احتيال مؤقتة.'},
  'f_msg_credential_request_t': {'en': 'Asks for your codes or card details', 'ar': 'يطلب رموزك أو معلومات بطاقتك'},
  'f_msg_credential_request_d': {
    'en': 'Asking for OTP codes, passwords or card numbers ("{phrase}") is the #1 sign of fraud. Real banks and companies never ask for them.',
    'ar': 'طلب رمز التحقق أو الرقم السري أو رقم البطاقة ("{phrase}") هو أول علامة احتيال. المصارف والشركات الحقيقية ما تطلبها أبداً.',
  },
  'f_msg_sensitive_terms_t': {'en': 'Mentions secret codes or passwords', 'ar': 'يذكر رموز سرية أو كلمات مرور'},
  'f_msg_sensitive_terms_d': {
    'en': 'The message talks about "{phrase}". Never share such codes with anyone.',
    'ar': 'الرسالة تتكلم عن "{phrase}". لا تشارك هيچ رموز مع أي أحد.',
  },
  'f_msg_prize_t': {'en': 'Promises a prize or reward', 'ar': 'يوعدك بجائزة أو مكافأة'},
  'f_msg_prize_d': {
    'en': 'Unexpected prizes ("{phrase}") are a classic trick to make you click or pay a "fee".',
    'ar': 'الجوائز المفاجئة ("{phrase}") حيلة معروفة حتى تضغط على رابط أو تدفع "رسوم".',
  },
  'f_msg_congrats_t': {'en': 'Congratulations hook', 'ar': 'أسلوب التهنئة'},
  'f_msg_congrats_d': {'en': 'Starting with congratulations lowers your guard.', 'ar': 'البدء بالتهنئة يقلل حذرك.'},
  'f_msg_account_threat_t': {'en': 'Threatens your account', 'ar': 'يهدد حسابك'},
  'f_msg_account_threat_d': {
    'en': 'Claims about suspended or locked accounts ("{phrase}") push you to act without thinking.',
    'ar': 'الادعاء بإيقاف أو تعليق حسابك ("{phrase}") يخليك تتصرف بدون تفكير.',
  },
  'f_msg_urgency_t': {'en': 'Creates urgency', 'ar': 'يستعجلك'},
  'f_msg_urgency_d': {
    'en': 'Pressure like "{phrase}" is used so you don\'t take time to verify.',
    'ar': 'الضغط مثل "{phrase}" يُستخدم حتى ما تاخذ وقت تتأكد.',
  },
  'f_msg_money_request_t': {'en': 'Asks for money or a fee', 'ar': 'يطلب فلوس أو رسوم'},
  'f_msg_money_request_d': {
    'en': 'Requests to pay, transfer or send credit ("{phrase}") are typical of scams.',
    'ar': 'طلبات الدفع أو التحويل أو إرسال رصيد ("{phrase}") شائعة بالاحتيال.',
  },
  'f_msg_link_cta_t': {'en': 'Pushes you to open a link', 'ar': 'يدفعك لفتح رابط'},
  'f_msg_link_cta_d': {
    'en': '"{phrase}" — scammers want you to open their fake page.',
    'ar': '"{phrase}" — المحتالين يريدونك تفتح صفحتهم المزيفة.',
  },
  'f_msg_impersonation_t': {'en': 'Pretends to be a relative or friend', 'ar': 'ينتحل صفة قريب أو صديق'},
  'f_msg_impersonation_d': {
    'en': '"{phrase}" — call the person on their known number before doing anything.',
    'ar': '"{phrase}" — اتصل بالشخص على رقمه القديم قبل ما تسوي أي شي.',
  },
  'f_msg_investment_t': {'en': 'Too-good-to-be-true investment', 'ar': 'استثمار أحلى من أن يكون حقيقي'},
  'f_msg_investment_d': {
    'en': 'Guaranteed or daily profits ("{phrase}") don\'t exist. This is typical of crypto/forex scams.',
    'ar': 'الأرباح المضمونة أو اليومية ("{phrase}") ما موجودة. هذا نمط احتيال العملات الرقمية والفوركس.',
  },
  'f_msg_job_t': {'en': 'Easy job / easy money offer', 'ar': 'عرض شغل سهل / فلوس سهلة'},
  'f_msg_job_d': {
    'en': 'Offers like "{phrase}" often end with asking you for a deposit.',
    'ar': 'عروض مثل "{phrase}" غالباً تنتهي بطلب إيداع مبلغ منك.',
  },
  'f_msg_gov_grant_t': {'en': 'Grant, refund or compensation offer', 'ar': 'عرض منحة أو تعويض أو استرداد'},
  'f_msg_gov_grant_d': {
    'en': 'Fake grant/refund registrations ("{phrase}") steal personal data. Use official government websites only.',
    'ar': 'روابط التسجيل على المنح الوهمية ("{phrase}") تسرق بياناتك. استخدم المواقع الحكومية الرسمية فقط.',
  },
  'f_msg_delivery_t': {'en': 'Parcel / delivery story', 'ar': 'قصة شحنة / توصيل'},
  'f_msg_delivery_d': {
    'en': 'Fake delivery messages ("{phrase}") ask for small fees to steal card details.',
    'ar': 'رسائل التوصيل المزيفة ("{phrase}") تطلب رسوم بسيطة حتى تسرق بيانات البطاقة.',
  },
  'f_msg_legal_threat_t': {'en': 'Legal threats or fines', 'ar': 'تهديد قانوني أو غرامات'},
  'f_msg_legal_threat_d': {
    'en': 'Threats of fines, arrest or lawsuits ("{phrase}") are used to scare you.',
    'ar': 'التهديد بالغرامات أو القبض أو الدعاوى ("{phrase}") يُستخدم لتخويفك.',
  },
  'f_msg_free_offer_t': {'en': 'Free credit / internet offer', 'ar': 'عرض رصيد / إنترنت مجاني'},
  'f_msg_free_offer_d': {
    'en': 'Free gifts ("{phrase}") are bait to collect your number, codes or data.',
    'ar': 'الهدايا المجانية ("{phrase}") طُعم لجمع رقمك ورموزك وبياناتك.',
  },
  'f_msg_install_app_t': {'en': 'Asks you to install an app', 'ar': 'يطلب منك تنزيل تطبيق'},
  'f_msg_install_app_d': {
    'en': 'Installing apps from links ("{phrase}") can give scammers control of your phone.',
    'ar': 'تنزيل تطبيقات من روابط ("{phrase}") ممكن يعطي المحتال سيطرة على جهازك.',
  },
  'f_msg_secrecy_t': {'en': 'Asks you to keep it secret', 'ar': 'يطلب منك الكتمان'},
  'f_msg_secrecy_d': {'en': 'Secrecy stops you from asking someone for advice.', 'ar': 'السرية تمنعك من استشارة أحد.'},
  'f_msg_otp_warning_t': {'en': 'Contains a security warning', 'ar': 'يحتوي تحذير أمني'},
  'f_msg_otp_warning_d': {
    'en': 'Phrases like "{phrase}" are typical of genuine notifications.',
    'ar': 'عبارات مثل "{phrase}" شائعة بالإشعارات الحقيقية.',
  },
  'f_msg_all_caps_t': {'en': 'Lots of CAPITAL letters', 'ar': 'أحرف كبيرة كثيرة'},
  'f_msg_all_caps_d': {'en': 'Shouting text is common in spam and scams.', 'ar': 'النص "الصارخ" شائع بالرسائل المزعجة والاحتيال.'},
  'f_msg_exclamations_t': {'en': 'Many exclamation marks', 'ar': 'علامات تعجب كثيرة'},
  'f_msg_exclamations_d': {'en': "Excessive '!!!' is a pressure tactic.", 'ar': "كثرة '!!!' أسلوب ضغط."},

  // -------------------------------------------------------------- history
  'history_title': {'en': 'Scan history', 'ar': 'سجل الفحص'},
  'history_empty': {'en': 'Your scans will appear here.', 'ar': 'عمليات الفحص راح تظهر هنا.'},
  'history_clear': {'en': 'Clear history', 'ar': 'مسح السجل'},
  'history_clear_confirm': {'en': 'Delete all saved scans?', 'ar': 'تريد تحذف كل عمليات الفحص المحفوظة؟'},
  'history_deleted': {'en': 'Scan deleted', 'ar': 'تم حذف الفحص'},
  'history_search': {'en': 'Search…', 'ar': 'بحث…'},
  'filter_all': {'en': 'All', 'ar': 'الكل'},
  'kind_message': {'en': 'Message', 'ar': 'رسالة'},
  'kind_url': {'en': 'Link', 'ar': 'رابط'},
  'kind_qr': {'en': 'QR code', 'ar': 'رمز QR'},
  'chart_title': {'en': 'Results distribution', 'ar': 'توزيع النتائج'},

  // ---------------------------------------------------------------- learn
  'learn_title': {'en': 'Learn & protect', 'ar': 'تعلّم واحمِ نفسك'},
  'learn_sub': {
    'en': 'Know the tricks scammers use — and test yourself.',
    'ar': 'اعرف حيل المحتالين — واختبر نفسك.',
  },
  'quiz_title': {'en': 'Scam or not? — Quiz', 'ar': 'احتيال لو لا؟ — اختبار'},
  'quiz_desc': {'en': '10 real-life examples. Can you spot the scams?', 'ar': '10 أمثلة واقعية. تقدر تكشف الاحتيال؟'},
  'quiz_start': {'en': 'Start quiz', 'ar': 'ابدأ الاختبار'},
  'quiz_q': {'en': 'Is this a scam?', 'ar': 'هل هذا احتيال؟'},
  'quiz_scam': {'en': 'Scam', 'ar': 'احتيال'},
  'quiz_legit': {'en': 'Legit', 'ar': 'حقيقي'},
  'quiz_correct': {'en': 'Correct!', 'ar': 'صح!'},
  'quiz_wrong': {'en': 'Not quite', 'ar': 'غلط'},
  'quiz_next': {'en': 'Next', 'ar': 'التالي'},
  'quiz_finish': {'en': 'See result', 'ar': 'شوف النتيجة'},
  'quiz_score': {'en': 'You scored {score} / {total}', 'ar': 'نتيجتك {score} من {total}'},
  'quiz_great': {'en': 'Excellent! You are hard to fool.', 'ar': 'ممتاز! صعب أحد يخدعك.'},
  'quiz_ok': {'en': 'Good, but read the tips to sharpen your eye.', 'ar': 'زين، بس اقرأ النصائح حتى تصير أدق.'},
  'quiz_retry': {'en': 'Try again', 'ar': 'أعد المحاولة'},
  'quiz_question_n': {'en': 'Question {n} of {total}', 'ar': 'السؤال {n} من {total}'},
  'tips_title': {'en': 'Common scam types', 'ar': 'أشهر أنواع الاحتيال'},
  'example': {'en': 'Example', 'ar': 'مثال'},
  'how_to_protect': {'en': 'How to protect yourself', 'ar': 'شلون تحمي نفسك'},
  'try_in_scanner': {'en': 'Analyze this example', 'ar': 'افحص هذا المثال'},

  // ------------------------------------------------------------- settings
  'settings_title': {'en': 'Settings', 'ar': 'الإعدادات'},
  'language': {'en': 'Language', 'ar': 'اللغة'},
  'lang_system': {'en': 'System default', 'ar': 'لغة الجهاز'},
  'lang_ar': {'en': 'العربية', 'ar': 'العربية'},
  'lang_en': {'en': 'English', 'ar': 'English'},
  'theme': {'en': 'Appearance', 'ar': 'المظهر'},
  'theme_system': {'en': 'System', 'ar': 'تلقائي'},
  'theme_light': {'en': 'Light', 'ar': 'فاتح'},
  'theme_dark': {'en': 'Dark', 'ar': 'داكن'},
  'online_checks': {'en': 'Online checks', 'ar': 'الفحص الأونلاين'},
  'online_checks_desc': {
    'en': 'Check domain age and expand short links automatically (sends the domain name only).',
    'ar': 'فحص عمر النطاق وكشف الروابط المختصرة تلقائياً (يُرسل اسم النطاق فقط).',
  },
  'save_history': {'en': 'Save scan history', 'ar': 'حفظ سجل الفحص'},
  'save_history_desc': {'en': 'Stored only on this device.', 'ar': 'يُحفظ على هذا الجهاز فقط.'},
  'about': {'en': 'About ScamGuard AI', 'ar': 'حول التطبيق'},
  'about_model': {'en': 'AI models & accuracy', 'ar': 'نماذج الذكاء الاصطناعي ودقتها'},
  'privacy_title': {'en': 'Privacy', 'ar': 'الخصوصية'},
  'privacy_text': {
    'en': 'All analysis happens on your device. Messages are never uploaded. Online checks only send a domain name to the public RDAP service.',
    'ar': 'كل التحليل يصير على جهازك. الرسائل ما تنرفع أبداً. الفحص الأونلاين يرسل اسم النطاق فقط لخدمة RDAP العامة.',
  },
  'show_intro': {'en': 'Show introduction again', 'ar': 'عرض المقدمة مرة ثانية'},
  'version': {'en': 'Version', 'ar': 'الإصدار'},
  'share_tip': {
    'en': 'Tip (Android): select a message in any app → Share → ScamGuard to analyze it instantly.',
    'ar': 'نصيحة (أندرويد): حدد الرسالة بأي تطبيق ← مشاركة ← ScamGuard حتى تنفحص فوراً.',
  },

  // ---------------------------------------------------------------- about
  'about_desc': {
    'en': 'ScamGuard AI detects scam messages (smishing), phishing and malicious links and dangerous QR codes. It combines two on-device machine-learning models with expert rules for Arabic and English and optional online intelligence.',
    'ar': 'ScamGuard AI يكشف رسائل الاحتيال وروابط التصيّد والروابط الخبيثة ورموز QR الخطيرة. يجمع نموذجين لتعلّم الآلة يشتغلون على الجهاز مع قواعد خبيرة للعربي والإنكليزي وفحص أونلاين اختياري.',
  },
  'how_it_works': {'en': 'How it works', 'ar': 'شلون يشتغل'},
  'how_1': {'en': '1. Input: message, link or QR code (or shared from another app).', 'ar': '1. الإدخال: رسالة أو رابط أو رمز QR (أو مشاركة من تطبيق ثاني).'},
  'how_2': {'en': '2. AI text model: TF-IDF features + Logistic Regression → safe / spam / scam.', 'ar': '2. نموذج النصوص: خصائص TF-IDF + انحدار لوجستي ← آمن / مزعج / احتيال.'},
  'how_3': {'en': '3. AI link model: character n-grams + 25 handcrafted URL features.', 'ar': '3. نموذج الروابط: مقاطع أحرف + 25 خاصية مصممة يدوياً للروابط.'},
  'how_4': {'en': '4. Expert rules: brand impersonation, typosquatting, OTP requests, urgency…', 'ar': '4. القواعد الخبيرة: انتحال العلامات التجارية، تزوير الأسماء، طلب رموز OTP، الاستعجال…'},
  'how_5': {'en': '5. Risk fusion → score 0-100, verdict, scam type and explanations.', 'ar': '5. دمج النتائج ← درجة خطورة 0-100 والنتيجة ونوع الاحتيال والأسباب.'},
  'message_model': {'en': 'Message model', 'ar': 'نموذج الرسائل'},
  'url_model': {'en': 'Link model', 'ar': 'نموذج الروابط'},
  'category_model': {'en': 'Scam-type model', 'ar': 'نموذج نوع الاحتيال'},
  'm_accuracy': {'en': 'Accuracy', 'ar': 'الدقة'},
  'm_precision': {'en': 'Precision', 'ar': 'الضبط'},
  'm_recall': {'en': 'Recall', 'ar': 'الاسترجاع'},
  'm_f1': {'en': 'F1-score', 'ar': 'مقياس F1'},
  'm_auc': {'en': 'ROC-AUC', 'ar': 'ROC-AUC'},
  'm_trained_on': {'en': 'Training data', 'ar': 'بيانات التدريب'},
  'm_test_internal': {'en': 'Test set (unseen data)', 'ar': 'بيانات الاختبار (غير مرئية)'},
  'm_test_external': {'en': 'External dataset (never trained on)', 'ar': 'بيانات خارجية (ما تدرّب عليها)'},
  'm_features': {'en': 'Features', 'ar': 'الخصائص'},
  'datasets_credit': {'en': 'Datasets & credits', 'ar': 'مصادر البيانات'},
  'team': {'en': 'Graduation project', 'ar': 'مشروع التخرج'},
  'students': {'en': 'Students', 'ar': 'الطلاب'},
  'supervisor': {'en': 'Supervisor', 'ar': 'المشرف'},
  'academic_year': {'en': 'Academic year', 'ar': 'السنة الدراسية'},
  'graduation_project': {'en': 'Graduation project — {university}', 'ar': 'مشروع تخرج — {university}'},

  // ----------------------------------------------------------- onboarding
  'ob1_t': {'en': 'Detect scams instantly', 'ar': 'اكشف الاحتيال فوراً'},
  'ob1_d': {
    'en': 'Paste a message, a link or scan a QR code and get a clear verdict in under a second.',
    'ar': 'الصق رسالة أو رابط أو امسح رمز QR وخذ نتيجة واضحة بأقل من ثانية.',
  },
  'ob2_t': {'en': 'AI + expert rules', 'ar': 'ذكاء اصطناعي + قواعد خبيرة'},
  'ob2_d': {
    'en': 'Machine-learning models trained on hundreds of thousands of real scams, plus rules for Arabic and Iraqi scams.',
    'ar': 'نماذج تعلّم آلة مدرّبة على مئات الآلاف من حالات الاحتيال الحقيقية، مع قواعد للاحتيال العربي والعراقي.',
  },
  'ob3_t': {'en': 'Private by design', 'ar': 'خصوصيتك أولاً'},
  'ob3_d': {
    'en': 'Everything runs on your phone, even without internet. Your messages never leave your device.',
    'ar': 'كل شي يشتغل على جهازك حتى بدون إنترنت. رسائلك ما تطلع من جهازك أبداً.',
  },
  'ob_next': {'en': 'Next', 'ar': 'التالي'},
  'ob_start': {'en': 'Get started', 'ar': 'لنبدأ'},
  'ob_skip': {'en': 'Skip', 'ar': 'تخطي'},

  // ------------------------------------------------------------------- QR
  'qr_title': {'en': 'Scan QR code', 'ar': 'مسح رمز QR'},
  'qr_hint': {'en': 'Point the camera at a QR code', 'ar': 'وجّه الكاميرا على رمز QR'},
  'qr_error': {
    'en': 'Camera is not available. Allow camera permission in the phone settings.',
    'ar': 'الكاميرا غير متاحة. اسمح بصلاحية الكاميرا من إعدادات الجهاز.',
  },
  'qr_gallery_hint': {'en': 'QR codes can hide malicious links — always check before opening.', 'ar': 'رموز QR ممكن تخفي روابط خبيثة — افحصها دائماً قبل الفتح.'},
  'shared_received': {'en': 'Analyzing shared text…', 'ar': 'جاري تحليل النص المُشارك…'},
};

class S {
  S(this.lang);

  final String lang;

  static S of(BuildContext context) {
    final code = Localizations.maybeLocaleOf(context)?.languageCode ?? 'en';
    return S(code == 'ar' ? 'ar' : 'en');
  }

  bool get isArabic => lang == 'ar';

  String t(String key, [Map<String, String>? params]) {
    var s = _strings[key]?[lang] ?? _strings[key]?['en'] ?? key;
    params?.forEach((k, v) => s = s.replaceAll('{$k}', v));
    return s;
  }

  bool has(String key) => _strings.containsKey(key);

  /// Title of a finding (see analysis_models.dart).
  String findingTitle(String code, Map<String, String> params) => t('f_${code}_t', params);
  String findingDesc(String code, Map<String, String> params) => t('f_${code}_d', params);
  String category(String code) => t('cat_$code');
}

extension TrContext on BuildContext {
  S get s => S.of(this);
  String tr(String key, [Map<String, String>? params]) => S.of(this).t(key, params);
}
