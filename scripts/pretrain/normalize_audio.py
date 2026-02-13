#!/usr/bin/env python
"""Normalize audio to 16kHz mono under a mirrored output tree.

If audio is already 16kHz mono, the output is a symlink to save space.
Otherwise, it is resampled with ffmpeg.
"""
from __future__ import annotations

import argparse
import subprocess
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import soundfile as sf


TARGET_SR = 16000
TARGET_CH = 1


def needs_resample(path: Path) -> bool:
    info = sf.info(str(path))
    return info.samplerate != TARGET_SR or info.channels != TARGET_CH


def ensure_parent(path: Path) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)


def convert_with_ffmpeg(src: Path, dst: Path) -> None:
    ensure_parent(dst)
    cmd = [
        "ffmpeg",
        "-y",
        "-i",
        str(src),
        "-ac",
        str(TARGET_CH),
        "-ar",
        str(TARGET_SR),
        str(dst),
    ]
    subprocess.run(cmd, check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def link_or_convert(src: Path, dst: Path) -> None:
    if dst.exists():
        return
    if needs_resample(src):
        convert_with_ffmpeg(src, dst)
    else:
        ensure_parent(dst)
        dst.symlink_to(src)


def iter_audio_files(root: Path) -> list[Path]:
    return [p for p in root.rglob("*.wav") if p.is_file()]


def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--input-root", type=Path, required=True)
    parser.add_argument("--output-root", type=Path, required=True)
    parser.add_argument("--jobs", type=int, default=8)
    args = parser.parse_args()

    files = iter_audio_files(args.input_root)
    if not files:
        raise SystemExit(f"No wav files found under {args.input_root}")

    def handle(path: Path) -> None:
        rel = path.relative_to(args.input_root)
        out_path = args.output_root / rel
        link_or_convert(path, out_path)

    with ThreadPoolExecutor(max_workers=args.jobs) as pool:
        list(pool.map(handle, files))


if __name__ == "__main__":
    main()
