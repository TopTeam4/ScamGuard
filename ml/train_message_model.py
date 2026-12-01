"""
Train the on-device message classifier (safe / spam / scam) and the
scam-type classifier, evaluate them and export them as JSON for the app.

Data
  * Scam Shield v2 (rasheq/scam-shield-sms, CC-BY-4.0): train / val / test
    splits; val and test contain real messages only.
  * UCI SMS Spam Collection (Almeida et al. 2011): used ONLY as an external
    benchmark (never trained on) to measure generalisation.

Run:  python train_message_model.py
"""
from __future__ import annotations

import json
import os
import time

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np
import pandas as pd
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import (accuracy_score, classification_report,
                             confusion_matrix, f1_score, precision_score,
                             recall_score, roc_auc_score)
from sklearn.naive_bayes import ComplementNB
from sklearn.svm import LinearSVC

import features as F

HERE = os.path.dirname(os.path.abspath(__file__))
DATA = os.path.join(HERE, "data")
OUT_MODELS = os.path.join(HERE, "models")
OUT_REPORTS = os.path.join(HERE, "reports")
FIG = os.path.join(OUT_REPORTS, "figures")
os.makedirs(OUT_MODELS, exist_ok=True)
os.makedirs(FIG, exist_ok=True)

LABELS = ["safe", "spam", "scam"]

# Scam families of the dataset grouped into user-facing categories.
CATEGORY_MAP = {
    "bank_account": "banking", "otp_theft": "banking", "loan_debt": "banking",
    "login_alert": "account", "subscription": "account", "tech_support": "account",
    "delivery": "delivery",
    "government_tax": "government", "police_legal": "government", "toll_fine": "government",
    "utility_telecom": "telecom",
    "prize_lottery": "prize", "advance_fee_refund": "prize",
    "job_task": "job",
    "investment_crypto": "investment",
    "romance_wrong_number": "impersonation", "family_impersonation": "impersonation",
    "marketplace_shopping": "shopping",
    "business_email": "business",
    "charity_health": "charity",
}


def load_split(name: str) -> pd.DataFrame:
    df = pd.read_csv(os.path.join(DATA, "hf", f"rasheq_{name}.csv"))
    df["text"] = df["text"].astype(str)
    return df


def plot_confusion(cm, labels, title, path):
    fig, ax = plt.subplots(figsize=(4.6, 4))
    im = ax.imshow(cm, cmap="Blues")
    ax.set_xticks(range(len(labels)), labels)
    ax.set_yticks(range(len(labels)), labels)
    ax.set_xlabel("Predicted")
    ax.set_ylabel("Actual")
    ax.set_title(title)
    for i in range(cm.shape[0]):
        for j in range(cm.shape[1]):
            ax.text(j, i, f"{cm[i, j]:,}", ha="center", va="center",
                    color="white" if cm[i, j] > cm.max() / 2 else "black")
    fig.colorbar(im, ax=ax, fraction=0.046)
    fig.tight_layout()
    fig.savefig(path, dpi=160)
    plt.close(fig)


def rounded(arr, nd=5):
    return [float(round(float(x), nd)) for x in arr]


def main():
    t0 = time.time()
    train, val, test = load_split("train"), load_split("val"), load_split("test")
    print("train/val/test:", len(train), len(val), len(test))

    # ------------------------------------------------------------------
    # 1. Model comparison on the validation set
    # ------------------------------------------------------------------
    comparison = []
    candidates = {}
    for feat_name, analyzer, max_feat in [
        ("words(1-2gram)", F.message_word_analyzer, 20000),
        ("words+chars(3-5)", F.message_analyzer, 30000),
    ]:
        vec = TfidfVectorizer(analyzer=analyzer, sublinear_tf=True, min_df=3,
                              max_features=max_feat, dtype=np.float64)
        Xtr = vec.fit_transform(train.text)
        Xva = vec.transform(val.text)
        for model_name, model in [
            ("Naive Bayes", ComplementNB(alpha=0.3)),
            ("Linear SVM", LinearSVC(C=0.5)),
            ("Logistic Regression", LogisticRegression(C=8.0, max_iter=3000,
                                                       class_weight="balanced")),
        ]:
            model.fit(Xtr, train.label)
            pred = model.predict(Xva)
            row = {
                "features": feat_name, "model": model_name,
                "accuracy": accuracy_score(val.label, pred),
                "macro_f1": f1_score(val.label, pred, average="macro"),
                "scam_recall": recall_score(val.label, pred, labels=["scam"], average="macro"),
                "scam_precision": precision_score(val.label, pred, labels=["scam"], average="macro"),
            }
            comparison.append(row)
            candidates[(feat_name, model_name)] = (vec, model)
            print(f"{feat_name:18s} {model_name:20s} acc={row['accuracy']:.4f} "
                  f"macroF1={row['macro_f1']:.4f} scamR={row['scam_recall']:.4f}")

    # ------------------------------------------------------------------
    # 2. Tune C of the exported model (LogReg on words+chars) on val
    # ------------------------------------------------------------------
    vec = candidates[("words+chars(3-5)", "Logistic Regression")][0]
    Xtr = vec.transform(train.text)
    Xva = vec.transform(val.text)
    best = None
    for C in [2.0, 4.0, 8.0, 16.0, 32.0]:
        m = LogisticRegression(C=C, max_iter=4000, class_weight="balanced")
        m.fit(Xtr, train.label)
        f1 = f1_score(val.label, m.predict(Xva), average="macro")
        print(f"  C={C:5.1f} val macro-F1={f1:.4f}")
        if best is None or f1 > best[0]:
            best = (f1, C, m)
    _, best_C, clf = best
    print("best C:", best_C)
    # classes_ are sorted alphabetically by sklearn -> reorder to LABELS
    order = [list(clf.classes_).index(l) for l in LABELS]
    coef = clf.coef_[order]
    intercept = clf.intercept_[order]

    # ------------------------------------------------------------------
    # 3. Final test-set evaluation (real messages only, never seen)
    # ------------------------------------------------------------------
    Xte = vec.transform(test.text)
    proba = clf.predict_proba(Xte)[:, order]
    pred = np.array(LABELS)[proba.argmax(1)]
    report = classification_report(test.label, pred, labels=LABELS, output_dict=True, digits=4)
    cm = confusion_matrix(test.label, pred, labels=LABELS)
    print(classification_report(test.label, pred, labels=LABELS, digits=4))
    plot_confusion(cm, LABELS, "Message model - test set", os.path.join(FIG, "message_confusion.png"))

    # binary view: harmful (spam or scam) vs safe
    y_bin = (test.label != "safe").astype(int)
    p_bin = 1 - proba[:, 0]
    bin_metrics = {
        "accuracy": accuracy_score(y_bin, p_bin >= 0.5),
        "precision": precision_score(y_bin, p_bin >= 0.5),
        "recall": recall_score(y_bin, p_bin >= 0.5),
        "f1": f1_score(y_bin, p_bin >= 0.5),
        "roc_auc": roc_auc_score(y_bin, p_bin),
    }
    print("binary (harmful vs safe):", bin_metrics)

    # ------------------------------------------------------------------
    # 4. External benchmark: UCI SMS Spam Collection (never trained on)
    # ------------------------------------------------------------------
    uci = pd.read_csv(os.path.join(DATA, "SMSSpamCollection"), sep="\t",
                      header=None, names=["label", "text"], quoting=3)
    Xu = vec.transform(uci.text)
    pu = 1 - clf.predict_proba(Xu)[:, order][:, 0]
    yu = (uci.label == "spam").astype(int)
    uci_metrics = {
        "n": int(len(uci)),
        "accuracy": accuracy_score(yu, pu >= 0.5),
        "precision": precision_score(yu, pu >= 0.5),
        "recall": recall_score(yu, pu >= 0.5),
        "f1": f1_score(yu, pu >= 0.5),
        "roc_auc": roc_auc_score(yu, pu),
    }
    print("UCI external benchmark:", uci_metrics)
    cm_u = confusion_matrix(yu, (pu >= 0.5).astype(int))
    plot_confusion(cm_u, ["ham", "spam"], "External test - UCI SMS", os.path.join(FIG, "message_uci_confusion.png"))

    # ------------------------------------------------------------------
    # 5. Scam category model (only scam messages, word features)
    # ------------------------------------------------------------------
    def cat_frame(df):
        d = df[df.label == "scam"].copy()
        d["category"] = d.family.map(CATEGORY_MAP).fillna("other")
        return d[d.category != "other"]

    ctr, cte = cat_frame(train), cat_frame(test)
    cat_vec = TfidfVectorizer(analyzer=F.message_word_analyzer, sublinear_tf=True,
                              min_df=3, max_features=8000, dtype=np.float64)
    Xc = cat_vec.fit_transform(ctr.text)
    cat_clf = LogisticRegression(C=8.0, max_iter=4000, class_weight="balanced")
    cat_clf.fit(Xc, ctr.category)
    cpred = cat_clf.predict(cat_vec.transform(cte.text))
    cat_metrics = {
        "accuracy": accuracy_score(cte.category, cpred),
        "macro_f1": f1_score(cte.category, cpred, average="macro"),
        "weighted_f1": f1_score(cte.category, cpred, average="weighted"),
        "n_test": int(len(cte)),
    }
    print("category model:", cat_metrics)
    cats = list(cat_clf.classes_)
    plot_confusion(confusion_matrix(cte.category, cpred, labels=cats), cats,
                   "Scam category - test", os.path.join(FIG, "category_confusion.png"))

    # ------------------------------------------------------------------
    # 6. Explainability: most indicative words
    # ------------------------------------------------------------------
    vocab_inv = {i: t for t, i in vec.vocabulary_.items()}
    scam_dir = coef[2] - coef[0]
    word_idx = [i for i in np.argsort(-scam_dir) if not vocab_inv[i].startswith("#")]
    top_scam = [(vocab_inv[i], round(float(scam_dir[i]), 3)) for i in word_idx[:25]]
    safe_idx = [i for i in np.argsort(scam_dir) if not vocab_inv[i].startswith("#")]
    top_safe = [(vocab_inv[i], round(float(scam_dir[i]), 3)) for i in safe_idx[:25]]
    fig, ax = plt.subplots(figsize=(6, 6))
    words = [w for w, _ in top_scam[:20]][::-1]
    vals = [v for _, v in top_scam[:20]][::-1]
    ax.barh(words, vals, color="#d64545")
    ax.set_title("Top words pushing a message towards SCAM")
    fig.tight_layout()
    fig.savefig(os.path.join(FIG, "message_top_words.png"), dpi=160)
    plt.close(fig)

    # ------------------------------------------------------------------
    # 7. Export for the app
    # ------------------------------------------------------------------
    vocab = sorted(vec.vocabulary_.items(), key=lambda kv: kv[1])
    terms = [t for t, _ in vocab]
    model_json = {
        "type": "tfidf_logreg_multiclass",
        "version": 1,
        "labels": LABELS,
        "analyzer": "words_1_2_chars_3_5",
        "sublinear_tf": True,
        "terms": terms,
        "idf": rounded(vec.idf_),
        "coef": [rounded(row) for row in coef],
        "intercept": rounded(intercept),
    }
    with open(os.path.join(OUT_MODELS, "message_model.json"), "w", encoding="utf-8") as fh:
        json.dump(model_json, fh, ensure_ascii=False, separators=(",", ":"))

    cat_vocab = sorted(cat_vec.vocabulary_.items(), key=lambda kv: kv[1])
    cat_json = {
        "type": "tfidf_logreg_multiclass",
        "version": 1,
        "labels": cats,
        "analyzer": "words_1_2",
        "sublinear_tf": True,
        "terms": [t for t, _ in cat_vocab],
        "idf": rounded(cat_vec.idf_),
        "coef": [rounded(row) for row in cat_clf.coef_],
        "intercept": rounded(cat_clf.intercept_),
    }
    with open(os.path.join(OUT_MODELS, "category_model.json"), "w", encoding="utf-8") as fh:
        json.dump(cat_json, fh, ensure_ascii=False, separators=(",", ":"))

    metrics = {
        "dataset": {
            "name": "Scam Shield v2 (CC-BY-4.0) + UCI SMS Spam Collection (external test)",
            "train": int(len(train)), "validation": int(len(val)), "test": int(len(test)),
            "train_label_counts": train.label.value_counts().to_dict(),
            "test_label_counts": test.label.value_counts().to_dict(),
        },
        "model_comparison_validation": comparison,
        "chosen_model": {"features": "words(1-2gram)+chars(3-5)", "classifier": "Logistic Regression",
                          "C": best_C, "n_features": len(terms)},
        "test_3class": {
            "accuracy": report["accuracy"],
            "macro_f1": report["macro avg"]["f1-score"],
            "per_class": {l: {k: report[l][k] for k in ["precision", "recall", "f1-score", "support"]} for l in LABELS},
            "confusion_matrix": cm.tolist(),
        },
        "test_binary_harmful_vs_safe": bin_metrics,
        "external_uci_sms": uci_metrics,
        "category_model": {**cat_metrics, "categories": cats},
        "top_scam_words": top_scam,
        "top_safe_words": top_safe,
        "training_seconds": round(time.time() - t0, 1),
    }
    with open(os.path.join(OUT_REPORTS, "message_metrics.json"), "w", encoding="utf-8") as fh:
        json.dump(metrics, fh, ensure_ascii=False, indent=2, default=float)
    print("done in", round(time.time() - t0, 1), "s; model size:",
          os.path.getsize(os.path.join(OUT_MODELS, "message_model.json")) // 1024, "KB")


if __name__ == "__main__":
    main()
