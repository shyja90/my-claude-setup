---
name: shorts-quick-edit
description: 폴더 안의 원본 영상 하나를 한국어 자막 세로 쇼츠(1080×1920)로 한 번에 편집한다. 가장 궁금증을 주는 문장으로 첫 3초 훅, 군말·긴 쉼 컷, 얼굴 중심 세로 크롭, 자연스러운 한국어 자막(번역 포함)과 핵심어 강조, 배경음악까지 넣고, 편집안을 보여 준 뒤 승인받으면 렌더한다. 사용자가 쇼츠·릴스·틱톡·숏폼 만들어 줘, 세로 영상으로 편집, 자막 넣어 줘, 영상 짧게 잘라 줘 등을 요청할 때 사용한다. 스타일 가이드가 있으면 shorts-edit을, 긴 영상 하나에서 여러 편을 뽑으려면 shorts-from-long을 쓴다.
---

# 빠른 쇼츠 편집 (가이드 없이 한 편)

원본 영상 하나 → 한국어 자막 세로 쇼츠 한 편.
**먼저 `shorts-rules` 스킬(`~/.claude/skills/shorts-rules/SKILL.md`)을 읽는다.** 자막·훅·컷·소리·검수 기준은 모두 거기에 있고, 이 스킬은 순서와 도구만 정한다.

## 진행 원칙

- 중간에 질문하지 않는다. 애매한 점은 가장 그럴듯하게 정하고 이유를 `편집노트.md`에 적는다.
- **멈추는 곳은 "렌더 전 미리보기 승인" 한 번뿐**이다.
- 원본은 건드리지 않는다. 이미 편집된 영상(자막이 구워진 것 등)은 원본으로 쓰지 않는다.
- 진행은 결과 파일로 확인한다. 도구의 상태 표시만 보고 "끝났다/아직이다"를 단정하지 않는다.

## 입력 (말하지 않으면 기본값, 노트 맨 앞에 "빠진 입력과 쓴 기본값")

- 원본: 작업 폴더의 영상. 여러 개면 가장 긴 것 하나, 또는 사용자가 지정한 것
- 길이·분위기: 내용을 보고 정한다(15–60초)
- 자막 말투: 해요체 / 포인트 컬러: 원본 화면과 어울리는 색 하나(노란 #FFD43B 기본)
- 배경음악: 있음 / 결과 폴더: `쇼츠/v1/`

---

## 1. 환경 확인 (1분)

```bash
ffmpeg -version | head -1
ffprobe -version | head -1
whisper --help >/dev/null && echo whisper-ok
python3 -c "import whisperx" 2>/dev/null && echo whisperx-ok
npx hyperframes --version 2>/dev/null || echo "hyperframes: 플러그인으로 확인"
```

- 음성 정렬: WhisperX가 있으면 낱말 정렬에 쓰고, 없으면 `whisper --word_timestamps True`.
- 렌더: HyperFrames(HTML + GSAP) 플러그인이 있으면 자막·움직임에 쓰고, 없으면 ffmpeg + ASS 자막으로 대신한다.
- 막힌 도구는 원인을 노트에 적고 가장 가까운 정식 대체 수단을 쓴다.
- Windows에서 `python3`가 없으면 `python`을 쓴다.

## 2. 원본 분석

1. `ffprobe`로 해상도·fps·길이·오디오 채널을 적는다.
2. 음성 인식 + 낱말 시각:
   ```bash
   whisper 원본.mp4 --model medium --word_timestamps True --output_format json --output_dir 쇼츠/v1/work
   ```
   언어를 자동 감지하고, 한국어가 아니면 번역 대상으로 표시한다.
3. 바닥 소음과 쉼 찾기:
   ```bash
   ffmpeg -i 원본.mp4 -af silencedetect=noise=-35dB:d=0.3 -f null - 2>&1 | grep silence_
   ```
   noise 값은 원본 바닥 소음 + 6dB로 조정한다.
4. 1초 간격으로 프레임을 뽑아 직접 본다(얼굴 위치, 장면 변화, 강한 그림 찾기):
   ```bash
   ffmpeg -i 원본.mp4 -vf fps=1,scale=480:-1 쇼츠/v1/work/f_%04d.jpg
   ```
5. 말 속도(분당 단어/음절)를 적는다.

## 3. 편집안 만들기

1. **훅**: `shorts-rules` 2장대로 후보 3개 → 1개 선택 → 맨 앞으로.
2. **길이와 분위기**: 내용 밀도를 보고 목표 길이를 정한다. 넘치면 덜 중요한 문장을 통째로 뺀다(문장 중간은 자르지 않는다).
3. **컷 목록**: 군말·더듬음·긴 쉼을 `shorts-rules` 3장 기준으로 표로 만든다(시작–끝, 이유, 이음매 소음 dB).
4. **세로 크롭**: 프레임을 보고 샷마다 얼굴 중심 x와 눈높이를 정한다. 사람이 움직이는 구간은 키프레임을 2–4개 둔다. 결과를 표로(시각 / 중심 x / 확대 배율).
5. **자막 묶음**: `shorts-rules` 5장대로 나누고, 묶음마다 강조어 0–2개를 표시한다. 번역이 필요하면 문장 단위로 번역한 뒤 나눈다.
6. **배경음악**: 분위기(차분/경쾌/진지/감성) × 템포를 정하고, 사용 허락이 분명한 곡을 고른다.
   - `openverse-sfx` 스킬이 있으면 그걸로 라이선스가 확인된 음원을 찾는다.
   - 음악 생성 도구가 연결되어 있으면 연주곡을 만든다.
   - 둘 다 안 되면 사용자에게 받을 곡 조건(분위기·BPM·길이)을 노트에 적고, 무음 대신 은은한 룸톤을 깐다.
7. **효과음**: 훅 직후, 화면 전환, 강조어 등장에만. `earshot` 또는 HyperFrames 기본 라이브러리에서 고른다. 음정 있는 소리 금지.

## 4. 미리보기 만들기 → ★ 승인 (유일한 멈춤)

1. 저화질(720×1280) 확인용 영상을 렌더한다. 자막·크롭·음악 모두 최종과 같게.
2. 장면별 스틸 6–10장을 뽑는다(자막 입힌 상태).
3. 직접 확인: 첫 3초, 컷 이음매 앞뒤, 끝 화면, 대비가 약해 보이는 곳.
4. 사용자에게 보여 준다:
   - 편집안 표(시각 / 자막 / 강조어 / 컷 / 효과음 / 음악)
   - 훅으로 고른 문장과 이유, 최종 길이
   - 스틸과 확인용 영상 — "내용은 최종과 같고 화질만 낮아요"
   - "승인하시면 최종 렌더를 시작할게요. 고칠 곳이 있으면 시각과 함께 알려 주세요."
5. 피드백이 오면 고쳐서 v1.1로 다시 보여 준다.

## 5. 최종 렌더

### HyperFrames 경로 (권장)
- 원본 영상을 크롭·컷한 세로 영상을 ffmpeg로 먼저 굽는다(크롭·확대·컷은 영상 화소에 굽는다).
- 그 위에 HyperFrames 컴포지션으로 자막 레이어를 올린다: 묶음마다 HTML 요소, GSAP 타임라인으로 등장 움직임(`shorts-rules` 5장 움직임 값).
- 오디오는 ffmpeg로 섞는다.

### ffmpeg 단독 경로 (대체)
```bash
# 1) 컷 + 세로 크롭 (구간마다 crop 값을 바꾸려면 구간별로 잘라 concat)
ffmpeg -i 원본.mp4 -vf "crop=ih*9/16:ih:X:0,scale=1080:1920:flags=lanczos,fps=30" -c:a aac seg_01.mp4
# 2) 자막(ASS)과 배경음악 더킹 + 음량 맞추기
ffmpeg -i cut.mp4 -i bgm.mp3 -filter_complex \
 "[0:v]ass=subs.ass[v];\
  [0:a]asplit=2[voice][key];[1:a]volume=0.35[bgm];\
  [bgm][key]sidechaincompress=threshold=0.03:ratio=8:attack=20:release=300[duck];\
  [voice][duck]amix=inputs=2:duration=first:normalize=0,loudnorm=I=-15:TP=-1:LRA=11[a]" \
 -map "[v]" -map "[a]" -c:v libx264 -crf 18 -preset veryfast -c:a aac -b:a 192k 최종.mp4
```
- ASS 자막: Pretendard, 흰 글자, 외곽선 4px 검정, 강조어는 `{\fscx140\fscy140}` + 색 박스.
- loudnorm은 2패스로 정확히 맞춘다(1패스 측정값을 2패스에 넣는다).

### 폰 확인용
```bash
ffmpeg -i 최종.mp4 -vf scale=720:1280 -c:v libx264 -crf 28 -preset veryfast -c:a aac -b:a 128k 폰확인용.mp4
```
30MB를 넘으면 crf를 올린다.

## 6. 검수

`shorts-rules` 10장 목록을 렌더된 파일로 확인한다.
- 대비: 자막이 있는 프레임 10곳 이상을 뽑아 글자색과 바로 뒤 배경색으로 대비비를 계산한다.
- 음량: `ffmpeg -i 최종.mp4 -af loudnorm=print_format=summary -f null -`로 LUFS·피크를 잰다.
- 실패는 최대 2번 고치고, 남은 것은 그대로 보고한다.

## 7. 마지막 답변 (쉬운 말로 짧게)

- 최종 길이, 훅으로 쓴 문장
- 핵심 수치 3–5개(컷 수, 줄인 시간, 자막 묶음 수, LUFS, 대비 최저값)
- 파일 위치(최종, 폰확인용, 편집노트)
- 귀로 확인할 시각 2–3곳
- 음악 출처와 라이선스
