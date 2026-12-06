#!/usr/bin/env bash
# ============================================================
#  Claude Code 공통 스킬 설치 스크립트 (macOS)
#  실행:  bash setup.sh
#  - 이미 설치된 항목은 건너뜁니다.
#  - 중간에 하나가 실패해도 나머지는 계속 설치합니다.
#  - 마지막에 성공/건너뜀/실패 목록을 보여 줍니다.
# ============================================================

TOOLS_DIR="$HOME/tools"
SKILLS_DIR="$HOME/.claude/skills"

OK=(); SKIP=(); FAIL=()

say()  { printf "\n\033[1;34m▶ %s\033[0m\n" "$*"; }
ok()   { OK+=("$1");   printf "\033[32m  ✔ %s\033[0m\n" "$1"; }
skip() { SKIP+=("$1"); printf "\033[33m  ↷ %s (이미 설치됨)\033[0m\n" "$1"; }
fail() { FAIL+=("$1"); printf "\033[31m  ✘ %s\033[0m\n" "$1"; }

# 명령 실행 → 결과 기록
run() {
  local desc="$1"; shift
  say "$desc"
  if "$@"; then ok "$desc"; else fail "$desc"; fi
}

# 스킬 설치 (전역 ~/.claude/skills). $1=확인용 폴더 이름, 나머지=skills add 인자
add_skill() {
  local name="$1"; shift
  if [ -d "$SKILLS_DIR/$name" ]; then skip "스킬: $name"; return; fi
  run "스킬: $name" npx --yes skills@latest add "$@" -g -a claude-code -y
}

has() { command -v "$1" >/dev/null 2>&1; }

# ------------------------------------------------------------
# 0) 사전 준비: Homebrew, Claude Code
# ------------------------------------------------------------
if ! has brew; then
  say "Homebrew 설치"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" \
    && ok "Homebrew" || fail "Homebrew"
  # Apple Silicon / Intel 경로 모두 대응
  [ -x /opt/homebrew/bin/brew ] && eval "$(/opt/homebrew/bin/brew shellenv)"
  [ -x /usr/local/bin/brew ]    && eval "$(/usr/local/bin/brew shellenv)"
else
  skip "Homebrew"
fi

if ! has brew; then
  echo "Homebrew가 없어 계속할 수 없습니다. Homebrew 설치 후 다시 실행해 주세요."
  exit 1
fi

if ! has claude; then
  echo
  echo "⚠ Claude Code(claude 명령)를 찾지 못했습니다."
  echo "  플러그인·MCP 등록 단계는 실패로 표시됩니다. Claude Code 설치 후 다시 실행해 주세요."
fi

# ------------------------------------------------------------
# 1) 기본 도구
# ------------------------------------------------------------
for pkg in ffmpeg tesseract tesseract-lang node git pipx; do
  if brew list --formula "$pkg" >/dev/null 2>&1; then skip "brew: $pkg"
  else run "brew: $pkg" brew install "$pkg"; fi
done
pipx ensurepath >/dev/null 2>&1
export PATH="$HOME/.local/bin:$PATH"

if has whisper; then skip "Whisper"
else run "Whisper (pipx)" pipx install openai-whisper; fi

# ------------------------------------------------------------
# 2) 영상편집: HyperFrames (Claude Code 플러그인)
# ------------------------------------------------------------
if claude plugin list 2>/dev/null | grep -q "hyperframes"; then
  skip "플러그인: HyperFrames"
else
  say "플러그인: HyperFrames"
  claude plugin marketplace add heygen-com/hyperframes 2>/dev/null
  if claude plugin install hyperframes@hyperframes; then ok "플러그인: HyperFrames"
  else fail "플러그인: HyperFrames"; fi
fi

# ------------------------------------------------------------
# 3) 파인드스킬즈
# ------------------------------------------------------------
add_skill find-skills vercel-labs/skills --skill find-skills

# ------------------------------------------------------------
# 4) 효과음: Openverse SFX + earshot
# ------------------------------------------------------------
add_skill openverse-sfx https://github.com/varnan-tech/opendirectory --skill openverse-sfx

install_earshot() {
  mkdir -p "$TOOLS_DIR" || return 1
  if [ -d "$TOOLS_DIR/earshot/.git" ]; then
    git -C "$TOOLS_DIR/earshot" pull --ff-only || true
  else
    git clone https://github.com/Leonxlnx/earshot "$TOOLS_DIR/earshot" || return 1
  fi
  cd "$TOOLS_DIR/earshot" || return 1
  [ -d .venv ] || python3 -m venv .venv || return 1
  .venv/bin/python -m pip install --upgrade pip || return 1
  .venv/bin/python -m pip install torch --index-url https://download.pytorch.org/whl/cpu || return 1
  .venv/bin/python -m pip install -e ".[mcp,llm,dev]" || return 1
  .venv/bin/python -m earshot doctor --load
  local rc=$?
  cd "$HOME"
  return $rc
}
run "earshot 설치 (~/tools/earshot)" install_earshot

if claude mcp get earshot >/dev/null 2>&1; then
  skip "MCP: earshot"
else
  run "MCP: earshot 등록 (user scope)" \
    claude mcp add earshot --scope user -e EARSHOT_THREADS=3 -- \
      "$TOOLS_DIR/earshot/.venv/bin/python" -m earshot mcp
fi

add_skill earshot Leonxlnx/earshot

# ------------------------------------------------------------
# 5) 디자인
# ------------------------------------------------------------
add_skill design-taste-frontend https://github.com/Leonxlnx/taste-skill    --skill design-taste-frontend --copy
add_skill image-to-code         https://github.com/Leonxlnx/imagegen-skills --skill image-to-code --copy
add_skill web-design-guidelines vercel-labs/agent-skills --skill web-design-guidelines --copy

if has agent-browser; then skip "agent-browser CLI"
else run "agent-browser CLI" npm install -g agent-browser; fi
run "agent-browser 브라우저 다운로드" agent-browser install
add_skill agent-browser vercel-labs/agent-browser --copy

# ------------------------------------------------------------
# 6) 목소리: VoiceStudio (Apple Silicon 전용)
# ------------------------------------------------------------
if [ "$(uname -m)" != "arm64" ]; then
  say "VoiceStudio"
  echo "  이 Mac은 Apple Silicon이 아니어서 VoiceStudio 설치를 건너뜁니다."
  SKIP+=("VoiceStudio (Intel Mac 미지원)")
elif brew list --cask voicestudio >/dev/null 2>&1; then
  skip "VoiceStudio 앱"
else
  say "VoiceStudio 앱"
  brew tap debpalash/tap
  brew trust --cask debpalash/tap/voicestudio 2>/dev/null
  if brew install --cask debpalash/tap/voicestudio; then ok "VoiceStudio 앱"
  else fail "VoiceStudio 앱"; fi
fi
add_skill voicestudio debpalash/VoiceStudio

# ------------------------------------------------------------
# 결과 요약
# ------------------------------------------------------------
echo
echo "================ 설치 결과 ================"
printf "\033[32m성공 (%d)\033[0m\n" "${#OK[@]}";   for i in "${OK[@]}";   do echo "  ✔ $i"; done
printf "\033[33m건너뜀 (%d)\033[0m\n" "${#SKIP[@]}"; for i in "${SKIP[@]}"; do echo "  ↷ $i"; done
printf "\033[31m실패 (%d)\033[0m\n" "${#FAIL[@]}"; for i in "${FAIL[@]}"; do echo "  ✘ $i"; done
echo "==========================================="
echo "Claude Code를 다시 시작한 뒤 /skills 로 목록을 확인하세요."
[ ${#FAIL[@]} -eq 0 ] || echo "실패한 항목은 문제를 해결한 뒤 이 스크립트를 다시 실행하면 그 항목만 설치됩니다."
