---
name: iphone-photo-prompt
description: 이미지 생성 프롬프트를 "아이폰으로 찍은 듯한" 자연스러운 사진 감성으로 작성한다. 사용자가 이미지 생성 프롬프트, 사진 프롬프트, AI 이미지, 아이폰 감성, 폰카 느낌, 일상 스냅, 인스타 감성, shot on iPhone, candid photo 등을 요청하거나, 사실적인 사진 이미지를 만들 프롬프트가 필요할 때 사용한다. Midjourney, GPT 이미지, Gemini(Nano Banana), Flux, Stable Diffusion 등 모델에 맞춰 출력한다.
---

# 아이폰 감성 이미지 프롬프트

목표: 결과물이 "AI가 만든 화보"가 아니라 **누군가 아이폰으로 무심하게 찍은 진짜 사진**처럼 보이게 하는 것.

## 1. 아이폰 사진처럼 보이게 하는 요소

프롬프트에 장면에 맞는 것을 골라 넣는다. 전부 넣지 않는다.

**카메라·렌즈**
- `shot on iPhone 16 Pro` (또는 15 Pro / 14 Pro) — 기본으로 넣는다
- 기본 화각: `1x main camera, 24mm` — 일상 스냅, 음식, 인물
- 넓게: `0.5x ultra-wide` — 여행, 실내 전경, 단체 사진 (가장자리 살짝 왜곡)
- 셀카: `front camera selfie, arm's length` — 얼굴이 살짝 넓게 왜곡됨
- 거울 셀카: `mirror selfie, phone visible in hand`

**아이폰 특유의 화질**
- 배경 흐림이 거의 없음: `deep depth of field, everything in focus` (작은 센서라 기본적으로 배경이 선명함)
- 예외: 인물 모드를 원할 때만 `Portrait mode, soft digital background blur`
- `Smart HDR look, slightly lifted shadows, bright sky retained`
- `natural colors, slightly warm white balance`
- 어두운 곳: `Night mode, slight noise, smeared fine detail`
- 플래시: `direct on-camera flash, harsh shadows behind subject, slightly overexposed faces` (Y2K·파티 감성)

**구도·순간**
- `candid, unposed, caught mid-moment`
- `casual framing, slightly off-center, slightly tilted horizon`
- `vertical 3:4 photo` (아이폰 기본 비율) 또는 `9:16` (스토리·릴스)
- 손이나 물건이 화면 가장자리에 걸림: `hand partially in frame`
- 위에서 내려 찍은 음식: `overhead shot from standing height`

**현실감 디테일**
- `natural skin texture, visible pores, no retouching`
- `everyday clutter in background`
- `slight motion blur on moving hands`
- `light lens flare from window`, `fingerprint smudge haze` (가끔만)

## 2. 넣지 말아야 할 단어 (화보·AI 느낌이 나는 단어)

`professional photography`, `DSLR`, `85mm f/1.4`, `bokeh`(인물 모드가 아닐 때), `studio lighting`, `cinematic`, `8k`, `ultra-detailed`, `masterpiece`, `award-winning`, `hyperrealistic`, `perfect skin`, `dramatic lighting`, `octane render`

이런 단어가 사용자 요청에 있으면, 아이폰 감성과 충돌한다고 짧게 알려 주고 빼거나 대체한다.

## 3. 인물은 기본으로 한국인

- 사람이 나오는 장면은 사용자가 따로 말하지 않으면 **항상 한국인**으로 쓴다: `a Korean woman in her mid-20s`, `a Korean man in his 30s`, `Korean friends` 처럼 국적과 나이대를 함께 적는다.
- 자연스러운 한국 일상 느낌을 위해 `natural makeup`, 계절에 맞는 평범한 옷차림을 넣는다. 아이돌 화보 같은 과한 스타일링은 피한다.
- 장소도 특별한 요청이 없으면 한국으로 잡는다: `Seoul neighborhood café (Seongsu-dong style)`, `Korean convenience store`, `Han River park`, `Korean apartment living room`, `Korean menu signs` 등.
- 사용자가 다른 국적이나 장소를 말하면 그것을 따른다.

## 4. 프롬프트 작성 순서

1. **장면**: 누가/무엇이, 어디서, 무엇을 하는 순간인지 한 문장으로
2. **카메라**: `shot on iPhone 16 Pro` + 화각(1x / 0.5x / 전면 / 인물 모드)
3. **빛**: 자연광 종류(창가 오후 햇살, 흐린 날, 형광등, 노을, 플래시, 야간 모드)
4. **아이폰 화질 특징** 2~3개
5. **구도·순간** 1~2개
6. **현실감 디테일** 1~2개
7. **비율**

프롬프트는 기본적으로 **영어**로 쓴다(대부분의 모델이 영어를 더 잘 따른다). 사용자가 한국어 프롬프트를 원하면 한국어로 쓴다.

## 5. 모델별 출력 형식

사용자가 모델을 말하지 않으면 **자연어 버전**을 기본으로 주고, Midjourney 버전을 함께 준다.

**자연어형 (GPT 이미지, Gemini/Nano Banana, Flux)** — 완성된 문장으로:
```
A candid photo shot on iPhone 16 Pro, 1x main camera. [장면]. [빛]. Smart HDR look with slightly lifted shadows, natural slightly warm colors, everything in focus. Casual, slightly off-center framing. Natural skin texture, no retouching. Vertical 3:4.
```

**Midjourney** — 쉼표로 나열 + 파라미터:
```
candid iPhone photo, shot on iPhone 16 Pro, [장면], [빛], smart HDR, natural colors, deep depth of field, casual framing, natural skin texture --ar 3:4 --style raw
```
`--style raw`는 꼭 붙인다(과한 보정 방지).

**Stable Diffusion / 네거티브 프롬프트를 쓰는 모델** — 네거티브도 함께:
```
Negative: professional photography, studio lighting, bokeh, cinematic, 8k, masterpiece, airbrushed skin, perfect skin, illustration, 3d render, oversaturated
```

## 6. 상황별 프리셋

사용자가 상황만 말하면 아래에서 골라 장면에 맞게 채운다.

| 상황 | 핵심 키워드 |
|---|---|
| 카페 일상 | 1x, window light from the side, latte on wooden table, hand reaching for cup, 3:4 |
| 음식 | overhead from standing height, 1x, indoor restaurant lighting, slightly warm, napkin and phone at edge of frame |
| 여행 풍경 | 0.5x ultra-wide, bright midday sun, Smart HDR sky, people walking in background, slight tilt |
| 친구 스냅 | 1x, candid laugh mid-moment, golden hour, slight motion blur, friend partially cut off at edge |
| 셀카 | front camera selfie at arm's length, soft window light, slight wide-angle face distortion, 3:4 |
| 거울 셀카 | mirror selfie, phone covering part of face, bedroom or elevator, mixed indoor lighting |
| 밤·파티 | direct flash, harsh shadow behind, slightly overexposed, dark background, grainy |
| 야경 | Night mode, city lights, slight noise, smeared detail in shadows, handheld |
| 인물 강조 | Portrait mode, soft digital background blur, slightly imperfect edge around hair |
| 반려동물 | 1x, low angle at floor level, pet looking at camera, slight motion blur on tail |

## 7. 답변 형식

1. 완성된 프롬프트를 코드 블록으로 준다(바로 복사할 수 있게).
2. 그 아래에 어떤 아이폰 요소를 넣었는지 한두 줄로 설명한다.
3. 필요하면 변형 1~2개(예: 플래시 버전, 0.5x 버전)를 짧게 제안한다.

실존 인물(연예인, 특정 개인)을 사실적으로 그리는 프롬프트는 만들지 않는다. 대신 가상의 인물로 바꿔 제안한다.
