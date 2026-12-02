# 🛡️ ScamGuard AI — AI-Powered Scam & Malicious Link Detector

**Graduation project** · Flutter mobile app (Android + iPhone + Web) · On-device machine learning · Arabic & English

ScamGuard AI tells you — in under a second and without uploading anything — whether a
**message** (SMS / WhatsApp / e-mail), a **link** or a **QR code** is a scam. Every verdict
comes with a 0-100 risk score, the scam type, and a list of human-readable reasons.

| | |
|---|---|
| 📱 Platforms | Android (APK), iPhone (IPA / PWA), Web |
| 🧠 AI | 3 machine-learning models trained by us (scikit-learn) and run **on the phone** in pure Dart |
| 🧩 Hybrid engine | AI models + 40+ expert rules (300+ scam phrases) (Arabic, Iraqi dialect, English) + optional online intelligence (RDAP domain age, short-link expansion) |
| 🌐 Languages | Arabic (RTL) and English, light & dark themes |
| 🔒 Privacy | Works offline; messages never leave the device |

## 🎓 Graduation project

**Al-Kitab University** — Engineering Technical College — Department of Cybersecurity and Cloud Computing · 2026–2027
**جامعة الكتاب** — الكلية التقنية الهندسية — قسم هندسة تقنيات الأمن السيبراني والحوسبة السحابية

| Students — الطلاب | |
|---|---|
| Diyari Jamal Qader | دياري جمال قادر |
| Ako Kamal Saeed | اكو كمال سعيد |
| Aland Hussien Jalal | ئەلەند حسين جلال |
| Davyar Abdulkhaleq Rafiq | داڤيار عبدالخالق رفيق |

**Supervisor — المشرف:** Dr. Dana Rasul — د. دانا رسول

---

## ✨ Features

- **Check a message** — detects smishing / phishing / spam with the AI text model + expert rules, highlights the suspicious words, and analyses every link inside.
- **Check a link** — AI URL model + rules for brand impersonation (`paypal-login.xyz`), typo-squatting (`paypa1.com`, `g00gle.com`), IP hosts, `@` tricks, punycode homographs, shorteners, risky TLDs, free hosting, APK downloads…
- **Scan a QR code** — camera scanner; the hidden content is analysed before you open it.
- **Share from any app (Android)** — long-press a message → *Share* → *ScamGuard AI*, or select text → *Check with ScamGuard*.
- **Deep online check** — domain registration age via RDAP and real destination of short links.
- **Explainable results** — gauge, verdict, scam type, AI probabilities (safe / spam / scam), key words, reasons, and recommended actions; copy/share the report.
- **History & statistics** — searchable, filterable history with charts (stored only on the device).
- **Learn** — 10 common scam types (incl. Iraqi examples: fake prizes, Zain Cash / Asiacell, Qi Card, fake grants, APK apps) and a *Scam or not?* quiz.
- **Settings** — Arabic/English, light/dark, online checks, history on/off.


## 📸 Screenshots

| Home | Message result | Reasons | Link result |
|---|---|---|---|
| <img src="docs/screenshots/en_02_home.png" width="190"> | <img src="docs/screenshots/en_04_result_message.png" width="190"> | <img src="docs/screenshots/en_05_result_reasons.png" width="190"> | <img src="docs/screenshots/en_07_result_link.png" width="190"> |
| **الرئيسية** | **نتيجة رسالة عربية** | **النص المميّز** | **نماذج الذكاء الاصطناعي** |
| <img src="docs/screenshots/ar_02_home.png" width="190"> | <img src="docs/screenshots/ar_04_result_message.png" width="190"> | <img src="docs/screenshots/ar_06_result_text.png" width="190"> | <img src="docs/screenshots/ar_14_about_models2.png" width="190"> |

## 🏗️ Architecture

```mermaid
flowchart LR
    A[Input<br/>message · link · QR · share] --> B{Type detection}
    B -->|message| C[AI text model<br/>TF-IDF + Logistic Regression<br/>safe / spam / scam]
    B -->|message| D[Expert rules<br/>Arabic + English]
    B -->|links found| E[AI URL model<br/>char n-grams + 25 features]
    E --> F[URL rules<br/>impersonation, typosquat, IP...]
    C --> G[Risk fusion<br/>noisy-OR 0-100]
    D --> G
    F --> G
    G --> H[Scam-type model<br/>12 categories]
    G --> I[Optional online checks<br/>RDAP age · short-link expansion]
    H --> J[Result: score, verdict,<br/>reasons, highlights, advice]
    I --> J
```

```
ScamGuard/
├── app/                      Flutter application
│   ├── lib/core/ml/          on-device inference (Dart port of the Python features)
│   ├── lib/core/analysis/    detection engine, rules, online checks
│   ├── lib/core/l10n/        Arabic/English strings, learning content
│   ├── lib/ui/               screens & widgets
│   ├── assets/models/        trained models (JSON)
│   └── test/                 parity, engine and UI tests
├── ml/                       training & evaluation (Python / scikit-learn)
│   ├── features.py           feature extraction (mirrored 1:1 in Dart)
│   ├── train_message_model.py
│   ├── train_url_model.py
│   ├── export_for_app.py     exports weights, metrics and test vectors
│   └── reports/              metrics JSON + figures (confusion matrices, ROC…)
├── docs/INSTALL_AR.md        installation guide (Arabic)
└── .github/workflows/        CI: tests + Android APK + iOS IPA + Web (GitHub Pages)
```

## 🧠 The AI models

All models are trained with scikit-learn and exported as JSON weights. The app re-implements
feature extraction and inference in Dart; `test/ml_parity_test.dart` proves the Dart output equals
scikit-learn's (max difference 1.1 × 10⁻¹⁵). Full report: **[ml/reports/EVALUATION.md](ml/reports/EVALUATION.md)**.

### 1. Message model — safe / spam / scam
- **Data:** Scam Shield v2 (48,382 messages; SMS, e-mail, chat; CC-BY-4.0). Validation & test splits contain *real* messages only.
- **Features:** word 1-2-grams + character 3-5-grams (TF-IDF, sublinear tf), with links, phones, numbers and currency replaced by tokens.
- **Model:** multinomial Logistic Regression (C tuned on validation) — compared with Naive Bayes and Linear SVM.

| Test set | Accuracy | Precision | Recall | F1 | ROC-AUC |
|---|---|---|---|---|---|
| Scam Shield test (harmful vs safe, 2,126 real msgs) | 93.8% | 95.7% | 94.7% | 95.2% | 98.2% |
| **External:** UCI SMS Spam Collection (5,574, never seen) | 96.9% | 84.1% | 94.9% | 89.2% | 99.3% |

3-class accuracy (safe/spam/scam): 91.2%, macro-F1 0.888. Scam-type model (12 categories): 85.8% accuracy.

### 2. URL model — benign / malicious
- **Data:** 835k unique URLs (589k benign, 245k phishing/malware). Split **grouped by website** so no site appears in both train and test.
- **Features:** character 3-5-grams of the normalised URL (TF-IDF) + 25 handcrafted features (length, digits, IP host, `@`, sub-domains, risky TLD, keywords, entropy, shortener, file extension…). Scheme, `www.` and trailing `/` are removed to avoid dataset artefacts.
- **Model:** Logistic Regression — compared with Random Forest and single-feature-set baselines.

| Test set | Accuracy | Precision | Recall | F1 | ROC-AUC |
|---|---|---|---|---|---|
| Grouped test (147,713 URLs from unseen websites) | 95.3% | 93.9% | 89.7% | 91.8% | 98.6% |
| **External:** Hannousse & Yahiouche 2021 (11,430) | 90.8% | 94.9% | 86.2% | 90.3% | 97.1% |
| **External:** PhiUSIIL 2024 (60,000 sample) | 85.8% | 97.8% | 68.3% | 80.4% | 91.9% |

Model comparison on the validation set (F1): Random Forest on handcrafted features 0.806 · LogReg handcrafted 0.691 ·
LogReg char n-grams 0.905 · **LogReg char n-grams + handcrafted 0.924 (chosen)**. On the newest dataset (PhiUSIIL 2024)
recall drops to 68% — newer attacks hosted on IPFS / free hosting look "clean" to a lexical model, which is exactly
why the app adds expert rules (free-hosting, brand impersonation…) and the online domain-age check.

### 3. Expert rules
40+ weighted rules (300+ Arabic/English phrases), e.g. *credential/OTP request* (critical), *prize*, *account threat*, *urgency*,
*money request*, *relative impersonation* ("ماما هذا رقمي الجديد"), *fake grants* ("منحة"), *fake APK*, and
for links *brand impersonation*, *typo-squatting* (Levenshtein + leet-speak), *homograph*, *IP host*, *@ trick*…

### 4. Risk fusion
`score = 1 − (1 − AI)(1 − rules)` (noisy-OR) per message and per link, combined across links;
reassuring signals (known domains, "do not share this code") lower the score.
**0-29 safe · 30-64 suspicious · 65-100 dangerous.**

## 🚀 Build & run

```bash
# app
cd app
flutter pub get
flutter test            # 3 test suites: parity, engine, UI
flutter run             # on a connected phone / emulator
flutter build apk --release
flutter build web --release --no-web-resources-cdn

# ML (optional — the trained models are already in app/assets/models)
cd ml
pip install -r requirements.txt
./download_data.sh
python train_message_model.py
python train_url_model.py
python export_for_app.py
```

See **[docs/INSTALL_AR.md](docs/INSTALL_AR.md)** for installing on Android and iPhone.

## 📚 Datasets & credits
- Scam Shield v2 — rasheq/scam-shield-sms (CC-BY-4.0), built from IMC'25 smishing reports, Mishra & Soni 2022, NCSU, Nazario, Enron-Spam.
- UCI SMS Spam Collection — Almeida, Gómez Hidalgo & Yamakami, 2011.
- Phishing & Benign URLs — Mitake/PhishingURLsANDBenignURLs (CC-BY-SA-4.0).
- Web page phishing detection — Hannousse & Yahiouche, 2021 (pirocheto/phishing-url, CC-BY-4.0).
- PhiUSIIL Phishing URL Dataset — Prasad & Chandra, UCI 2024.
- Fonts: Tajawal and Noto Sans Arabic (SIL Open Font License).
