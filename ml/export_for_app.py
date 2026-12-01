"""
1. Re-creates the exported models as real scikit-learn objects (from the JSON
   weights) and computes reference predictions with scikit-learn itself.
2. Writes app/assets/data/test_vectors.json used by the Flutter parity test
   (proves the Dart inference == scikit-learn inference).
3. Writes app/assets/models/metrics_summary.json shown in the app.
4. Copies the model JSON files into the Flutter assets.

Run after train_message_model.py and train_url_model.py.
"""
from __future__ import annotations

import json
import os
import shutil

import numpy as np
import pandas as pd
import scipy.sparse as sp
from sklearn.feature_extraction.text import TfidfVectorizer

import features as F

HERE = os.path.dirname(os.path.abspath(__file__))
APP = os.path.join(HERE, "..", "app")
MODELS = os.path.join(HERE, "models")
REPORTS = os.path.join(HERE, "reports")
DATA = os.path.join(HERE, "data")


def load(name):
    with open(os.path.join(MODELS, name), encoding="utf-8") as fh:
        return json.load(fh)


def sk_vectorizer(model, analyzer):
    vec = TfidfVectorizer(analyzer=analyzer, sublinear_tf=True, vocabulary=model["terms"], dtype=np.float64)
    vec.fit(["dummy"])  # sets up vocabulary; idf replaced below
    vec.idf_ = np.array(model["idf"], dtype=np.float64)
    return vec


def softmax(z):
    z = z - z.max(axis=1, keepdims=True)
    e = np.exp(z)
    return e / e.sum(axis=1, keepdims=True)


def main():
    msg = load("message_model.json")
    cat = load("category_model.json")
    url = load("url_model.json")

    # ------------------------------------------------------------- messages
    test = pd.read_csv(os.path.join(DATA, "hf", "rasheq_test.csv"))
    sample = pd.concat([test[test.label == l].sample(25, random_state=1) for l in ["safe", "spam", "scam"]])
    uci = pd.read_csv(os.path.join(DATA, "SMSSpamCollection"), sep="\t", header=None, names=["label", "text"], quoting=3)
    texts = list(sample.text) + list(uci.sample(25, random_state=1).text) + [
        "URGENT! Your account has been SUSPENDED. Verify at http://paypa1-secure.top/login now or call +1 (800) 555-0199. Win $500!",
        "مبروك! لقد ربحت جائزة ١٠٠٠٠٠٠ دينار من زين كاش، أرسل رمز التحقق إلى 07701234567",
        "Hey, are we still meeting at the library at 4? ok.see you",
        "Your parcel usps-redeliver.top/abc is waiting. Pay £1.99 fee: www.royalmail-fee.com",
        "Contact me at john.doe@example.com or visit example.co.uk/path?q=1",
        "😀 Ünïcödé tëst — naïve café!! 100% FREE!!!",
        "",
        "a",
    ]
    vec = sk_vectorizer(msg, F.message_analyzer)
    X = vec.transform(texts)
    probs = softmax(X @ np.array(msg["coef"]).T + np.array(msg["intercept"]))
    cvec = sk_vectorizer(cat, F.message_word_analyzer)
    cprobs = softmax(cvec.transform(texts) @ np.array(cat["coef"]).T + np.array(cat["intercept"]))

    messages = [
        {"text": t, "tokens": F.message_tokens(t), "n_features": len(F.message_analyzer(t)),
         "probs": [float(p) for p in probs[i]], "category_probs": [float(p) for p in cprobs[i]]}
        for i, t in enumerate(texts)
    ]

    # ------------------------------------------------------------------ urls
    mit = pd.read_csv(os.path.join(DATA, "hf", "mitake.csv")).sample(60, random_state=7)
    piro = pd.read_parquet(os.path.join(DATA, "hf", "piro_test.parquet")).sample(40, random_state=7)
    urls = list(mit.url.astype(str)) + list(piro.url) + [
        "http://user@192.168.1.10:8080/login.php?x=1&y=2",
        "https://www.PayPal.com/",
        "bit.ly/3abc",
        "secure-login.paypal.com.verify-account.xyz/webscr?cmd=_login",
        "https://xn--pple-43d.com/",
        "https://bücher.example/straße",
        "WWW.EXAMPLE.COM/",
        "ftp://files.example.org/a_b~c%20d.zip",
    ]
    uvec = sk_vectorizer(url, F.url_char_analyzer)
    Xc = uvec.transform(urls)
    D = np.array([F.url_dense_features(u) for u in urls])
    Dz = (D - np.array(url["dense_mean"])) / np.array(url["dense_std"])
    logit = Xc @ np.array(url["coef"]) + Dz @ np.array(url["dense_coef"]) + url["intercept"]
    uprob = 1 / (1 + np.exp(-logit))
    url_vectors = [
        {"url": u, "normalized": F.normalize_url(u), "dense": [float(x) for x in D[i]],
         "n_grams": len(F.url_char_analyzer(u)), "prob": float(uprob[i])}
        for i, u in enumerate(urls)
    ]

    os.makedirs(os.path.join(APP, "test", "fixtures"), exist_ok=True)
    with open(os.path.join(APP, "test", "fixtures", "test_vectors.json"), "w", encoding="utf-8") as fh:
        json.dump({"messages": messages, "urls": url_vectors}, fh, ensure_ascii=False, indent=1)

    # --------------------------------------------------------------- metrics
    with open(os.path.join(REPORTS, "message_metrics.json"), encoding="utf-8") as fh:
        mm = json.load(fh)
    with open(os.path.join(REPORTS, "url_metrics.json"), encoding="utf-8") as fh:
        um = json.load(fh)

    def pick(d):
        return {k: round(float(d[k]), 4) for k in ["accuracy", "precision", "recall", "f1", "roc_auc"] if k in d}

    summary = {
        "message": {
            "train_size": mm["dataset"]["train"],
            "test_size": mm["dataset"]["test"],
            "binary": pick(mm["test_binary_harmful_vs_safe"]),
            "three_class": {"accuracy": round(mm["test_3class"]["accuracy"], 4),
                            "macro_f1": round(mm["test_3class"]["macro_f1"], 4)},
            "external_uci": pick(mm["external_uci_sms"]),
        },
        "category": {
            "accuracy": round(mm["category_model"]["accuracy"], 4),
            "weighted_f1": round(mm["category_model"]["weighted_f1"], 4),
            "n_categories": len(mm["category_model"]["categories"]),
        },
        "url": {
            "train_size": um["dataset"]["fit"],
            "test_size": um["dataset"]["test"],
            "test": pick(um["test_internal_grouped"]),
            "external_hannousse": pick(um["external_hannousse_2021"]),
            "external_phiusiil": pick(um["external_phiusiil_2024_sample"]),
        },
    }
    with open(os.path.join(APP, "assets", "models", "metrics_summary.json"), "w", encoding="utf-8") as fh:
        json.dump(summary, fh, indent=1)

    for name in ["message_model.json", "category_model.json", "url_model.json"]:
        shutil.copy(os.path.join(MODELS, name), os.path.join(APP, "assets", "models", name))
    shutil.copy(os.path.join(HERE, "shared_config.json"), os.path.join(APP, "assets", "data", "shared_config.json"))
    print(json.dumps(summary, indent=1))


if __name__ == "__main__":
    main()
