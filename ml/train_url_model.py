"""
Train the on-device malicious-URL classifier, evaluate it and export it.

Data
  * Training: "PhishingURLsANDBenignURLs" (Mitake, Hugging Face, CC-BY-SA-4.0),
    886k URLs (610k benign, 275k phishing/malicious). The split is GROUPED BY
    HOST so that the same website never appears in both train and test.
  * External test 1: Hannousse & Yahiouche 2021 web-page phishing dataset
    (pirocheto/phishing-url, CC-BY-4.0), 11,430 balanced URLs.
  * External test 2: PhiUSIIL Phishing URL Dataset (UCI 2024), 235,795 URLs.

Formatting artefacts (scheme, "www.", trailing slash) are removed by
features.normalize_url so the model cannot cheat on them.

Run:  python train_url_model.py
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
import scipy.sparse as sp
from sklearn.ensemble import RandomForestClassifier
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.linear_model import LogisticRegression
from sklearn.metrics import (accuracy_score, confusion_matrix, f1_score,
                             precision_score, recall_score, roc_auc_score,
                             roc_curve)
from sklearn.model_selection import GroupShuffleSplit

import features as F
from train_message_model import plot_confusion, rounded

HERE = os.path.dirname(os.path.abspath(__file__))
DATA = os.path.join(HERE, "data")
OUT_MODELS = os.path.join(HERE, "models")
OUT_REPORTS = os.path.join(HERE, "reports")
FIG = os.path.join(OUT_REPORTS, "figures")
SEED = 42
DENSE_WEIGHT = 1.0
MAX_TRAIN = 400_000


def host_group(url: str) -> str:
    host, _, _ = F.split_url(F.normalize_url(url))
    labels = host.split(".")
    return ".".join(labels[-2:]) if len(labels) >= 2 else host


def dense_matrix(urls) -> np.ndarray:
    return np.array([F.url_dense_features(u) for u in urls], dtype=np.float64)


def metrics(y, p, thr=0.5):
    pred = (p >= thr).astype(int)
    return {
        "n": int(len(y)),
        "accuracy": accuracy_score(y, pred),
        "precision": precision_score(y, pred),
        "recall": recall_score(y, pred),
        "f1": f1_score(y, pred),
        "roc_auc": roc_auc_score(y, p),
    }


def main():
    t0 = time.time()
    df = pd.read_csv(os.path.join(DATA, "hf", "mitake.csv"))
    df["url"] = df["url"].astype(str)
    df = df.drop_duplicates("url")
    df["norm"] = df.url.map(F.normalize_url)
    df = df.drop_duplicates("norm")
    df = df[df.norm.str.len() > 3]
    df["group"] = df.url.map(host_group)
    print("rows after dedup:", len(df), df.label.value_counts().to_dict())

    gss = GroupShuffleSplit(n_splits=1, test_size=0.2, random_state=SEED)
    tr_idx, te_idx = next(gss.split(df, df.label, df.group))
    train, test = df.iloc[tr_idx], df.iloc[te_idx]
    if len(train) > MAX_TRAIN:
        train = train.sample(MAX_TRAIN, random_state=SEED)
    # Validation split (also grouped) carved out of train for model selection
    gss2 = GroupShuffleSplit(n_splits=1, test_size=0.1, random_state=SEED)
    a, b = next(gss2.split(train, train.label, train.group))
    fit, val = train.iloc[a], train.iloc[b]
    print("fit/val/test:", len(fit), len(val), len(test))
    shared_groups = set(train.group) & set(test.group)
    print("hosts shared between train and test:", len(shared_groups))

    vec = TfidfVectorizer(analyzer=F.url_char_analyzer, sublinear_tf=True, min_df=5,
                          max_features=40000, dtype=np.float64)
    X_fit_c = vec.fit_transform(fit.url)
    D_fit = dense_matrix(fit.url)
    mu, sd = D_fit.mean(0), D_fit.std(0)
    sd[sd < 1e-9] = 1.0

    def build(urls):
        Xc = vec.transform(urls)
        D = (dense_matrix(urls) - mu) / sd
        return sp.hstack([Xc, sp.csr_matrix(D * DENSE_WEIGHT)]).tocsr(), Xc, D

    X_fit = sp.hstack([X_fit_c, sp.csr_matrix((D_fit - mu) / sd * DENSE_WEIGHT)]).tocsr()
    X_val, Xc_val, D_val = build(val.url)

    comparison = []
    # Baselines
    rf = RandomForestClassifier(n_estimators=150, max_depth=18, n_jobs=-1, random_state=SEED)
    rf.fit((D_fit - mu) / sd, fit.label)
    comparison.append({"model": "Random Forest (25 handcrafted features)",
                       **metrics(val.label.values, rf.predict_proba(D_val)[:, 1])})
    lr_dense = LogisticRegression(max_iter=3000).fit((D_fit - mu) / sd, fit.label)
    comparison.append({"model": "Logistic Regression (25 handcrafted features)",
                       **metrics(val.label.values, lr_dense.predict_proba(D_val)[:, 1])})
    lr_char = LogisticRegression(C=8.0, max_iter=3000, solver="liblinear").fit(X_fit_c, fit.label)
    comparison.append({"model": "Logistic Regression (char n-grams)",
                       **metrics(val.label.values, lr_char.predict_proba(Xc_val)[:, 1])})

    best = None
    # C=8 gave F1 0.920 and C=32 did not converge in 20 min in an earlier run.
    for C in [1.0, 2.0]:
        clf = LogisticRegression(C=C, max_iter=3000, solver="liblinear")
        clf.fit(X_fit, fit.label)
        m = metrics(val.label.values, clf.predict_proba(X_val)[:, 1])
        print(f"  combined C={C}: {m}")
        if best is None or m["f1"] > best[0]["f1"]:
            best = (m, C, clf)
    val_m, best_C, clf = best
    comparison.append({"model": f"Logistic Regression (char n-grams + handcrafted, C={best_C})", **val_m})
    for row in comparison:
        print(f"{row['model']:62s} acc={row['accuracy']:.4f} f1={row['f1']:.4f} auc={row['roc_auc']:.4f}")

    # ------------------------------------------------------------------
    # Test sets
    # ------------------------------------------------------------------
    X_te, _, _ = build(test.url)
    p_te = clf.predict_proba(X_te)[:, 1]
    test_m = metrics(test.label.values, p_te)
    cm = confusion_matrix(test.label.values, (p_te >= 0.5).astype(int))
    plot_confusion(cm, ["benign", "malicious"], "URL model - grouped test", os.path.join(FIG, "url_confusion.png"))
    print("internal grouped test:", test_m)

    piro = pd.concat([pd.read_parquet(os.path.join(DATA, "hf", f"piro_{s}.parquet")) for s in ["train", "test"]])
    y_p = (piro.status == "phishing").astype(int).values
    X_p, _, _ = build(piro.url)
    p_p = clf.predict_proba(X_p)[:, 1]
    piro_m = metrics(y_p, p_p)
    print("external Hannousse 2021:", piro_m)
    plot_confusion(confusion_matrix(y_p, (p_p >= 0.5).astype(int)), ["legit", "phishing"],
                   "External - Hannousse 2021", os.path.join(FIG, "url_external_confusion.png"))

    phi = pd.read_csv(os.path.join(DATA, "PhiUSIIL_Phishing_URL_Dataset.csv"), usecols=["URL", "label"])
    phi = phi.sample(60000, random_state=SEED)
    y_phi = (phi.label == 0).astype(int).values  # in PhiUSIIL label 1 = legitimate
    X_phi, _, _ = build(phi.URL.astype(str))
    p_phi = clf.predict_proba(X_phi)[:, 1]
    phi_m = metrics(y_phi, p_phi)
    print("external PhiUSIIL (60k sample):", phi_m)

    fig, ax = plt.subplots(figsize=(5, 4.4))
    for name, y, p in [("Internal test", test.label.values, p_te), ("Hannousse 2021", y_p, p_p), ("PhiUSIIL", y_phi, p_phi)]:
        fpr, tpr, _ = roc_curve(y, p)
        ax.plot(fpr, tpr, label=f"{name} (AUC={roc_auc_score(y, p):.3f})")
    ax.plot([0, 1], [0, 1], "--", color="grey", lw=1)
    ax.set_xlabel("False positive rate")
    ax.set_ylabel("True positive rate")
    ax.set_title("URL model ROC curves")
    ax.legend(loc="lower right", fontsize=8)
    fig.tight_layout()
    fig.savefig(os.path.join(FIG, "url_roc.png"), dpi=160)
    plt.close(fig)

    # ------------------------------------------------------------------
    # Export
    # ------------------------------------------------------------------
    n_char = len(vec.vocabulary_)
    coef = clf.coef_[0]
    vocab = sorted(vec.vocabulary_.items(), key=lambda kv: kv[1])
    dense_coef = coef[n_char:] * DENSE_WEIGHT
    model_json = {
        "type": "tfidf_dense_logreg_binary",
        "version": 1,
        "labels": ["benign", "malicious"],
        "sublinear_tf": True,
        "terms": [t for t, _ in vocab],
        "idf": rounded(vec.idf_),
        "coef": rounded(coef[:n_char]),
        "dense_names": F.URL_DENSE_NAMES,
        "dense_mean": rounded(mu, 6),
        "dense_std": rounded(sd, 6),
        "dense_coef": rounded(dense_coef),
        "intercept": float(round(clf.intercept_[0], 5)),
    }
    with open(os.path.join(OUT_MODELS, "url_model.json"), "w", encoding="utf-8") as fh:
        json.dump(model_json, fh, ensure_ascii=False, separators=(",", ":"))

    dense_importance = sorted(zip(F.URL_DENSE_NAMES, dense_coef), key=lambda kv: -abs(kv[1]))
    fig, ax = plt.subplots(figsize=(6, 6))
    names = [n for n, _ in dense_importance][::-1]
    vals = [v for _, v in dense_importance][::-1]
    ax.barh(names, vals, color=["#d64545" if v > 0 else "#2e8b57" for v in vals])
    ax.set_title("Handcrafted URL features (+ = malicious)")
    fig.tight_layout()
    fig.savefig(os.path.join(FIG, "url_feature_weights.png"), dpi=160)
    plt.close(fig)

    out = {
        "dataset": {
            "train_source": "Mitake/PhishingURLsANDBenignURLs (886k URLs, CC-BY-SA-4.0)",
            "rows_after_dedup": int(len(df)),
            "fit": int(len(fit)), "validation": int(len(val)), "test": int(len(test)),
            "split": "GroupShuffleSplit by host (no website in both train and test)",
            "hosts_shared_train_test": len(shared_groups),
        },
        "model_comparison_validation": comparison,
        "chosen_model": {"classifier": "Logistic Regression", "C": best_C,
                          "features": f"{n_char} char 3-5 grams (TF-IDF) + {len(F.URL_DENSE_NAMES)} handcrafted"},
        "test_internal_grouped": {**test_m, "confusion_matrix": cm.tolist()},
        "external_hannousse_2021": piro_m,
        "external_phiusiil_2024_sample": phi_m,
        "handcrafted_feature_weights": [(n, round(float(v), 4)) for n, v in dense_importance],
        "training_seconds": round(time.time() - t0, 1),
    }
    with open(os.path.join(OUT_REPORTS, "url_metrics.json"), "w", encoding="utf-8") as fh:
        json.dump(out, fh, ensure_ascii=False, indent=2, default=float)
    print("done in", round(time.time() - t0, 1), "s; model size:",
          os.path.getsize(os.path.join(OUT_MODELS, "url_model.json")) // 1024, "KB")


if __name__ == "__main__":
    main()
