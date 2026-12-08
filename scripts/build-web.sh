#!/usr/bin/env bash
set -euo pipefail

flutter build web --release --no-pub
python3 scripts/prepare-offline.py
