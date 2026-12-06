# my-claude-setup

Claude Code 공통 스킬·도구 설치 스크립트입니다. 어느 컴퓨터에서든 같은 환경을 만들어 줍니다.

## 설치

```bash
git clone https://github.com/<내아이디>/my-claude-setup
cd my-claude-setup
```

- **Mac**: `bash setup.sh`
- **Windows** (PowerShell): `powershell -ExecutionPolicy Bypass -File .\setup.ps1`

설치 후 Claude Code를 다시 시작하고 `/skills`로 확인하세요.

## 들어 있는 것

| 분야 | 항목 |
|---|---|
| 영상편집 | ffmpeg, tesseract(+한국어), Whisper, HyperFrames 플러그인 |
| 스킬 찾기 | find-skills |
| 효과음 | openverse-sfx, earshot(MCP + 스킬) |
| 디자인 | design-taste-frontend, image-to-code, web-design-guidelines, agent-browser |
| 목소리 | VoiceStudio 앱 + 스킬 (Mac은 Apple Silicon 전용) |

- 이미 설치된 항목은 건너뛰고, 실패한 항목이 있어도 나머지는 계속 설치합니다.
- 스킬은 모두 `~/.claude/skills/`(전역)에 설치되어 모든 프로젝트에서 쓸 수 있습니다.
- VoiceStudio 기본 모델은 비상업용(CC-BY-NC) 라이선스입니다.
