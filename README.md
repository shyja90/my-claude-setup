# my-claude-setup

Claude Code 공통 스킬·도구 설치 스크립트입니다. 어느 컴퓨터에서든 같은 환경을 만들어 줍니다.
**컴퓨터마다 처음 한 번만** 설치하면, 이후 어느 폴더에서 Claude Code를 열어도 스킬을 바로 쓸 수 있습니다.

## 처음 설치

**Mac** (터미널)
```bash
git clone https://github.com/shyja90/my-claude-setup ~/my-claude-setup
bash ~/my-claude-setup/setup.sh
```

**Windows** (PowerShell, Git 필요: `winget install Git.Git`)
```powershell
git clone https://github.com/shyja90/my-claude-setup $HOME\my-claude-setup
powershell -ExecutionPolicy Bypass -File $HOME\my-claude-setup\setup.ps1
```

설치 후 Claude Code를 다시 시작하고 `/skills`로 확인하세요.

## 업데이트

목록에 새 스킬이 추가됐거나, 설치된 스킬을 최신 버전으로 받고 싶을 때 실행합니다.

**Mac**
```bash
cd ~/my-claude-setup && git pull && bash setup.sh --update
```

**Windows**
```powershell
cd $HOME\my-claude-setup; git pull; powershell -ExecutionPolicy Bypass -File .\setup.ps1 -Update
```

| 실행 방법 | 동작 |
|---|---|
| `setup.sh` / `setup.ps1` | 없는 것만 설치하고, 이미 설치된 건 건너뜀 |
| `setup.sh --update` / `setup.ps1 -Update` | 설치된 것까지 모두 최신 버전으로 다시 받음 |

업데이트 중 스킬을 다시 받지 못하면, 백업해 둔 이전 버전으로 자동으로 되돌립니다.

## 들어 있는 것

| 분야 | 항목 |
|---|---|
| 영상편집 | ffmpeg, tesseract(+한국어), Whisper, HyperFrames 플러그인 |
| 스킬 찾기 | find-skills |
| 효과음 | openverse-sfx, earshot(MCP + 스킬) |
| 디자인 | design-taste-frontend, image-to-code, web-design-guidelines, agent-browser |
| 목소리 | VoiceStudio 앱 + 스킬 (Mac은 Apple Silicon 전용) |
| 인스타그램 | instagram-agent-skill: `ig-reel`, `ig-caption`, `ig-carousel`, `ig-story`, `ig-viral` 등 13개 (문구 작성만, 자동 게시 없음) |
| 숏폼 영상 (내 스킬) | `shorts-visual-identity` — 클립 분석·리서치로 시리즈 공통 비주얼 아이덴티티(VI.md)와 스타일 프레임 만들기 (고르는 곳에서만 멈춤) / `shorts-from-long` — 긴 영상 하나에서 쇼츠 여러 편 (구간 찾기·점수·한 번에 승인 후 렌더) / `shorts-quick-edit` — 원본 하나로 한국어 자막 세로 쇼츠 (훅·컷·얼굴 크롭·자막·배경음악, 승인 후 렌더) / `shorts-style-library` — 레퍼런스 쇼츠를 프레임 단위로 분석해 부품 유형 카드·구현 레시피(가이드 폴더) 만들기 / `shorts-edit` — 스타일 가이드(레퍼런스 분석 결과)대로 처음부터 편집, 미리보기 승인 1번 / `shorts-rules` — 모든 숏폼 스킬의 공통 규칙 (자막 가독성·대비·소리·검수) |
| 영상 분석 도구 | yt-dlp, WhisperX, demucs (전용 가상환경 `~/tools/video-analysis`, Windows는 `C:\tools\video-analysis`. 수 GB) |
| 받아쓰기 | `cohere-transcribe` — Cohere Transcribe 2로 영상·음성을 내 컴퓨터에서 받아쓰기. 낱말 시각 JSON·SRT·텍스트 출력, 한국어 포함 14개 언어 (전용 가상환경 `~/tools/cohere-transcribe`, Windows는 `C:\tools\cohere-transcribe`. 수 GB) |
| 3D | Blender + `blender-3d` — 스크립트로 3D 장면을 만들어 PNG·MP4·투명 배경 MOV로 렌더. 한글 3D 글자, 쇼츠용 세로 소재 |
| 레퍼런스 찾기·분석 | `youtube-outliers` — 채널 평균보다 크게 터진 영상 찾기 / `yt-reference-search` — 연출 기법별 영상 레퍼런스 찾기(쇼츠는 "세로 영상만"이라고 말하기) / `/watch:watch` — 영상 링크의 화면·자막 분석 / `find-references` — 썸네일·디자인 레퍼런스 모으기 |
| 내가 만든 스킬 | `iphone-photo-prompt` — AI 티 없는 리얼 사진 프롬프트 작성. 아이폰 감성 / 필름 감성 / 둘 다 중 선택 |

## 내가 만든 스킬 추가하기

`skills/<스킬이름>/SKILL.md` 형태로 폴더를 추가하면, 설치 스크립트가 자동으로 `~/.claude/skills/`에 복사합니다.
내용이 바뀐 스킬은 `--update` 없이 실행해도 새 내용으로 덮어씁니다.

- 실패한 항목이 있어도 나머지는 계속 설치하고, 마지막에 결과를 보여 줍니다.
- 스킬은 모두 `~/.claude/skills/`(전역)에 설치되어 모든 프로젝트에서 쓸 수 있습니다.
- earshot은 `~/tools/earshot`에 설치되고, Claude Code에 MCP 서버로 등록됩니다.
- 인스타그램 스킬의 말투 프로필은 `~/.claude/instagram/voice.md`에 생깁니다. 내 계정 말투로 채워 두면 모든 ig 스킬이 따라 씁니다.
- VoiceStudio 기본 모델은 비상업용(CC-BY-NC) 라이선스입니다.
