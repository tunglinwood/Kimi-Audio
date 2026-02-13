#!/usr/bin/env python
"""Normalize Chinese text for ASR transcripts.

- Unicode NFKC normalization (full-width -> half-width)
- Collapse whitespace
- Strip leading/trailing spaces

Adjust mappings as needed for your downstream tasks.
"""
from __future__ import annotations

import argparse
import json
import re
import unicodedata
from pathlib import Path


WHITESPACE_RE = re.compile(r"\s+")


def normalize_text(text: str) -> str:
    text = unicodedata.normalize("NFKC", text)
    text = WHITESPACE_RE.sub(" ", text)
    return text.strip()


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--field", type=str, default="text")
    args = parser.parse_args()

    args.output.parent.mkdir(parents=True, exist_ok=True)
    with args.input.open("r", encoding="utf-8") as f_in, args.output.open(
        "w", encoding="utf-8"
    ) as f_out:
        for line in f_in:
            row = json.loads(line)
            if args.field in row and isinstance(row[args.field], str):
                row[args.field] = normalize_text(row[args.field])
            f_out.write(json.dumps(row, ensure_ascii=False) + "\n")


if __name__ == "__main__":
    main()
