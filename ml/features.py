"""
Feature extraction shared by training and the mobile app.

Everything in this file is re-implemented 1:1 in Dart
(app/lib/core/ml/feature_extractor.dart). The test vectors exported by
export_test_vectors.py are used by the Flutter unit tests to prove that the
Dart implementation produces the same probabilities as scikit-learn.

Rules followed to keep Python and Dart identical:
  * every regular expression is ASCII-only (re.ASCII) because Dart/JS regex
    character classes such as \\w, \\d and \\b are ASCII-only;
  * no locale dependent behaviour; text is lower-cased with str.lower() which
    for the characters we keep (a-z, Arabic letters) matches Dart toLowerCase().
"""
from __future__ import annotations

import json
import math
import os
import re

_HERE = os.path.dirname(os.path.abspath(__file__))
with open(os.path.join(_HERE, "shared_config.json"), encoding="utf-8") as fh:
    CONFIG = json.load(fh)

KNOWN_TLDS = sorted(set(CONFIG["known_tlds"]), key=lambda s: (-len(s), s))
SUSPICIOUS_TLDS = set(CONFIG["suspicious_tlds"])
SHORTENERS = set(CONFIG["url_shorteners"])
URL_KEYWORDS = CONFIG["url_keywords"]
URL_FILE_EXTS = CONFIG["url_file_exts"]

# ---------------------------------------------------------------------------
# Arabic normalisation
# ---------------------------------------------------------------------------
_ARABIC_DIGITS = {ord(c): str(i) for i, c in enumerate("٠١٢٣٤٥٦٧٨٩")}
_ARABIC_DIGITS.update({ord(c): str(i) for i, c in enumerate("۰۱۲۳۴۵۶۷۸۹")})
_ARABIC_MAP = {
    ord("أ"): "ا", ord("إ"): "ا", ord("آ"): "ا", ord("ٱ"): "ا",
    ord("ة"): "ه", ord("ى"): "ي", ord("ؤ"): "و", ord("ئ"): "ي",
}
_RE_TASHKEEL = re.compile("[ً-ْـ]")


def normalize_arabic(text: str) -> str:
    text = text.translate(_ARABIC_DIGITS).translate(_ARABIC_MAP)
    return _RE_TASHKEEL.sub("", text)


# ---------------------------------------------------------------------------
# Message features
# ---------------------------------------------------------------------------
_TLD_ALT = "|".join(re.escape(t) for t in KNOWN_TLDS)
RE_URL_SCHEME = re.compile(r"(?:https?://|www\.)[^\s]+", re.ASCII)
RE_EMAIL = re.compile(r"[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}", re.ASCII)
RE_DOMAIN = re.compile(
    r"\b[a-z0-9][a-z0-9-]*(?:\.[a-z0-9-]+)*\.(?:" + _TLD_ALT + r")\b(?:/[^\s]*)?",
    re.ASCII,
)
RE_PHONE = re.compile(r"\+?[0-9][0-9 ()-]{6,}[0-9]", re.ASCII)
RE_CURRENCY = re.compile("[$€£¥₦₹]")
RE_DIGITS = re.compile(r"[0-9]+", re.ASCII)
RE_TOKEN = re.compile("[a-zء-ي]+")

PLACEHOLDERS = [
    ("<url>", " xurl "),
    ("<email_address>", " xemail "),
    ("<phone_number>", " xphone "),
    ("<number>", " xnum "),
]


def normalize_message(text: str) -> str:
    t = normalize_arabic(text.lower())
    for src, dst in PLACEHOLDERS:
        t = t.replace(src, dst)
    t = RE_URL_SCHEME.sub(" xurl ", t)
    t = RE_EMAIL.sub(" xemail ", t)
    t = RE_DOMAIN.sub(" xurl ", t)
    t = RE_PHONE.sub(" xphone ", t)
    t = RE_CURRENCY.sub(" xcur ", t)
    t = RE_DIGITS.sub(" xnum ", t)
    t = t.replace("!", " xexcl ")
    return t


def message_tokens(text: str) -> list[str]:
    return [tok for tok in RE_TOKEN.findall(normalize_message(text)) if len(tok) >= 2]


def char_grams(token: str, n_min: int = 3, n_max: int = 5) -> list[str]:
    padded = " " + token + " "
    grams = []
    for n in range(n_min, n_max + 1):
        for i in range(0, len(padded) - n + 1):
            grams.append("#" + padded[i:i + n])
    return grams


def message_analyzer(text: str, use_chars: bool = True) -> list[str]:
    """Word unigrams + word bigrams + character 3-5 grams (prefixed with '#')."""
    toks = message_tokens(text)
    feats = list(toks)
    feats += [toks[i] + " " + toks[i + 1] for i in range(len(toks) - 1)]
    if use_chars:
        for tok in toks:
            feats += char_grams(tok)
    return feats


def message_word_analyzer(text: str) -> list[str]:
    return message_analyzer(text, use_chars=False)


# ---------------------------------------------------------------------------
# URL features
# ---------------------------------------------------------------------------
RE_SCHEME = re.compile(r"^[a-z][a-z0-9+.-]*://", re.ASCII)
RE_IPV4 = re.compile(r"^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$", re.ASCII)
RE_PORT = re.compile(r":[0-9]+$", re.ASCII)


def normalize_url(url: str) -> str:
    u = url.strip().lower()
    u = RE_SCHEME.sub("", u)
    if u.startswith("www."):
        u = u[4:]
    if u.endswith("/"):
        u = u[:-1]
    return u


def split_url(u: str) -> tuple[str, str, bool]:
    """Split a *normalised* url into (host, rest, has_port). rest starts with / ? or #."""
    cut = len(u)
    for ch in "/?#":
        idx = u.find(ch)
        if idx != -1 and idx < cut:
            cut = idx
    host, rest = u[:cut], u[cut:]
    if "@" in host:
        host = host[host.rfind("@") + 1:]
    bare = RE_PORT.sub("", host)
    return bare, rest, bare != host


def shannon_entropy(s: str) -> float:
    if not s:
        return 0.0
    counts: dict[str, int] = {}
    for ch in s:
        counts[ch] = counts.get(ch, 0) + 1
    n = len(s)
    return -sum((c / n) * math.log2(c / n) for c in counts.values())


URL_DENSE_NAMES = [
    "log_len_url", "log_len_host", "log_len_rest", "host_dots", "host_hyphens",
    "host_digit_ratio", "url_digit_ratio", "is_ip", "has_at", "path_slashes",
    "n_question", "n_equal", "n_amp", "n_percent", "n_tilde", "n_underscore",
    "has_punycode", "has_port", "suspicious_tld", "tld_len", "keyword_count",
    "is_shortener", "host_entropy", "risky_file_ext", "longest_host_label",
]


def url_dense_features(raw_url: str) -> list[float]:
    u = normalize_url(raw_url)
    host, rest, has_port = split_url(u)
    labels = [l for l in host.split(".") if l]
    tld = labels[-1] if labels else ""
    n_url = max(len(u), 1)
    n_host = max(len(host), 1)
    keyword_count = sum(1 for k in URL_KEYWORDS if k in u)
    risky_ext = 1.0 if any(e in rest for e in URL_FILE_EXTS) else 0.0
    return [
        math.log1p(len(u)),
        math.log1p(len(host)),
        math.log1p(len(rest)),
        float(host.count(".")),
        float(host.count("-")),
        sum(1 for c in host if "0" <= c <= "9") / n_host,
        sum(1 for c in u if "0" <= c <= "9") / n_url,
        1.0 if RE_IPV4.match(host) else 0.0,
        1.0 if "@" in u else 0.0,
        float(rest.count("/")),
        float(u.count("?")),
        float(u.count("=")),
        float(u.count("&")),
        float(u.count("%")),
        float(u.count("~")),
        float(u.count("_")),
        1.0 if "xn--" in host else 0.0,
        1.0 if has_port else 0.0,
        1.0 if tld in SUSPICIOUS_TLDS else 0.0,
        float(len(tld)),
        float(keyword_count),
        1.0 if host in SHORTENERS else 0.0,
        shannon_entropy(host),
        risky_ext,
        float(max((len(l) for l in labels), default=0)),
    ]


def url_char_analyzer(raw_url: str) -> list[str]:
    u = "^" + normalize_url(raw_url) + "$"
    grams = []
    for n in range(3, 6):
        for i in range(0, len(u) - n + 1):
            grams.append(u[i:i + n])
    return grams
