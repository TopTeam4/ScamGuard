# ScamGuard AI — Model Evaluation Report

All numbers below are produced by `train_message_model.py` and `train_url_model.py`
(raw values in `message_metrics.json` and `url_metrics.json`).

## 1. Message model (safe / spam / scam)

**Data.** Scam Shield v2 — 44,130 training, 2,126 validation and 2,126 test messages.
Validation and test contain only *real* messages (no synthetic text), and messages sharing a
template never cross splits. The UCI SMS Spam Collection (5,574 SMS from 2011) is used only as
an external benchmark.

**Model selection (validation set).**

| Features | Classifier | Accuracy | Macro-F1 |
|---|---|---|---|
| words 1-2 | Complement Naive Bayes | 0.890 | 0.863 |
| words 1-2 | Linear SVM | 0.916 | 0.896 |
| words 1-2 | Logistic Regression | 0.911 | 0.893 |
| words 1-2 + chars 3-5 | Complement Naive Bayes | 0.870 | 0.823 |
| words 1-2 + chars 3-5 | Linear SVM | 0.916 | 0.897 |
| **words 1-2 + chars 3-5** | **Logistic Regression (C=16)** | **0.911** | **0.900** (after tuning C) |

Logistic Regression was chosen (on par with the SVM) because it outputs calibrated
probabilities, which the app shows to the user and fuses with the rule engine, and because its
weights explain which words pushed a message towards "scam".

**Test set (2,126 real messages).**

| | Precision | Recall | F1 | Support |
|---|---|---|---|---|
| safe | 0.900 | 0.924 | 0.912 | 740 |
| spam | 0.804 | 0.838 | 0.820 | 240 |
| scam | 0.944 | 0.920 | 0.932 | 1,146 |
| **accuracy** | | | **0.912** | 2,126 |

Harmful (spam + scam) vs safe: accuracy **93.8%**, precision 95.7%, recall 94.7%, F1 95.2%, ROC-AUC **0.982**.

**External benchmark — UCI SMS Spam Collection (never used for training):** accuracy **96.9%**,
precision 84.1%, recall 94.9%, F1 89.2%, ROC-AUC **0.993**.

![confusion](figures/message_confusion.png) ![uci](figures/message_uci_confusion.png)

![top words](figures/message_top_words.png)

**Scam-type model** (12 categories: banking, account, delivery, government, telecom, prize, job,
investment, impersonation, shopping, business, charity): accuracy **85.8%**, weighted-F1 0.856
on 1,137 test scams.

![category](figures/category_confusion.png)

## 2. URL model (benign / malicious)

**Data.** 835,033 unique URLs after de-duplication (589,680 benign, 245,353 malicious).
The split is **grouped by website** (GroupShuffleSplit on the registered domain): 0 websites are
shared between train and test, so the model cannot memorise sites. Training used 362,217 URLs,
validation 37,783, test 147,713. Formatting artefacts (`http://`, `www.`, trailing `/`) are
removed because they correlate with the label in the source data.

**Model selection (validation set).**

| Model | Accuracy | F1 | ROC-AUC |
|---|---|---|---|
| Random Forest — 25 handcrafted features | 0.887 | 0.806 | 0.939 |
| Logistic Regression — 25 handcrafted features | 0.837 | 0.691 | 0.879 |
| Logistic Regression — char 3-5-grams | 0.941 | 0.905 | 0.982 |
| **Logistic Regression — char n-grams + handcrafted (C=2)** | **0.954** | **0.924** | **0.986** |

**Results.**

| Test set | Accuracy | Precision | Recall | F1 | ROC-AUC |
|---|---|---|---|---|---|
| Internal grouped test (147,713) | 95.3% | 93.9% | 89.7% | 91.8% | 0.986 |
| External — Hannousse & Yahiouche 2021 (11,430) | 90.8% | 94.9% | 86.2% | 90.3% | 0.971 |
| External — PhiUSIIL 2024 (60,000 sample) | 85.8% | 97.8% | 68.3% | 80.4% | 0.919 |

![roc](figures/url_roc.png)

![weights](figures/url_feature_weights.png)

**Discussion.** Precision stays high (>93%) on every dataset, i.e. few false alarms. Recall
drops on the most recent dataset (PhiUSIIL, 2024): modern phishing increasingly lives on
legitimate-looking infrastructure (IPFS gateways, Firebase/Vercel/Netlify sub-domains, short clean
domains), which a purely lexical model cannot see. This motivated the hybrid design of the app:
expert rules (free hosting, brand impersonation, typo-squatting) and the online RDAP domain-age
check cover exactly these cases.

## 3. On-device inference correctness

The Dart implementation in the app was validated against scikit-learn on 108 messages and 108
URLs (`app/test/ml_parity_test.dart`): maximum absolute difference of probabilities
**1.1 × 10⁻¹⁵** (messages) and **4.4 × 10⁻¹⁶** (URLs) — i.e. identical up to floating-point rounding.

## 4. Limitations & future work
- The text model is trained on English; Arabic messages rely on expert rules. Collecting a
  labelled Arabic/Iraqi smishing dataset would allow training an Arabic model.
- Lexical URL models can be evaded; adding page-content analysis or a reputation API
  (e.g. Google Safe Browsing) would raise recall.
- A small transformer (e.g. multilingual DistilBERT, quantised) could replace TF-IDF when
  on-device runtime size is not a constraint.
