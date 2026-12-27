---
name: cohere-transcribe
description: Cohere Transcribe 2로 영상·음성을 내 컴퓨터에서 받아쓰고, 낱말마다 시작·끝 시각이 붙은 JSON과 SRT 자막, 텍스트를 만든다. 한국어 포함 14개 언어를 지원하고 군말을 살리거나 뺄 수 있다. 사용자가 받아쓰기, 전사, 음성을 텍스트로, 자막 파일(SRT) 뽑아 줘, 낱말 타임스탬프, 회의·인터뷰 녹음 정리, Cohere Transcribe 등을 요청할 때 사용한다. 쇼츠 편집 자체는 shorts-* 스킬을 쓴다.
---

# Cohere Transcribe 2 받아쓰기

파일은 외부로 보내지 않고 컴퓨터 안에서 처리한다. API 키가 필요 없다(모델은 Apache 2.0, 처음 한 번만 내려받는다).

## 1. 설치 확인

```bash
cohere-transcribe --check
```

명령이 없으면 `my-claude-setup` 저장소의 `setup.ps1`(Windows)이나 `setup.sh`(Mac)를 다시 실행하도록 안내한다. 이미 깔린 항목은 건너뛴다.

## 2. 실행

```bash
cohere-transcribe 원본.mp4 --output_dir work
```

| 옵션 | 뜻 |
|---|---|
| `--language ko` | 기본 `ko`. `ar de el en es fr it ja ko nl pl pt vi zh` 또는 `auto`. 언어를 알면 꼭 지정한다(짧은 소리는 자동 감지가 덜 정확함) |
| `--mode verbatim` / `clean` | 기본 `verbatim`은 군말·반복을 그대로 적는다. `clean`은 뺀다 |
| `--model auto` / `2.0` / `nano` | `auto`는 8GB급 이상 NVIDIA GPU면 2.0(2B), 아니면 nano(450M) |
| `--batch 1` | GPU 메모리가 모자랄 때 |

- **영상 편집용이면 `verbatim`.** 군말 위치를 알아야 컷할 수 있다. 읽을 글이 필요하면 `clean`.
- 영상 파일을 그대로 넣어도 된다. 긴 파일은 조용한 지점에서 30초 이하로 나눠 처리한다.

## 3. 결과

`work/원본.json`, `.srt`, `.txt`. JSON은 Whisper와 같은 구조라 shorts 스킬의 낱말 정렬 자료로도 쓸 수 있다.

```json
{"text": "...", "segments": [{"id": 0, "start": 0.4, "end": 2.1, "text": "...",
  "words": [{"word": "안녕하세요", "start": 0.4, "end": 1.0}]}]}
```

- `"aligned": false`인 낱말은 시각을 찾지 못해 앞뒤로 추정한 값이다. 컷 지점으로 쓰기 전에 확인한다.
- SRT는 문장 끝, 0.6초 이상 쉼, 6초 초과에서 나눈 초안이다. 쇼츠 자막은 `shorts-rules` 기준으로 다시 나눈다.

## 4. 마무리 확인

- 고유명사·숫자·전문 용어를 훑어보고 의심스러운 곳을 사용자에게 알린다. 모르는 말을 지어내 고치지 않는다.
- 제작사가 낱말 시각의 정확도를 평가한 언어는 영어·프랑스어·네덜란드어뿐이다. 한국어는 몇 군데를 소리와 맞춰 본다.

## 못 하는 것

- 화자 구분: 필요하면 WhisperX `--diarize`를 쓴다.
- 사용자 단어장·프롬프트 지정, 실시간 받아쓰기, 번역.
