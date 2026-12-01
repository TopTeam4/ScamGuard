#!/usr/bin/env bash
# Downloads every dataset used to train / evaluate the models.
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p data/hf && cd data
curl -L -o sms.zip "https://archive.ics.uci.edu/static/public/228/sms+spam+collection.zip" && unzip -o -q sms.zip && rm sms.zip
curl -L -o phiusiil.zip "https://archive.ics.uci.edu/static/public/967/phiusiil+phishing+url+dataset.zip" && unzip -o -q phiusiil.zip && rm phiusiil.zip
cd hf
HF=https://huggingface.co/datasets
for s in train val test; do curl -L -o "rasheq_$s.csv" "$HF/rasheq/scam-shield-sms/resolve/main/$s.csv"; done
curl -L -o mitake.csv "$HF/Mitake/PhishingURLsANDBenignURLs/resolve/main/PhishBenignDataset.csv"
for s in train test; do curl -L -o "piro_$s.parquet" "$HF/pirocheto/phishing-url/resolve/main/data/$s.parquet"; done
echo "datasets ready"
