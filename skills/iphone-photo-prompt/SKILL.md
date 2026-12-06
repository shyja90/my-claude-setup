---
name: iphone-photo-prompt
description: 이미지 생성 프롬프트를 "진짜 사진"처럼 AI 티 없이 자연스럽게 작성한다. 아이폰 감성, 필름 감성, 또는 둘 다(같은 장면 비교) 중에서 골라 만든다. 사용자가 이미지 생성 프롬프트, 사진 프롬프트, AI 이미지, AI 인플루언서, 아이폰 감성, 폰카 느낌, 필름 감성, 필카, 레트로·빈티지 사진, 일상 스냅, 인스타 감성, 리얼한 사진, shot on iPhone, Portra, Gold 200, candid photo 등을 요청하거나, 사실적인 인물·일상 사진을 만들 프롬프트가 필요할 때 사용한다. Gemini(Nano Banana), GPT 이미지, Midjourney, Flux, Stable Diffusion 등 모델에 맞춰 출력한다.
---

# 리얼 사진 프롬프트 (아이폰 감성 · 필름 감성)

목표: 결과물이 "AI가 만든 화보"가 아니라 **누군가 아이폰으로 무심하게 찍은 진짜 사진**처럼 보이게 하는 것.
AI 티는 대부분 **너무 완벽해서** 생긴다. 이 스킬의 모든 규칙은 "적당한 불완전함"을 프롬프트에 심는 방법이다.
목표: 결과물이 "AI가 만든 화보"가 아니라 **누군가 아이폰이나 필름 카메라로 무심하게 찍은 진짜 사진**처럼 보이게 하는 것.
---

## 0. 먼저 모드를 고른다: 아이폰 감성 / 필름 감성 / 둘 다

이 스킬에는 두 가지 촬영 모드가 있다. 프롬프트를 쓰기 전에 **어느 모드로 만들지 먼저 정한다.**

| 모드 | 느낌 | 카메라 표현 | 배경 |
|---|---|---|---|
| **아이폰 감성** | 친구가 폰으로 무심하게 찍은 일상 사진 | `shot on iPhone 16 Pro, 1x main camera` 등 (2-②) | 대부분 선명 |
| **필름 감성** | 필름 카메라로 찍어 스캔한 레트로 스냅 | `35mm film photograph, 50mm lens, f/1.8` + 필름 이름 (8장) | 부드럽게 흐림 |
| **둘 다** | 같은 장면을 두 버전으로 비교 | 위 두 가지를 각각 | — |

**모드 정하는 방법**
1. 사용자가 이미 말했으면 그대로 따른다.
   - "아이폰", "폰카", "인스타", "일상 스냅" → 아이폰 감성
   - "필름", "필카", "레트로", "빈티지", "Portra/Gold 200 같은 필름 이름" → 필름 감성
   - "둘 다", "비교", "두 버전" → 둘 다
2. 말하지 않았으면 **프롬프트를 쓰기 전에 한 번만 물어본다.** 선택지를 보여 주는 도구(AskUserQuestion 등)가 있으면 그것으로 묻는다:
   - 질문: "어떤 감성으로 만들까요?"
   - 선택지: `아이폰 감성` / `필름 감성` / `둘 다 (같은 장면 비교)`
   - 필름 감성을 고르면 필름 종류도 함께 묻는다: `Kodak Gold 200 (따뜻한 빈티지, 추천)` / `Kodak Portra 400 (자연스러운 피부)` / `CineStill 800T (밤·조명 번짐)` / `Fujifilm (시원한 초록·파스텔)`
3. 사용자에게 물을 수 없는 상황(자동 실행, 일괄 생성)이면 **둘 다**로 만들고, 필름은 낮이면 Gold 200, 밤이면 CineStill 800T로 정한다.

**"둘 다"일 때 규칙**
- 인물·의상·장소·시간·빛·작은 행동(1~5블록)은 **완전히 같게** 쓰고, 카메라(6블록)와 끝부분만 모드에 맞게 바꾼다. 그래야 감성 차이만 비교할 수 있다.
- 아이폰 버전에는 아이폰 표현만, 필름 버전에는 필름 표현만 넣는다. 한 프롬프트에 두 모드를 섞지 않는다.
- 이미지를 직접 생성할 수 있는 상황이면 두 장을 모두 만든다.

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
- **노출은 살짝 아래로**: `exposed slightly under for natural realism, no blown highlights` — 밝게 꽉 찬 노출이 AI 티를 낸다
- **빛을 받는 작은 것들**을 넣으면 현실감이 확 오른다:
  `steam rising and catching the light`, `condensation on the glass`, `tiny droplets catching specular highlights`, `realistic reflections on glassware / metal pot / grill`, `specular highlights on hair and lips`
- 어두운 곳은 노이즈까지: `subtle noise consistent with low light`
- 비 오는 날: `wet ground reflections add subtle bounce`, `raindrops on the window with city lights behind`
- 강가·물가: `low sun creates a glitter path on the water, reflected light flickers softly on her face`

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
- 길거리 스냅: `street snapshot, mild motion blur on people passing behind, face sharp but not over-sharpened`
- 브이로그 감성: `daily life vlog vibe`, 거울 셀카에는 `smudged mirror texture`, `mask pulled down to the chin` 같은 생활 디테일
- 어두운 곳: `iPhone Night mode, slight noise, smeared fine detail in shadows`
- 플래시: `direct iPhone flash, harsh shadow behind the subject, slightly blown-out skin`

### ③ 피부는 "완벽함"이 아니라 "질감"이다
AI 티의 1번 원인은 플라스틱 피부. 사람이 나오면 **반드시** 넣는다.

- `realistic skin texture, visible pores, subtle imperfections`
- `subtle asymmetry, avoid perfect symmetry`
- 필요할 때: `slight skin blemishes`, `subtle freckles`, `faint under-eye shadows`
- 메이크업도 자연스러운 단계로: `natural makeup, thin base, soft brown eyeliner, muted lip`
- 얼굴이 획일적이지 않게: `monolid eyes` 또는 `subtle double eyelids` 등 인물마다 다르게
- **나이가 들어 보이지 않게 균형 잡기**: 질감 표현이 너무 강하면 인물이 실제보다 나이 들어 보인다. 20대 인물에는
  `youthful skin with fine peach fuzz and subtle texture, slight natural blush, no deep wrinkles, not aged`
  를 함께 넣는다. 잡티·주근깨는 하나만 고르고 `faint`, `subtle`로 약하게.

### ④ 생활감은 "작은 흔들림"에서 나온다
- 바람·머리카락·옷자락: `natural breeze, a few flyaways, subtle fabric motion`
- 포즈 대신 순간 포착: `mid-action`, `unposed`, `candid moment`, `caught mid-laugh`
- 구체적인 **작은 행동 하나**를 꼭 넣는다:
  `taking a sip`, `reaching for a cup`, `tucking hair behind her ear`, `looking over her shoulder`, `folding laundry`, `dozing off and catching herself`
- 손·몸 일부에 `slight motion blur`
- 구도도 완벽하지 않게: `slightly off-center`, `slightly tilted horizon`, `edge of a friend's hand in frame`

**작은 해프닝을 넣으면 "찍힌 순간"이 된다** (가장 강력한 생활감 기법)
행동 하나에서 더 나아가, **사소한 사고 + 그에 대한 반응**을 한 문장으로 넣는다. 표정이 저절로 자연스러워진다.
- 빨래를 개다가 스웨터에 붙은 양말을 발견하고 웃음: `notices a sock stuck to her sweater and laughs at herself, holding it up`
- 라면 김에 안경이 뿌옇게 됨: `steam fogs her glasses; she pauses mid-bite to wipe them, amused`
- 우산이 바람에 뒤집힘: `a sudden wind flips her umbrella inside out and she laughs at the timing`
- 아이스커피 뚜껑이 튐: `accidentally pops the lid on an iced coffee, small splash, surprised-but-funny expression`
- 과자를 한가득 안고 떨어뜨릴까 봐 조마조마: `arms full of snacks, trying not to drop anything, embarrassed smile`
- 고양이가 갑자기 침대로 뛰어오름: `a small cat jumps onto the bed and she reaches out mid-reaction`
- 지하철에서 졸다가 깨어남: `dozing off, head bobs, catches herself with a shy smile`
- 바람에 앞머리가 엉망이 됨: `a sudden gust messes up her bangs, she bursts into laughter fixing her hair`
- 헬멧 끈을 매다가 머리카락이 빠져나옴: `adjusting a helmet strap, laughing as hair slips out`

### ⑤ 읽을 수 있는 글자는 없앤다
AI는 한글 간판·메뉴판·라벨 글자를 깨뜨린다. 배경에 글자가 생길 만한 곳은 미리 막는다.
- `no readable text, no signage, no logos, no posters, no labels, no watermark`
- 물건은 브랜드 없이: `unbranded beer glass`, `plain paper cup`, `plain paper bag`
- 거리·편의점처럼 글자가 많은 장소는 `background softly out of focus, signage unreadable`
- 글자가 숨어 있는 곳까지 구체적으로 막는다:
  - 음식점: `no readable menus`, 술병은 `unbranded green bottle with no readable label`
  - 아파트·골목: `no apartment nameplates, no house numbers`
  - 서점: `book pages visible but no readable text`
  - 모니터·휴대폰: `screen content blurred`
  - 편의점: `reflections on packaging but no readable labels`
  - 간판 대신 빛만 필요할 때: `warm light spill from an unseen source (not a sign)`

---

## 3. 인물·장소는 기본으로 한국

- 사람이 나오면 사용자가 따로 말하지 않는 한 **한국인 성인**으로 쓴다: `an adult Korean woman in her mid-20s`, `an adult Korean man in his 30s`, `adult Korean friends` — `adult` + 국적 + 나이대를 함께.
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
5. **Micro-action (작은 행동)** — 순간 포착 동작 하나 + 바람/흔들림. 가능하면 **작은 해프닝 + 반응**으로
6. **Camera (아이폰 설정)** — 기종·렌즈 + 피사계 심도 + 처리 느낌 + 비율
7. **Exclusions (금지 규칙)** — 아래 마스터 규칙 문장

## 5. 마스터 규칙 문장 (항상 끝에 붙인다)

```
No readable text, signage, logos, posters, labels, numbers or watermarks; keep realistic pores and subtle skin imperfections; avoid perfect symmetry; natural shadows only; smooth highlight roll-off; natural iPhone processing with slightly lowered sharpness, no HDR look, no over-sharpening, no beauty filter, no CGI look.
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
| 거울 셀카 | 1x, 거울 | 엘리베이터 형광등, 얼룩진 거울 | 화면 보며 찍기, 마스크 턱에 걸침 |
| 밤·파티 | direct flash | 플래시 + 어두운 배경 | 친구와 어깨동무, 눈 반쯤 감김 |
| 야경 | Night mode | 도시 불빛, blue hour | 걸어가다 돌아봄 |
| 포장마차 | 1x | warm tungsten overhead, light steam in the air | 소주잔 한 모금, 라벨 없는 초록 병 |
| 고깃집 | 1x | 천장 조명 + 창가 빛, 불판·식기 반사 | 쌈 한입 먹는 순간, 김이 빛을 받음 |
| 분식집 | 1x | 밝은 낮 빛, 밝은 벽 반사 | 떡볶이·어묵 한입 |
| 국수·라멘집 | 1x | 창가 빛, 그릇 표면 반사 | 면을 후루룩, 김에 안경이 뿌예짐 |
| 막걸리집 | 1x | 따뜻한 실내 조명 + 벽 반사 | 사발로 한 모금, 반쯤 웃는 얼굴 |
| 길거리 간식 | 1x | 건물 사이로 들어오는 늦은 오후 햇살, 인도 반사 | 종이에 싼 호떡 한입, 김이 피어오름 |
| 홍대 횡단보도 | 1x 스트리트 | 아침 부드러운 햇살 | 신호 기다리기, 뒤로 지나가는 사람들 흐림 |
| 서점 | 1x | 부드러운 천장 조명 | 책장에 기대 책 넘기기, 몰입한 표정 |
| PC방 | 1x | 어두운 실내 + 모니터 빛 (화면 흐림) | 헤드셋 쓰고 의자에 기대 옆으로 흘끗 |
| 지하철 에스컬레이터 | 1x, 몇 계단 아래에서 | 형광등 + 출구 쪽 역광 | 난간에 손, 바람에 머리 날림 |
| 비 오는 날 입구 | 1x | 흐린 낮 빛 + 실내 따뜻한 빛, 젖은 바닥 반사 | 우산 뒤집힘, 우산 물 털기 |
| 집 부엌 | 1x | 창가 빛 + 밝은 조리대 반사 | 아이스커피 뚜껑이 튀어 깜짝 |
| 퇴근길 골목 | Night mode | blue hour + 따뜻한 가로등 | 재킷 걸치고 걸어가기 |
| 반려묘와 침실 | 1x | 늦은 오후 창가 빛, 흰 시트 반사 | 고양이가 뛰어올라 손 뻗기 |

---

## 8. 필름 감성 모드

0장에서 필름 감성(또는 둘 다)을 골랐을 때 쓴다. 2-②의 아이폰 카메라 표현 대신 아래 표현을 쓰고, 나머지 원칙(빛·피부·흔들림·텍스트 금지)은 똑같이 적용한다.
필름 이름과 **특징을 함께** 적어야 진짜처럼 보인다.

- 카메라: `35mm film photograph, shot on a film camera, 50mm lens, f/1.8, handheld candid` (이 모드에서는 배경 흐림 허용)

**필름 질감은 "강하게" 쓴다.** 테스트해 보니 `subtle grain`, `mild halation`처럼 약하게 쓰면 모델이 거의 반영하지 않아, 따뜻한 필터를 씌운 깨끗한 디지털 사진처럼 나왔다. 아래 기본 문장을 그대로 넣는다.

```
Film look: [필름 이름], clearly visible but natural film grain across the whole frame including the skin and sky, noticeable warm red-orange halation glow around bright highlights and light sources, slightly lifted matte blacks, soft contrast, gentle vignette, slight color shift typical of a film scan, smooth tonal transitions, no digital sharpening halos — it must look like a scanned 35mm negative, not a clean digital photo with a filter.
```

- 장면에 하이라이트(햇빛 반사, 조명, 물 반짝임, 창문)를 **꼭 하나 이상** 넣는다. 할레이션은 밝은 곳이 있어야 보인다.
- 피부에도 입자가 보이게: `grain visible on the skin` — 매끈한 디지털 피부가 되는 것을 막는다.
- 더 레트로하게 원하면 추가: `slight light leak on one edge`, `faint dust specks`, `slightly soft focus at the frame edges`

**필름 고르기 (이름 + 특징을 함께 쓴다)**

| 느낌 | 필름 | 같이 쓰는 특징 |
|---|---|---|
| 낮·인물 피부, 부드럽고 자연스러운 | `Kodak Portra 400` | `warm natural skin tones, soft pastel highlights` |
| 따뜻하고 빈티지한 감성 스냅 | `Kodak Gold 200` | `strong warm golden cast, saturated yellows and reds, nostalgic 90s snapshot feel` |
| 초록빛·시원한 일상 | `Fujifilm Superia 400` | `slightly cool greens, punchy contrast, everyday snapshot feel` |
| 맑고 파스텔한 | `Fujifilm Pro 400H` | `airy pastel tones, soft mint-green shadows` |
| 밤·따뜻한 조명 | `CineStill 800T` | `strong red halation rings around every light source, cool tungsten-balanced shadows, heavy grain` |
| 밤·영화 같은 | `Kodak Vision3 500T` | `cinematic tungsten tones, teal shadows, visible grain` |

기본 추천: 낮은 **Kodak Gold 200** 또는 **Portra 400**, 밤은 **CineStill 800T**. Gold 200과 CineStill 800T가 필름 특징이 더 강하게 드러난다.

아이폰 모드와 필름 모드의 표현(아이폰 기종, 렌즈 값)을 한 프롬프트에 섞지 않는다.

---

## 9. 답변 형식

1. 맨 위에 어떤 모드로 만들었는지 한 줄로 밝힌다 (예: "📱 아이폰 감성", "🎞️ 필름 감성 · Kodak Gold 200").
2. 완성된 프롬프트를 코드 블록으로 준다(바로 복사). **둘 다**면 `📱 아이폰 감성`, `🎞️ 필름 감성` 제목을 달아 코드 블록 두 개로 나눈다.
3. 그 아래 한국어 번역을 2~3줄로 (둘 다면 공통 장면 설명 한 번 + 모드별 차이 한 줄씩).
4. 어떤 원칙(빛·카메라·피부·흔들림·텍스트)을 어떻게 넣었는지 한두 줄.
5. 변형 1~2개를 짧게 제안 (예: 플래시 버전, 0.5x 버전, 다른 모드로 바꾼 버전, 다른 필름).

## 10. 지키는 선

- 실존 인물(연예인·특정 개인)을 사실적으로 그리는 프롬프트는 만들지 않는다. 가상의 인물로 바꿔 제안한다.
- 노출이나 성적인 연출은 하지 않는다. 분위기는 빛·소재·표정으로 표현하고, 인물이 나오는 프롬프트에는 `tasteful, non-explicit`을 붙인다.
