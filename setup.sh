#!/usr/bin/env bash
# ============================================================
#  Claude Code 공통 스킬 설치 스크립트 (macOS)
#
#  설치:      bash setup.sh
#  업데이트:  bash setup.sh --update
#
#  - 설치 모드: 이미 설치된 항목은 건너뜁니다.
#  - 업데이트 모드: 설치된 항목도 모두 최신 버전으로 다시 받습니다.
#    (스킬은 기존 폴더를 백업해 두고, 다시 받기에 실패하면 되돌립니다.)
#  - 중간에 하나가 실패해도 나머지는 계속 진행합니다.
#  - 마지막에 성공/건너뜀/실패 목록을 보여 줍니다.
# ============================================================

UPDATE=0
case "$1" in
  -u|--update) UPDATE=1 ;;
  -h|--help)   sed -n '2,13p' "$0"; exit 0 ;;
  "") ;;
  *) echo "알 수 없는 옵션: $1  (사용법: bash setup.sh [--update])"; exit 1 ;;
esac

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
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

# 스킬 설치/업데이트 (전역 ~/.claude/skills). $1=확인용 폴더 이름, 나머지=skills add 인자
add_skill() {
  local name="$1"; shift
  local dir="$SKILLS_DIR/$name"
  if [ -d "$dir" ] && [ $UPDATE -eq 0 ]; then skip "스킬: $name"; return; fi

  if [ -d "$dir" ]; then
    # 업데이트: 기존 폴더를 백업 → 다시 받기 → 실패하면 복구
    local bak="$dir.bak-$$"
    say "스킬 업데이트: $name"
    mv "$dir" "$bak"
    if npx --yes skills@latest add "$@" -g -a claude-code -y && [ -d "$dir" ]; then
      rm -rf "$bak"; ok "스킬 업데이트: $name"
    else
      rm -rf "$dir"; mv "$bak" "$dir"
      fail "스킬 업데이트: $name (이전 버전으로 되돌림)"
    fi
  else
    run "스킬: $name" npx --yes skills@latest add "$@" -g -a claude-code -y
  fi
}

# brew 패키지 설치/업데이트
brew_pkg() {
  local pkg="$1"
  if brew list --formula "$pkg" >/dev/null 2>&1; then
    if [ $UPDATE -eq 1 ]; then run "brew 업데이트: $pkg" brew upgrade "$pkg" || true
    else skip "brew: $pkg"; fi
  else
    run "brew: $pkg" brew install "$pkg"
  fi
}

has() { command -v "$1" >/dev/null 2>&1; }

[ $UPDATE -eq 1 ] && echo "=== 업데이트 모드: 설치된 항목도 최신 버전으로 다시 받습니다 ==="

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

[ $UPDATE -eq 1 ] && { say "brew 목록 새로고침"; brew update >/dev/null 2>&1; }

if ! has claude; then
  echo
  echo "⚠ Claude Code(claude 명령)를 찾지 못했습니다."
  echo "  플러그인·MCP 등록 단계는 실패로 표시됩니다. Claude Code 설치 후 다시 실행해 주세요."
fi

# ------------------------------------------------------------
# 1) 기본 도구
# ------------------------------------------------------------
for pkg in ffmpeg tesseract tesseract-lang node git pipx; do brew_pkg "$pkg"; done
pipx ensurepath >/dev/null 2>&1
export PATH="$HOME/.local/bin:$PATH"

if has whisper; then
  if [ $UPDATE -eq 1 ]; then run "Whisper 업데이트" pipx upgrade openai-whisper
  else skip "Whisper"; fi
else
  run "Whisper (pipx)" pipx install openai-whisper
fi

# ------------------------------------------------------------
# 2) 영상편집: HyperFrames (Claude Code 플러그인)
# ------------------------------------------------------------
if claude plugin list 2>/dev/null | grep -q "hyperframes"; then
  if [ $UPDATE -eq 1 ]; then
    say "플러그인 업데이트: HyperFrames"
    claude plugin marketplace update hyperframes 2>/dev/null
    if claude plugin update hyperframes@hyperframes; then ok "플러그인 업데이트: HyperFrames"
    else fail "플러그인 업데이트: HyperFrames"; fi
  else
    skip "플러그인: HyperFrames"
  fi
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

EARSHOT_PY="$TOOLS_DIR/earshot/.venv/bin/python"
install_earshot() {
  mkdir -p "$TOOLS_DIR" || return 1
  if [ -d "$TOOLS_DIR/earshot/.git" ]; then
    git -C "$TOOLS_DIR/earshot" pull --ff-only || return 1
  else
    git clone https://github.com/Leonxlnx/earshot "$TOOLS_DIR/earshot" || return 1
  fi
  cd "$TOOLS_DIR/earshot" || return 1
  [ -d .venv ] || python3 -m venv .venv || return 1
  .venv/bin/python -m pip install --upgrade pip || return 1
  .venv/bin/python -m pip install --upgrade torch --index-url https://download.pytorch.org/whl/cpu || return 1
  .venv/bin/python -m pip install --upgrade -e ".[mcp,llm,dev]" || return 1
  .venv/bin/python -m earshot doctor --load
  local rc=$?
  cd "$HOME"
  return $rc
}
if [ $UPDATE -eq 0 ] && [ -x "$EARSHOT_PY" ] && "$EARSHOT_PY" -c "import earshot" >/dev/null 2>&1; then
  skip "earshot"
elif [ $UPDATE -eq 1 ] && [ -d "$TOOLS_DIR/earshot/.git" ]; then
  run "earshot 업데이트" install_earshot
else
  run "earshot 설치 (~/tools/earshot)" install_earshot
fi

if claude mcp get earshot >/dev/null 2>&1; then
  skip "MCP: earshot"
else
  run "MCP: earshot 등록 (user scope)" \
    claude mcp add earshot --scope user -e EARSHOT_THREADS=3 -- "$EARSHOT_PY" -m earshot mcp
fi

add_skill earshot Leonxlnx/earshot

# ------------------------------------------------------------
# 5) 디자인
# ------------------------------------------------------------
add_skill design-taste-frontend https://github.com/Leonxlnx/taste-skill      --skill design-taste-frontend --copy
add_skill image-to-code         https://github.com/Leonxlnx/imagegen-skills --skill image-to-code --copy
add_skill web-design-guidelines vercel-labs/agent-skills --skill web-design-guidelines --copy

if has agent-browser; then
  if [ $UPDATE -eq 1 ]; then run "agent-browser CLI 업데이트" npm install -g agent-browser@latest
  else skip "agent-browser CLI"; fi
else
  run "agent-browser CLI" npm install -g agent-browser
fi
run "agent-browser 브라우저 확인/다운로드" agent-browser install
add_skill agent-browser vercel-labs/agent-browser --copy

# ------------------------------------------------------------
# 6) 목소리: VoiceStudio (Apple Silicon 전용)
# ------------------------------------------------------------
if [ "$(uname -m)" != "arm64" ]; then
  say "VoiceStudio"
  echo "  이 Mac은 Apple Silicon이 아니어서 VoiceStudio 설치를 건너뜁니다."
  SKIP+=("VoiceStudio (Intel Mac 미지원)")
elif brew list --cask voicestudio >/dev/null 2>&1; then
  if [ $UPDATE -eq 1 ]; then run "VoiceStudio 앱 업데이트" brew upgrade --cask voicestudio || true
  else skip "VoiceStudio 앱"; fi
else
  say "VoiceStudio 앱"
  brew tap debpalash/tap
  brew trust --cask debpalash/tap/voicestudio 2>/dev/null
  if brew install --cask debpalash/tap/voicestudio; then ok "VoiceStudio 앱"
  else fail "VoiceStudio 앱"; fi
fi
add_skill voicestudio debpalash/VoiceStudio

# ------------------------------------------------------------
# 6-2) 인스타그램: instagram-agent-skill (ig-* 스킬 13개)
#      릴스·캡션·캐러셀·스토리·DM 문구 작성. 자동 게시 없음, API 키 불필요.
# ------------------------------------------------------------
install_ig() {
  local repo="$TOOLS_DIR/instagram-agent-skill"
  mkdir -p "$TOOLS_DIR" "$SKILLS_DIR" || return 1
  if [ -d "$repo/.git" ]; then
    git -C "$repo" pull --ff-only || return 1
  else
    git clone https://github.com/Jakeschincariol/instagram-agent-skill.git "$repo" || return 1
  fi
  local src name
  for src in "$repo"/skills/ig-*/; do
    name="$(basename "$src")"
    rm -rf "$SKILLS_DIR/$name" && cp -R "$src" "$SKILLS_DIR/$name" || return 1
  done
  # 모든 ig 스킬이 읽는 말투 프로필: 없을 때만 템플릿 복사 (작성한 내용 보존)
  mkdir -p "$HOME/.claude/instagram"
  if [ ! -f "$HOME/.claude/instagram/voice.md" ] && [ -f "$repo/templates/voice.md" ]; then
    cp "$repo/templates/voice.md" "$HOME/.claude/instagram/voice.md"
  fi
}
if [ -d "$SKILLS_DIR/ig-reel" ] && [ $UPDATE -eq 0 ]; then
  skip "인스타그램 스킬 (ig-*)"
else
  run "인스타그램 스킬 (ig-* 13개)" install_ig
fi

# ------------------------------------------------------------
# 6-3) 영상 분석 도구: yt-dlp, WhisperX, demucs (shorts-style-library · shorts-edit 용)
#      ~/tools/video-analysis 전용 가상환경에 설치하고 ~/.local/bin 에 명령을 연결한다.
#      WhisperX는 Python 3.13 이상을 지원하지 않아 python@3.11 을 쓴다.
# ------------------------------------------------------------
VA_DIR="$TOOLS_DIR/video-analysis"
install_va() {
  brew list --formula python@3.11 >/dev/null 2>&1 || brew install python@3.11 || return 1
  local py="$(brew --prefix)/bin/python3.11"
  [ -x "$py" ] || return 1
  mkdir -p "$TOOLS_DIR" "$HOME/.local/bin" || return 1
  [ -x "$VA_DIR/bin/python" ] || "$py" -m venv "$VA_DIR" || return 1
  "$VA_DIR/bin/python" -m pip install --upgrade pip || return 1
  "$VA_DIR/bin/python" -m pip install --upgrade "yt-dlp[default]" whisperx demucs opencv-python-headless numpy || return 1
  local c
  for c in yt-dlp whisperx demucs; do
    ln -sf "$VA_DIR/bin/$c" "$HOME/.local/bin/$c" || return 1
  done
}
if [ -x "$VA_DIR/bin/whisperx" ] && [ $UPDATE -eq 0 ]; then
  skip "영상 분석 도구 (yt-dlp, WhisperX, demucs)"
else
  run "영상 분석 도구 (yt-dlp, WhisperX, demucs) — 수 GB, 오래 걸림" install_va
fi

# ------------------------------------------------------------
# 6-4) 받아쓰기: Cohere Transcribe 2 (cohere-transcribe 스킬용)
#      ~/tools/cohere-transcribe 전용 가상환경 + ~/.local/bin/cohere-transcribe 명령.
#      WhisperX와 라이브러리 버전이 부딪히지 않도록 따로 설치한다. 모델도 이때 내려받는다.
# ------------------------------------------------------------
CT_DIR="$TOOLS_DIR/cohere-transcribe"
CT_SRC="$SCRIPT_DIR/skills/cohere-transcribe/scripts/cohere_transcribe.py"
install_ct() {
  brew list --formula python@3.11 >/dev/null 2>&1 || brew install python@3.11 || return 1
  local py="$(brew --prefix)/bin/python3.11"
  [ -x "$py" ] || return 1
  mkdir -p "$TOOLS_DIR" "$HOME/.local/bin" || return 1
  rm -f "$CT_DIR/.ready"
  [ -x "$CT_DIR/bin/python" ] || "$py" -m venv "$CT_DIR" || return 1
  "$CT_DIR/bin/python" -m pip install --upgrade pip || return 1
  "$CT_DIR/bin/python" -m pip install torch==2.11.0 torchaudio==2.11.0 || return 1
  "$CT_DIR/bin/python" -m pip install --upgrade "transformers[torch,audio]>=5.27.0" || return 1
  cp "$CT_SRC" "$CT_DIR/cohere_transcribe.py" || return 1
  printf '#!/bin/sh\nexec "%s" "%s" "$@"\n' "$CT_DIR/bin/python" "$CT_DIR/cohere_transcribe.py" > "$HOME/.local/bin/cohere-transcribe" || return 1
  chmod +x "$HOME/.local/bin/cohere-transcribe" || return 1
  "$HOME/.local/bin/cohere-transcribe" --check || return 1
  touch "$CT_DIR/.ready"
}
if [ -f "$CT_DIR/.ready" ] && [ $UPDATE -eq 0 ]; then
  cp "$CT_SRC" "$CT_DIR/cohere_transcribe.py"
  skip "받아쓰기 (Cohere Transcribe 2)"
else
  run "받아쓰기 (Cohere Transcribe 2) — 수 GB, 오래 걸림" install_ct
fi

# ------------------------------------------------------------
# 6-5) 3D: Blender (blender-3d 스킬용)
# ------------------------------------------------------------
if [ -d "/Applications/Blender.app" ] || brew list --cask blender >/dev/null 2>&1; then
  if [ $UPDATE -eq 1 ] && brew list --cask blender >/dev/null 2>&1; then run "Blender 업데이트" brew upgrade --cask blender || true
  else skip "Blender"; fi
else
  run "Blender" brew install --cask blender
fi
if ! has blender && [ -x "/Applications/Blender.app/Contents/MacOS/Blender" ]; then
  mkdir -p "$HOME/.local/bin"
  printf '#!/bin/sh\nexec /Applications/Blender.app/Contents/MacOS/Blender "$@"\n' > "$HOME/.local/bin/blender"
  chmod +x "$HOME/.local/bin/blender"
fi

# ------------------------------------------------------------
# 6-6) 유튜브·디자인 레퍼런스
#      youtube-outliers: 채널 평균보다 크게 터진 영상 찾기 / yt-reference-search: 연출 기법별 영상 찾기
#      watch: 영상 화면·자막 분석 / find-references: 썸네일·디자인 레퍼런스 모으기
#      최신 yt-dlp는 유튜브에서 deno가 필요하다.
# ------------------------------------------------------------
brew_pkg deno
has yt-dlp || brew_pkg yt-dlp

# 플러그인 설치/업데이트. $1=플러그인 $2=마켓플레이스 이름 $3=GitHub 저장소
add_plugin() {
  local id="$1@$2"
  if claude plugin list 2>/dev/null | grep -qF "$id"; then
    if [ $UPDATE -eq 1 ]; then
      claude plugin marketplace update "$2" 2>/dev/null
      run "플러그인 업데이트: $1" claude plugin update "$id"
    else skip "플러그인: $1"; fi
  else
    claude plugin marketplace add "$3" 2>/dev/null
    run "플러그인: $1" claude plugin install "$id"
  fi
}
add_plugin watch claude-video bradautomates/claude-video
add_plugin yt-reference-search yt-reference-search dljake/yt-reference-search
add_skill youtube-outliers ravsau/youtuber-skills --skill youtube-outliers --copy
add_skill find-references ibelick/skills --skill find-references --copy

# ------------------------------------------------------------
# 7) 내가 만든 스킬 (이 저장소의 skills/ 폴더)
#    여기 있는 스킬은 내 저장소에서 관리하므로, 실행할 때마다 최신 내용으로 덮어씁니다.
# ------------------------------------------------------------
mkdir -p "$SKILLS_DIR"
for src in "$SCRIPT_DIR"/skills/*/; do
  [ -f "$src/SKILL.md" ] || continue
  name="$(basename "$src")"
  dst="$SKILLS_DIR/$name"
  if [ -d "$dst" ] && diff -rq "$src" "$dst" >/dev/null 2>&1; then
    skip "내 스킬: $name"
    continue
  fi
  say "내 스킬: $name"
  rm -rf "$dst.tmp" && cp -R "$src" "$dst.tmp" && rm -rf "$dst" && mv "$dst.tmp" "$dst" \
    && ok "내 스킬: $name" || fail "내 스킬: $name"
done

# ------------------------------------------------------------
# 결과 요약
# ------------------------------------------------------------
echo
echo "================ 결과 ================"
printf "\033[32m성공 (%d)\033[0m\n" "${#OK[@]}";   for i in "${OK[@]}";   do echo "  ✔ $i"; done
printf "\033[33m건너뜀 (%d)\033[0m\n" "${#SKIP[@]}"; for i in "${SKIP[@]}"; do echo "  ↷ $i"; done
printf "\033[31m실패 (%d)\033[0m\n" "${#FAIL[@]}"; for i in "${FAIL[@]}"; do echo "  ✘ $i"; done
echo "======================================"
echo "Claude Code를 다시 시작한 뒤 /skills 로 목록을 확인하세요."
[ ${#FAIL[@]} -eq 0 ] || echo "실패한 항목은 문제를 해결한 뒤 이 스크립트를 다시 실행하면 그 항목만 다시 시도합니다."
