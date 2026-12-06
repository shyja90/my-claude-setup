---
name: iphone-photo-prompt
description: 이미지 생성 프롬프트를 "아이폰으로 찍은 진짜 사진"처럼 AI 티 없이 자연스럽게 작성한다. 사용자가 이미지 생성 프롬프트, 사진 프롬프트, AI 이미지, AI 인플루언서, 아이폰 감성, 폰카 느낌, 일상 스냅, 인스타 감성, 리얼한 사진, 필름 감성, shot on iPhone, candid photo 등을 요청하거나, 사실적인 인물·일상 사진을 만들 프롬프트가 필요할 때 사용한다. Gemini(Nano Banana), GPT 이미지, Midjourney, Flux, Stable Diffusion 등 모델에 맞춰 출력한다.
---

# 아이폰 감성 리얼 사진 프롬프트

목표: 결과물이 "AI가 만든 화보"가 아니라 **누군가 아이폰으로 무심하게 찍은 진짜 사진**처럼 보이게 하는 것.
AI 티는 대부분 **너무 완벽해서** 생긴다. 이 스킬의 모든 규칙은 "적당한 불완전함"을 프롬프트에 심는 방법이다.

---

## 1. AI 티를 만드는 10가지 실수 (먼저 피할 것)

프롬프트를 쓰기 전과 쓴 후에 이 목록으로 점검한다.

| # | 실수 | 막는 방법 |
|---|---|---|
| 1 | 피부가 너무 매끈함 (플라스틱 피부) | 모공·잡티·미세한 결점을 명시 (2-③) |
| 2 | 얼굴이 완벽한 좌우대칭 | `subtle asymmetry`, `avoid perfect symmetry` |
| 3 | 조명이 너무 완벽함 (스튜디오 같음) | 실제 시간대 + 방향 + 반사광 지정 (2-①) |
| 4 | 배경·간판 글자가 깨짐 | 읽을 수 있는 글자를 아예 없앰 (2-⑤) |
| 5 | 머리카락이 한 덩어리 | `a few flyaways`, `individual hair strands`, 바람 |
| 6 | 눈동자가 비현실적 (반짝이·링라이트 반사) | `natural catchlight from the window`, 링라이트·과한 반짝임 금지 |
| 7 | 색감이 HDR처럼 과함 | `no HDR look, no oversaturation` |
| 8 | 디테일이 지나치게 선명함 | `no over-sharpening, no hyper-clarity` |
| 9 | 포즈가 과도함 (화보·모델 포즈) | `mid-action`, `unposed`, 일상 동작 하나 |
| 10 | 배경이 비현실적 (너무 깨끗하고 완벽한 공간) | 생활 소품, 약간의 어수선함 |

---

## 2. 자연스러움의 5원칙

### ① 빛이 사진을 결정한다 (가장 중요)
빛을 "좋은 조명"이 아니라 **실제로 그 장소·시간에 있는 빛**으로 쓴다.

- **시간을 고정**: `around 5pm`, `late afternoon`, `golden hour`, `blue hour`, `overcast noon`, `10am morning light`
- **방향을 지정**: `side light from the window`, `backlight`, `light from camera left`
- **반사광(바운스)을 꼭 넣는다** — 그림자를 부드럽게 채우는 현실의 빛:
  `bounce light from pale walls`, `tabletop bounce`, `white bedsheets fill the shadows`, `sidewalk bounce`
- **하이라이트가 자연스럽게**: `smooth highlight roll-off, no clipped highlights`
- **혼합광은 현실감을 올린다**: `window daylight mixed with a warm tungsten lamp`, `cool fluorescent with warm spill from nearby fixtures`
- 그림자는 자연스러운 것만: `natural shadows only, soft shadow gradients`

### ② 카메라는 "아이폰"으로 지정한다
아이폰 사진만의 특징을 정확히 쓴다. DSLR·필름 렌즈 값(50mm, f/1.8 등)을 섞지 않는다.

- 기본: `shot on iPhone 16 Pro, 1x main camera` — 일상, 음식, 인물
- 넓게: `0.5x ultra-wide` — 여행, 실내 전경, 단체 (가장자리 살짝 왜곡)
- 셀카: `front camera selfie at arm's length` — 얼굴이 살짝 넓게 왜곡
- 거울 셀카: `mirror selfie, phone visible in hand`
- 인물 강조: `iPhone Portrait mode, soft digital background blur, slightly imperfect edges around hair`
- **배경 흐림**: 인물 모드가 아니면 `deep depth of field, background mostly in focus` (작은 센서라 배경이 잘 안 흐려지는 것이 아이폰다움의 핵심)
- **처리 느낌**: `natural iPhone processing, balanced exposure, slightly lifted shadows, true-to-life colors`
- **스냅 톤**: `handheld`, `candid`, `quick snapshot`, `documentary feel`
- **과한 보정 금지**: `no over-sharpening, no HDR look, no hyper-clarity, no beauty filter`
- 어두운 곳: `iPhone Night mode, slight noise, smeared fine detail in shadows`
- 플래시: `direct iPhone flash, harsh shadow behind the subject, slightly blown-out skin`

### ③ 피부는 "완벽함"이 아니라 "질감"이다
AI 티의 1번 원인은 플라스틱 피부. 사람이 나오면 **반드시** 넣는다.

- `realistic skin texture, visible pores, subtle imperfections`
- `subtle asymmetry, avoid perfect symmetry`
- 필요할 때: `slight skin blemishes`, `subtle freckles`, `faint under-eye shadows`
- 메이크업도 자연스러운 단계로: `natural makeup, thin base, muted lip`
- 얼굴이 획일적이지 않게: `monolid eyes` 또는 `subtle double eyelids` 등 인물마다 다르게

### ④ 생활감은 "작은 흔들림"에서 나온다
- 바람·머리카락·옷자락: `natural breeze, a few flyaways, subtle fabric motion`
- 포즈 대신 순간 포착: `mid-action`, `unposed`, `candid moment`, `caught mid-laugh`
- 구체적인 **작은 행동 하나**를 꼭 넣는다:
  `taking a sip`, `reaching for a cup`, `tucking hair behind her ear`, `looking over her shoulder`, `folding laundry`, `dozing off and catching herself`
- 손·몸 일부에 `slight motion blur`
- 구도도 완벽하지 않게: `slightly off-center`, `slightly tilted horizon`, `edge of a friend's hand in frame`

### ⑤ 읽을 수 있는 글자는 없앤다
AI는 한글 간판·메뉴판·라벨 글자를 깨뜨린다. 배경에 글자가 생길 만한 곳은 미리 막는다.
- `no readable text, no signage, no logos, no posters, no labels, no watermark`
- 물건은 브랜드 없이: `unbranded beer glass`, `plain paper cup`, `plain paper bag`
- 거리·편의점처럼 글자가 많은 장소는 `background softly out of focus, signage unreadable`

---

## 3. 인물·장소는 기본으로 한국

- 사람이 나오면 사용자가 따로 말하지 않는 한 **한국인**으로 쓴다: `a Korean woman in her mid-20s`, `a Korean man in his 30s`, `Korean friends` — 국적과 나이대를 함께.
- 옷은 계절에 맞는 평범한 일상복, 소재까지: `soft knit`, `cotton t-shirt`, `linen shirt`, `oversized hoodie`. 아이돌 화보 같은 과한 스타일링은 피한다.
- 장소도 특별한 요청이 없으면 한국: `Seoul neighborhood café (Seongsu-dong style)`, `Korean convenience store aisle`, `Han River bike path`, `Seoul subway car`, `Korean hof-style pub`, `Seoul studio apartment`, `rooftop in Seoul`
- 현실적인 소품: `rumpled bedding, curtains, pale walls, neutral furniture`, `napkin and phone on the table`, `condensation on the glass`, `crumbs on the plate`
- 사용자가 다른 국적·장소를 말하면 그것을 따른다.

---

## 4. 프롬프트 구조 (7블록)

순서대로 채운다. 각 블록은 짧게.

1. **Subject (인물)** — 국적·나이대 + 분위기 + 피부 질감
2. **Wardrobe (의상)** — 평범한 일상복 + 소재
3. **Location (장소 + 소품)** — 한국의 구체적 장소 + 생활 소품
4. **Time & Light (시간·빛)** — 시간대 + 방향 + 반사광 + 하이라이트 롤오프
5. **Micro-action (작은 행동)** — 순간 포착 동작 하나 + 바람/흔들림
6. **Camera (아이폰 설정)** — 기종·렌즈 + 피사계 심도 + 처리 느낌 + 비율
7. **Exclusions (금지 규칙)** — 아래 마스터 규칙 문장

## 5. 마스터 규칙 문장 (항상 끝에 붙인다)

```
No readable text, signage, logos, posters, labels or watermarks; keep realistic pores and subtle skin imperfections; avoid perfect symmetry; natural shadows only; smooth highlight roll-off; natural iPhone processing with no HDR look, no over-sharpening, no beauty filter, no CGI look.
```

---

## 6. 모델별 출력 형식

사용자가 모델을 말하지 않으면 **자연어 버전**을 기본으로 주고, Midjourney 버전을 함께 준다.
프롬프트는 기본 **영어**로 쓰고, 아래에 한국어 번역을 짧게 붙인다.

**자연어형 (Gemini/Nano Banana, GPT 이미지, Flux)** — 7블록을 완성된 문장으로 이어 쓴다:
```
A candid photo shot on iPhone 16 Pro, 1x main camera. [Subject + skin]. [Wardrobe]. [Location + props]. [Time & light + bounce + roll-off]. [Micro-action + motion]. Handheld snapshot, slightly off-center framing, background mostly in focus, natural iPhone processing. Vertical 3:4. [마스터 규칙 문장]
```
Gemini에서 새 이미지를 원하면 앞에 `Create an image:`를 붙인다.

**Midjourney** — 쉼표 나열 + 파라미터. 금지 규칙은 `--no`로:
```
candid iPhone photo, shot on iPhone 16 Pro, [인물], [의상], [장소], [빛], [행동], realistic skin texture, visible pores, deep depth of field, natural colors --ar 3:4 --style raw --no text, logo, signage, watermark, HDR, plastic skin
```

**Stable Diffusion 등 네거티브를 쓰는 모델** — 네거티브를 따로:
```
Negative: readable text, signage, logo, watermark, plastic skin, airbrushed, perfect symmetry, HDR, oversaturated, over-sharpened, studio lighting, ring light catchlight, CGI, 3d render, illustration, posed fashion shoot
```

---

## 7. 상황별 프리셋 (빛·행동 포함)

| 상황 | 아이폰 | 빛 | 작은 행동 |
|---|---|---|---|
| 카페 | 1x | 5pm side window light, tabletop bounce | 케이크 한 입, 컵에 손 뻗기 |
| 음식 | 1x, 서서 내려 찍기 | 실내 따뜻한 조명 + 창가 빛 혼합 | 젓가락 든 손이 화면 가장자리에 |
| 호프집 | 1x | warm ceiling lights, reflections on glassware | 맥주잔 한 모금, 눈으로 웃기 |
| 편의점 | 1x, 선반 높이의 낮은 앵글 | cool fluorescent + warm spill | 아이스크림 고르기, 쪼그려 앉기 |
| 지하철 | 1x, 옆자리에서 | fluorescent, reflections on metal poles | 졸다가 깨며 머리 정리 |
| 한강·옥상 | 1x 또는 0.5x | golden hour backlight, rim light on flyaways | 바람에 머리 날림, 크게 웃기 |
| 집·침실 | 1x | soft morning window light, white bedding bounce | 빨래 개기, 수건 두른 머리 정리 |
| 셀카 | front camera | soft window light | 한쪽 눈 윙크, 살짝 기울인 얼굴 |
| 거울 셀카 | 1x, 거울 | 엘리베이터·방의 혼합 조명 | 폰으로 얼굴 일부 가림 |
| 밤·파티 | direct flash | 플래시 + 어두운 배경 | 친구와 어깨동무, 눈 반쯤 감김 |
| 야경 | Night mode | 도시 불빛, blue hour | 걸어가다 돌아봄 |

---

## 8. 필름 감성 모드 (선택)

사용자가 "필름 감성", "필름 카메라", "레트로 스냅"을 원할 때만 아이폰 대신 쓴다.
필름 이름과 **특징을 함께** 적어야 진짜처럼 보인다.

- 카메라: `35mm film photo, 50mm lens, f/1.8, handheld candid` (이 모드에서는 배경 흐림 허용)
- 필름 특징: `subtle natural grain`, `mild halation around highlights`, `gentle vignette`, `smooth tonal transitions`, `no digital sharpening halos`
- 필름 고르기:
  - 낮·인물 피부: `Kodak Portra 160 / 400`
  - 따뜻한 감성 스냅: `Kodak Gold 200`
  - 시원하고 깨끗한 일상: `Fujifilm Superia 400`, `Fujifilm Pro 400H`
  - 밤·따뜻한 조명: `Kodak Vision3 500T`, `CineStill 800T`

아이폰 모드와 필름 모드의 표현(아이폰 기종, 렌즈 값)을 한 프롬프트에 섞지 않는다.

---

## 9. 답변 형식

1. 완성된 프롬프트를 코드 블록으로 준다(바로 복사).
2. 그 아래 한국어 번역을 2~3줄로.
3. 어떤 원칙(빛·카메라·피부·흔들림·텍스트)을 어떻게 넣었는지 한두 줄.
4. 변형 1~2개를 짧게 제안 (예: 플래시 버전, 0.5x 버전, 필름 감성 버전).

## 10. 지키는 선

- 실존 인물(연예인·특정 개인)을 사실적으로 그리는 프롬프트는 만들지 않는다. 가상의 인물로 바꿔 제안한다.
- 노출이나 성적인 연출은 하지 않는다. 분위기는 빛·소재·표정으로 표현하고, 인물이 나오는 프롬프트에는 `tasteful, non-explicit`을 붙인다.
