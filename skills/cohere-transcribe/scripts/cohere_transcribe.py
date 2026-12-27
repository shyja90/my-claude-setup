#!/usr/bin/env python3
"""Cohere Transcribe 2 로 영상·음성을 받아쓴다 (낱말 시각 포함, 내 컴퓨터에서 실행).

  cohere-transcribe 원본.mp4 --output_dir work
  cohere-transcribe --check          # 모델을 내려받고 실행 장치를 확인

결과: <이름>.json (Whisper 와 같은 segments/words 구조), <이름>.srt, <이름>.txt
"""
import argparse
import json
import os
import subprocess
import sys
from pathlib import Path

os.environ.setdefault("HF_HUB_DISABLE_SYMLINKS_WARNING", "1")

import numpy as np

SR = 16000
MAX_S = 30.0      # 이보다 긴 소리는 조용한 지점에서 직접 자른다 (메모리 사용량을 일정하게)
SEARCH_S = 8.0    # 자를 지점을 찾는 범위
MODELS = {"2.0": "CohereLabs/cohere-transcribe-2.0", "nano": "CohereLabs/cohere-transcribe-2.0-nano"}
LANGS = ["ar", "de", "el", "en", "es", "fr", "it", "ja", "ko", "nl", "pl", "pt", "vi", "zh"]


def load_audio(path):
    cmd = ["ffmpeg", "-nostdin", "-v", "error", "-i", str(path), "-vn", "-ac", "1", "-ar", str(SR), "-f", "f32le", "-"]
    try:
        p = subprocess.run(cmd, capture_output=True)
    except FileNotFoundError:
        sys.exit("ffmpeg 를 찾지 못했습니다. 먼저 ffmpeg 를 설치하세요.")
    if p.returncode or not p.stdout:
        sys.exit(f"소리를 읽지 못했습니다: {path}\n{p.stderr.decode('utf-8', 'replace')}")
    return np.frombuffer(p.stdout, dtype=np.float32).copy()


def split_quiet(audio):
    """(시작 샘플, 조각) 목록. 30초를 넘으면 마지막 8초 안에서 가장 조용한 곳에서 자른다."""
    out, i, size, win = [], 0, int(MAX_S * SR), SR // 10
    while len(audio) - i > size:
        lo = i + size - int(SEARCH_S * SR)
        frames = audio[lo:i + size].reshape(-1, win)
        cut = lo + int(np.argmin((frames ** 2).mean(1))) * win + win // 2
        out.append((i, audio[i:cut]))
        i = cut
    if len(audio) > i:
        out.append((i, audio[i:]))
    return out


def merge_words(result, offset, duration):
    """시각을 못 찾은 낱말도 빼지 않고, 앞뒤 낱말 사이 시각을 넣어 aligned=false 로 표시한다."""
    timed = iter(result["chunks"])
    missing = {w["index"]: w["text"] for w in result["unaligned_words"]}
    words = []
    for k in range(len(result["chunks"]) + len(missing)):
        if k in missing:
            words.append({"word": missing[k].strip(), "start": None, "end": None, "aligned": False})
        else:
            c = next(timed)
            words.append({"word": c["text"].strip(), "start": c["timestamp"][0], "end": c["timestamp"][1]})
    k = 0
    while k < len(words):
        if words[k]["start"] is not None:
            k += 1
            continue
        j = k
        while j < len(words) and words[j]["start"] is None:
            j += 1
        a = words[k - 1]["end"] if k else 0.0
        b = max(a, words[j]["start"] if j < len(words) else duration)
        step = (b - a) / (j - k)
        for n in range(k, j):
            words[n]["start"], words[n]["end"] = a + step * (n - k), a + step * (n - k + 1)
        k = j
    for w in words:
        w["start"], w["end"] = round(w["start"] + offset, 2), round(w["end"] + offset, 2)
    return words


def to_segments(words, joiner, max_s=6.0, gap=0.6):
    """문장 끝, 0.6초 이상 쉼, 6초 초과에서 나눈다."""
    groups = []
    for w in words:
        if (not groups or w["start"] - groups[-1][-1]["end"] >= gap or w["end"] - groups[-1][0]["start"] > max_s
                or groups[-1][-1]["word"].endswith((".", "?", "!", "。", "？", "！"))):
            groups.append([])
        groups[-1].append(w)
    return [{"id": n, "start": g[0]["start"], "end": g[-1]["end"],
             "text": joiner.join(w["word"] for w in g), "words": g} for n, g in enumerate(groups)]


def srt_time(t):
    ms = round(t * 1000)
    return f"{ms // 3600000:02}:{ms // 60000 % 60:02}:{ms // 1000 % 60:02},{ms % 1000:03}"


def pick_device(want):
    import torch
    if want in ("auto", "cuda") and torch.cuda.is_available():
        try:  # 드라이버만 맞고 torch 가 이 그래픽카드를 지원하지 않는 경우를 거른다
            (torch.ones(8, 8, device="cuda") @ torch.ones(8, 8, device="cuda")).sum().item()
            return "cuda", torch.cuda.get_device_properties(0).total_memory / 2**30
        except RuntimeError as e:
            print(f"GPU 를 쓸 수 없어 CPU 로 실행합니다: {e}", file=sys.stderr)
    if want == "cuda":
        sys.exit("CUDA GPU 를 쓸 수 없습니다. --device cpu 로 실행하세요.")
    if want == "mps":
        return "mps", 0
    return "cpu", 0


def load_model(name, device, vram):
    import torch
    from transformers import AutoModelForSpeechSeq2Seq, AutoProcessor
    if name == "auto":
        name = "2.0" if device == "cuda" and vram >= 7.5 else "nano"
    dtype = torch.float32
    if device == "cuda":
        dtype = torch.bfloat16 if torch.cuda.is_bf16_supported() else torch.float16
    print(f"모델 {MODELS[name]} · 장치 {device}", file=sys.stderr)
    processor = AutoProcessor.from_pretrained(MODELS[name])
    model = AutoModelForSpeechSeq2Seq.from_pretrained(MODELS[name], dtype=dtype).to(device).eval()
    return MODELS[name], processor, model


def transcribe(audio, processor, model, language, mode, batch):
    pieces = split_quiet(audio)
    words, texts = [], []
    for b in range(0, len(pieces), batch):
        group = pieces[b:b + batch]
        inputs = processor.apply_transcription_request([p for _, p in group], language=language, transcript_mode=mode)
        inputs = inputs.to(model.device, dtype=model.dtype)
        out = model.generate(**inputs, return_alignment_logits=True, max_new_tokens=448)
        rows = processor.decode(out.sequences, skip_special_tokens=True)
        aligned = processor.align_word_timestamps(rows, out.alignment_logits, inputs["attention_mask"], language=language)
        for (start, piece), r in zip(group, aligned):
            texts.append(r["text"].strip())
            words += merge_words(r, start / SR, len(piece) / SR)
        done = (group[-1][0] + len(group[-1][1])) / SR
        print(f"  {done:.0f} / {len(audio) / SR:.0f}초", file=sys.stderr)
    return words, [t for t in texts if t]


def main():
    for s in (sys.stdout, sys.stderr):
        s.reconfigure(encoding="utf-8", errors="replace")
    ap = argparse.ArgumentParser(description="Cohere Transcribe 2 받아쓰기 (낱말 시각 포함)")
    ap.add_argument("input", nargs="*", help="영상·음성 파일")
    ap.add_argument("--language", default="ko", choices=LANGS + ["auto"], help="기본 ko. auto 는 자동 감지")
    ap.add_argument("--model", default="auto", choices=["auto", *MODELS], help="auto: 8GB급 이상 GPU 면 2.0, 아니면 nano")
    ap.add_argument("--mode", default="verbatim", choices=["verbatim", "clean"], help="clean 은 군말·반복을 뺀다")
    ap.add_argument("--device", default="auto", choices=["auto", "cuda", "cpu", "mps"])
    ap.add_argument("--batch", type=int, default=0, help="한 번에 처리할 조각 수 (메모리가 모자라면 1)")
    ap.add_argument("--output_dir", default=".")
    ap.add_argument("--check", action="store_true", help="모델을 받아서 불러오기만 한다")
    a = ap.parse_args()
    if not a.input and not a.check:
        ap.error("파일을 하나 이상 지정하세요.")
    for f in a.input:
        if not Path(f).is_file():
            sys.exit(f"파일이 없습니다: {f}")
    stems = [Path(f).stem for f in a.input]
    if len(set(stems)) != len(stems):
        sys.exit("이름이 같은 파일이 있어 결과가 겹칩니다. 따로 실행하세요.")

    device, vram = pick_device(a.device)
    model_id, processor, model = load_model(a.model, device, vram)
    if a.check:
        print("준비 완료")
    language = None if a.language == "auto" else a.language
    joiner = "" if language in ("ja", "zh") else " "
    out_dir = Path(a.output_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    for f in a.input:
        print(f"받아쓰기: {f}", file=sys.stderr)
        audio = load_audio(f)
        words, texts = transcribe(audio, processor, model, language, a.mode, a.batch or (4 if device == "cuda" else 1))
        segs = to_segments(words, joiner)
        base = out_dir / Path(f).stem
        data = {"text": joiner.join(texts), "language": a.language, "model": model_id, "mode": a.mode, "segments": segs}
        Path(f"{base}.json").write_text(json.dumps(data, ensure_ascii=False, indent=1), encoding="utf-8")
        Path(f"{base}.txt").write_text("\n".join(texts) + "\n", encoding="utf-8")
        Path(f"{base}.srt").write_text("".join(
            f"{s['id'] + 1}\n{srt_time(s['start'])} --> {srt_time(s['end'])}\n{s['text']}\n\n" for s in segs), encoding="utf-8")
        loose = sum(not w.get("aligned", True) for w in words)
        print(f"저장: {base}.json / .srt / .txt (낱말 {len(words)}개, 시각 추정 {loose}개)")


if __name__ == "__main__":
    main()
