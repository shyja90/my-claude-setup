# ============================================================
#  Claude Code 공통 스킬 설치 스크립트 (Windows)
#
#  설치 (PowerShell):
#    powershell -ExecutionPolicy Bypass -File .\setup.ps1
#  업데이트:
#    powershell -ExecutionPolicy Bypass -File .\setup.ps1 -Update
#
#  - 설치 모드: 이미 설치된 항목은 건너뜁니다.
#  - 업데이트 모드: 설치된 항목도 모두 최신 버전으로 다시 받습니다.
#    (스킬은 기존 폴더를 백업해 두고, 다시 받기에 실패하면 되돌립니다.)
#  - 중간에 하나가 실패해도 나머지는 계속 진행합니다.
#  - Tesseract 한국어 데이터 복사에는 관리자 권한이 필요할 수 있습니다.
# ============================================================

param([switch]$Update)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

$ToolsDir  = Join-Path $HOME "tools"
$SkillsDir = Join-Path $HOME ".claude\skills"

$OK = @(); $SKIP = @(); $FAIL = @()

function Say($m)  { Write-Host "`n▶ $m" -ForegroundColor Cyan }
function Ok($m)   { $script:OK   += $m; Write-Host "  ✔ $m" -ForegroundColor Green }
function Skip($m) { $script:SKIP += $m; Write-Host "  ↷ $m (이미 설치됨)" -ForegroundColor Yellow }
function Fail($m) { $script:FAIL += $m; Write-Host "  ✘ $m" -ForegroundColor Red }

function Has($cmd) { [bool](Get-Command $cmd -ErrorAction SilentlyContinue) }

# 새로 설치한 프로그램이 바로 보이도록 PATH 새로고침
function Refresh-Path {
  $machine = [Environment]::GetEnvironmentVariable("Path", "Machine")
  $user    = [Environment]::GetEnvironmentVariable("Path", "User")
  $env:Path = "$machine;$user;$HOME\.local\bin;C:\tools\bin"
}

# 스크립트 블록 실행 → 결과 기록 (외부 명령 종료 코드까지 확인)
function Run($desc, [scriptblock]$block) {
  Say $desc
  try {
    $global:LASTEXITCODE = 0
    & $block
    if ($LASTEXITCODE -ne 0) { throw "exit code $LASTEXITCODE" }
    Ok $desc
  } catch {
    Write-Host "    $_" -ForegroundColor DarkGray
    Fail $desc
  }
}

# winget 패키지 설치/업데이트 ($id=winget ID, $cmd=설치 여부 확인용 명령)
function Winget-Install($name, $id, $cmd) {
  if ($cmd -and (Has $cmd)) {
    if ($Update) {
      Say "업데이트: $name"
      winget upgrade --id $id -e --accept-source-agreements --accept-package-agreements --silent
      # 이미 최신이면 winget이 0이 아닌 코드를 돌려주므로 실패로 치지 않음
      Ok "업데이트 확인: $name"
    } else { Skip $name }
    return
  }
  Run $name { winget install --id $id -e --accept-source-agreements --accept-package-agreements --silent }
  Refresh-Path
}

# 스킬 설치/업데이트 (전역 ~/.claude/skills). $name=확인용 폴더 이름
function Add-Skill($name, [string[]]$skillArgs) {
  $dir = Join-Path $SkillsDir $name
  if ((Test-Path $dir) -and -not $Update) { Skip "스킬: $name"; return }

  if (Test-Path $dir) {
    # 업데이트: 기존 폴더를 백업 → 다시 받기 → 실패하면 복구
    $bak = "$dir.bak-$PID"
    Say "스킬 업데이트: $name"
    Move-Item $dir $bak
    $global:LASTEXITCODE = 0
    npx --yes skills@latest add @skillArgs -g -a claude-code -y
    if ($LASTEXITCODE -eq 0 -and (Test-Path $dir)) {
      Remove-Item $bak -Recurse -Force
      Ok "스킬 업데이트: $name"
    } else {
      if (Test-Path $dir) { Remove-Item $dir -Recurse -Force }
      Move-Item $bak $dir
      Fail "스킬 업데이트: $name (이전 버전으로 되돌림)"
    }
  } else {
    Run "스킬: $name" { npx --yes skills@latest add @skillArgs -g -a claude-code -y }
  }
}

if ($Update) { Write-Host "=== 업데이트 모드: 설치된 항목도 최신 버전으로 다시 받습니다 ===" -ForegroundColor Magenta }

# ------------------------------------------------------------
# 0) 사전 확인
# ------------------------------------------------------------
if (-not (Has winget)) {
  Write-Host "winget을 찾지 못했습니다. Microsoft Store에서 '앱 설치 관리자(App Installer)'를 설치한 뒤 다시 실행해 주세요." -ForegroundColor Red
  exit 1
}
if (-not (Has claude)) {
  Write-Host "`n⚠ Claude Code(claude 명령)를 찾지 못했습니다." -ForegroundColor Yellow
  Write-Host "  플러그인·MCP 등록 단계는 실패로 표시됩니다. Claude Code 설치 후 다시 실행해 주세요." -ForegroundColor Yellow
}

# ------------------------------------------------------------
# 1) 기본 도구
# ------------------------------------------------------------
Winget-Install "Git"       "Git.Git"                  "git"
Winget-Install "Node.js"   "OpenJS.NodeJS.LTS"        "node"
Winget-Install "Python"    "Python.Python.3.12"       "python"
Winget-Install "FFmpeg"    "Gyan.FFmpeg"              "ffmpeg"
Winget-Install "Tesseract" "UB-Mannheim.TesseractOCR" "tesseract"

# Tesseract 한국어 데이터 (macOS의 tesseract-lang 대신)
$tessdata = "C:\Program Files\Tesseract-OCR\tessdata"
if ((Test-Path (Join-Path $tessdata "kor.traineddata")) -and -not $Update) {
  Skip "Tesseract 한국어 데이터"
} else {
  Run "Tesseract 한국어 데이터" {
    foreach ($lang in @("kor", "kor_vert")) {
      Invoke-WebRequest "https://github.com/tesseract-ocr/tessdata_fast/raw/main/$lang.traineddata" `
        -OutFile (Join-Path $tessdata "$lang.traineddata") -ErrorAction Stop
    }
  }
}
# Tesseract 경로를 PATH에 추가 (설치 프로그램이 추가하지 않는 경우 대비)
if (-not (Has tesseract) -and (Test-Path "C:\Program Files\Tesseract-OCR\tesseract.exe")) {
  $env:Path += ";C:\Program Files\Tesseract-OCR"
}

# Whisper
# Windows에서는 pipx를 쓰지 않는다. 보안 프로그램(AhnLab·DRM 등)이 프로세스 출력에
# "ANOMALY: meaningless REX prefix used" 같은 문구를 끼워 넣으면 pipx가 해석에 실패하기 때문.
# → C:\tools\whisper 전용 가상환경에 설치하고, C:\tools\bin\whisper.cmd 로 연결한다.
# (경로를 C:\ 아래로 두어 한글 사용자 이름 문제도 피한다.)
[Environment]::SetEnvironmentVariable("PYTHONUTF8", "1", "User"); $env:PYTHONUTF8 = "1"
$WhisperDir = "C:\tools\whisper"
$WhisperPy  = Join-Path $WhisperDir "Scripts\python.exe"
$WhisperExe = Join-Path $WhisperDir "Scripts\whisper.exe"
$BinDir     = "C:\tools\bin"

if ((Test-Path $WhisperExe) -and -not $Update) {
  Skip "Whisper"
} else {
  $label = if (Test-Path $WhisperExe) { "Whisper 업데이트" } else { "Whisper (C:\tools\whisper)" }
  Run $label {
    # 예전 pipx 설치 실패 흔적 정리
    Remove-Item "C:\pipx\venvs\openai-whisper", "$env:LOCALAPPDATA\pipx\pipx\venvs\openai-whisper" `
      -Recurse -Force -ErrorAction SilentlyContinue
    if (-not (Test-Path $WhisperPy)) {
      python -m venv $WhisperDir
      if ($LASTEXITCODE -ne 0) { throw "가상환경 생성 실패" }
    }
    & $WhisperPy -m pip install --upgrade pip
    & $WhisperPy -m pip install --upgrade openai-whisper
    if ($LASTEXITCODE -ne 0) { throw "openai-whisper 설치 실패" }
    New-Item -ItemType Directory -Force -Path $BinDir | Out-Null
    Set-Content (Join-Path $BinDir "whisper.cmd") "@`"$WhisperExe`" %*" -Encoding ASCII
    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if ($userPath -notlike "*$BinDir*") {
      [Environment]::SetEnvironmentVariable("Path", "$userPath;$BinDir", "User")
    }
    $env:Path += ";$BinDir"
  }
}

# ------------------------------------------------------------
# 2) 영상편집: HyperFrames (Claude Code 플러그인)
# ------------------------------------------------------------
if ((claude plugin list 2>$null) -match "hyperframes") {
  if ($Update) {
    Run "플러그인 업데이트: HyperFrames" {
      claude plugin marketplace update hyperframes 2>$null
      $global:LASTEXITCODE = 0
      claude plugin update hyperframes@hyperframes
    }
  } else { Skip "플러그인: HyperFrames" }
} else {
  Run "플러그인: HyperFrames" {
    claude plugin marketplace add heygen-com/hyperframes 2>$null
    $global:LASTEXITCODE = 0
    claude plugin install hyperframes@hyperframes
  }
}

# ------------------------------------------------------------
# 3) 파인드스킬즈
# ------------------------------------------------------------
Add-Skill "find-skills" @("vercel-labs/skills", "--skill", "find-skills")

# ------------------------------------------------------------
# 4) 효과음: Openverse SFX + earshot
# ------------------------------------------------------------
Add-Skill "openverse-sfx" @("https://github.com/varnan-tech/opendirectory", "--skill", "openverse-sfx")

$Earshot = Join-Path $ToolsDir "earshot"
$Py      = Join-Path $Earshot ".venv\Scripts\python.exe"

$earshotReady = $false
if (Test-Path $Py) { & $Py -c "import earshot" 2>$null; $earshotReady = ($LASTEXITCODE -eq 0) }

if ($earshotReady -and -not $Update) {
  Skip "earshot"
} else {
  $label = if ($Update -and (Test-Path (Join-Path $Earshot ".git"))) { "earshot 업데이트" } else { "earshot 설치 (~\tools\earshot)" }
  Run $label {
    New-Item -ItemType Directory -Force -Path $ToolsDir | Out-Null
    if (Test-Path (Join-Path $Earshot ".git")) {
      git -C $Earshot pull --ff-only
      if ($LASTEXITCODE -ne 0) { throw "git pull 실패" }
    } else {
      git clone https://github.com/Leonxlnx/earshot $Earshot
      if ($LASTEXITCODE -ne 0) { throw "git clone 실패" }
    }
    if (-not (Test-Path $Py)) { python -m venv (Join-Path $Earshot ".venv") }
    & $Py -m pip install --upgrade pip
    & $Py -m pip install --upgrade torch --index-url https://download.pytorch.org/whl/cpu
    if ($LASTEXITCODE -ne 0) { throw "torch 설치 실패" }
    Push-Location $Earshot
    try {
      & $Py -m pip install --upgrade -e ".[mcp,llm,dev]"
      if ($LASTEXITCODE -ne 0) { throw "earshot 설치 실패" }
      & $Py -m earshot doctor --load
    } finally { Pop-Location }
  }
}

claude mcp get earshot *> $null
if ($LASTEXITCODE -eq 0) {
  Skip "MCP: earshot"
} else {
  Run "MCP: earshot 등록 (user scope)" {
    claude mcp add earshot --scope user -e EARSHOT_THREADS=3 '--' $Py -m earshot mcp
  }
}

Add-Skill "earshot" @("Leonxlnx/earshot")

# ------------------------------------------------------------
# 5) 디자인
# ------------------------------------------------------------
Add-Skill "design-taste-frontend" @("https://github.com/Leonxlnx/taste-skill", "--skill", "design-taste-frontend", "--copy")
Add-Skill "image-to-code"         @("https://github.com/Leonxlnx/imagegen-skills", "--skill", "image-to-code", "--copy")
Add-Skill "web-design-guidelines" @("vercel-labs/agent-skills", "--skill", "web-design-guidelines", "--copy")

if (Has agent-browser) {
  if ($Update) { Run "agent-browser CLI 업데이트" { npm install -g agent-browser@latest } }
  else { Skip "agent-browser CLI" }
} else {
  Run "agent-browser CLI" { npm install -g agent-browser }
  Refresh-Path
}
Run "agent-browser 브라우저 확인/다운로드" { agent-browser install }
Add-Skill "agent-browser" @("vercel-labs/agent-browser", "--copy")

# ------------------------------------------------------------
# 6) 목소리: VoiceStudio
#    (공식 설치 스크립트 사용. NVIDIA GPU가 없으면 CPU로 동작하며 느립니다.)
# ------------------------------------------------------------
$vsInstalled = Get-ItemProperty "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*", `
                                "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*" -ErrorAction SilentlyContinue |
               Where-Object { $_.DisplayName -like "*VoiceStudio*" }
if ($vsInstalled -and -not $Update) {
  Skip "VoiceStudio 앱"
} else {
  $label = if ($vsInstalled) { "VoiceStudio 앱 업데이트" } else { "VoiceStudio 앱" }
  Run $label { Invoke-RestMethod https://voicestudio.sh/install.ps1 | Invoke-Expression }
}
Add-Skill "voicestudio" @("debpalash/VoiceStudio")

# ------------------------------------------------------------
# 6-2) 인스타그램: instagram-agent-skill (ig-* 스킬 13개)
#      릴스·캡션·캐러셀·스토리·DM 문구 작성. 자동 게시 없음, API 키 불필요.
#      스킬의 파이썬 도구는 python3 명령으로 실행되므로 C:\tools\bin\python3.cmd 를 만들어 둔다.
# ------------------------------------------------------------
$IgRepo = Join-Path $ToolsDir "instagram-agent-skill"
if ((Test-Path (Join-Path $SkillsDir "ig-reel")) -and -not $Update) {
  Skip "인스타그램 스킬 (ig-*)"
} else {
  Run "인스타그램 스킬 (ig-* 13개)" {
    New-Item -ItemType Directory -Force -Path $ToolsDir, $SkillsDir | Out-Null
    if (Test-Path (Join-Path $IgRepo ".git")) {
      git -C $IgRepo pull --ff-only
      if ($LASTEXITCODE -ne 0) { throw "git pull 실패" }
    } else {
      git clone https://github.com/Jakeschincariol/instagram-agent-skill.git $IgRepo
      if ($LASTEXITCODE -ne 0) { throw "git clone 실패" }
    }
    Get-ChildItem (Join-Path $IgRepo "skills") -Directory -Filter "ig-*" | ForEach-Object {
      $dst = Join-Path $SkillsDir $_.Name
      if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
      Copy-Item $_.FullName $dst -Recurse -ErrorAction Stop
    }
    # 모든 ig 스킬이 읽는 말투 프로필: 없을 때만 템플릿 복사 (작성한 내용 보존)
    $igHome = Join-Path $HOME ".claude\instagram"
    New-Item -ItemType Directory -Force -Path $igHome | Out-Null
    $voice = Join-Path $igHome "voice.md"
    $tpl = Join-Path $IgRepo "templates\voice.md"
    if (-not (Test-Path $voice) -and (Test-Path $tpl)) { Copy-Item $tpl $voice }
    # python3 명령 연결 (Windows용 Python에는 python3.exe가 없다)
    New-Item -ItemType Directory -Force -Path "C:\tools\bin" | Out-Null
    Set-Content "C:\tools\bin\python3.cmd" '@python %*' -Encoding ASCII
    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if ($userPath -notlike "*C:\tools\bin*") {
      [Environment]::SetEnvironmentVariable("Path", "C:\tools\bin;$userPath", "User")
    }
  }
}

# ------------------------------------------------------------
# 6-3) 영상 분석 도구: yt-dlp, WhisperX, demucs (shorts-style-library · shorts-edit 용)
#      C:\tools\video-analysis 전용 가상환경 + C:\tools\bin 의 .cmd 연결.
#      NVIDIA 그래픽카드가 있으면 CUDA용 torch를 먼저 설치해 GPU로 돌린다.
# ------------------------------------------------------------
$VaDir = "C:\tools\video-analysis"
$VaPy  = Join-Path $VaDir "Scripts\python.exe"
if ((Test-Path (Join-Path $VaDir "Scripts\whisperx.exe")) -and -not $Update) {
  Skip "영상 분석 도구 (yt-dlp, WhisperX, demucs)"
} else {
  Run "영상 분석 도구 (yt-dlp, WhisperX, demucs) — 수 GB, 오래 걸림" {
    if (-not (Test-Path $VaPy)) {
      python -m venv $VaDir
      if ($LASTEXITCODE -ne 0) { throw "가상환경 생성 실패" }
    }
    & $VaPy -m pip install --upgrade pip
    if (Has nvidia-smi) {
      Write-Host "    NVIDIA GPU 감지 → CUDA용 torch 설치" -ForegroundColor DarkGray
      & $VaPy -m pip install --upgrade torch torchaudio --index-url https://download.pytorch.org/whl/cu124
      if ($LASTEXITCODE -ne 0) { Write-Host "    CUDA torch 설치 실패 → CPU용으로 계속" -ForegroundColor DarkGray }
    }
    & $VaPy -m pip install --upgrade "yt-dlp[default]" whisperx demucs opencv-python-headless numpy
    if ($LASTEXITCODE -ne 0) { throw "분석 도구 설치 실패" }
    New-Item -ItemType Directory -Force -Path "C:\tools\bin" | Out-Null
    foreach ($c in @("yt-dlp", "whisperx", "demucs")) {
      Set-Content "C:\tools\bin\$c.cmd" "@`"$VaDir\Scripts\$c.exe`" %*" -Encoding ASCII
    }
    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if ($userPath -notlike "*C:\tools\bin*") {
      [Environment]::SetEnvironmentVariable("Path", "C:\tools\bin;$userPath", "User")
    }
  }
}

# ------------------------------------------------------------
# 6-4) 받아쓰기: Cohere Transcribe 2 (cohere-transcribe 스킬용)
#      C:\tools\cohere-transcribe 전용 가상환경 + C:\tools\bin\cohere-transcribe.cmd
#      WhisperX와 라이브러리 버전이 부딪히지 않도록 따로 설치한다. 모델도 이때 내려받는다.
#      GPU용 torch는 cu128 → cu126(예전 그래픽카드) 순서로 실제 연산까지 확인하고, 안 되면 CPU용을 쓴다.
# ------------------------------------------------------------
$CtDir   = "C:\tools\cohere-transcribe"
$CtPy    = Join-Path $CtDir "Scripts\python.exe"
$CtApp   = Join-Path $CtDir "cohere_transcribe.py"
$CtReady = Join-Path $CtDir ".ready"
$CtSrc   = Join-Path $PSScriptRoot "skills\cohere-transcribe\scripts\cohere_transcribe.py"
if ((Test-Path $CtReady) -and -not $Update) {
  Copy-Item $CtSrc $CtApp -Force
  Skip "받아쓰기 (Cohere Transcribe 2)"
} else {
  Run "받아쓰기 (Cohere Transcribe 2) — 수 GB, 오래 걸림" {
    Remove-Item $CtReady -Force -ErrorAction SilentlyContinue
    if (-not (Test-Path $CtPy)) {
      python -m venv $CtDir
      if ($LASTEXITCODE -ne 0) { throw "가상환경 생성 실패" }
    }
    & $CtPy -c "import sys; sys.exit(sys.version_info < (3, 11))"
    if ($LASTEXITCODE -ne 0) { throw "Python 3.11 이상이 필요합니다" }
    & $CtPy -m pip install --upgrade pip
    $gpu = $false
    if (Has nvidia-smi) {
      foreach ($cu in @("cu128", "cu126")) {
        Write-Host "    NVIDIA GPU 감지 → $cu torch 설치" -ForegroundColor DarkGray
        & $CtPy -m pip install --upgrade "torch==2.11.0+$cu" "torchaudio==2.11.0+$cu" --extra-index-url "https://download.pytorch.org/whl/$cu"
        if ($LASTEXITCODE -ne 0) { continue }
        & $CtPy -c "import torch; x = torch.ones(8, 8, device='cuda'); (x @ x).sum().item()"
        if ($LASTEXITCODE -eq 0) { $gpu = $true; break }
      }
      if (-not $gpu) { Write-Host "    GPU를 쓸 수 없어 CPU용으로 계속" -ForegroundColor DarkGray }
    }
    if (-not $gpu) {
      & $CtPy -m pip install --upgrade "torch==2.11.0" "torchaudio==2.11.0" --index-url https://download.pytorch.org/whl/cpu
      if ($LASTEXITCODE -ne 0) { throw "torch 설치 실패" }
    }
    & $CtPy -m pip install --upgrade "transformers[torch,audio]>=5.27.0"
    if ($LASTEXITCODE -ne 0) { throw "transformers 설치 실패" }
    Copy-Item $CtSrc $CtApp -Force -ErrorAction Stop
    New-Item -ItemType Directory -Force -Path "C:\tools\bin" | Out-Null
    Set-Content "C:\tools\bin\cohere-transcribe.cmd" "@`"$CtPy`" `"$CtApp`" %*" -Encoding ASCII
    $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
    if ($userPath -notlike "*C:\tools\bin*") {
      [Environment]::SetEnvironmentVariable("Path", "C:\tools\bin;$userPath", "User")
    }
    & $CtPy $CtApp --check
    if ($LASTEXITCODE -ne 0) { throw "모델 내려받기·확인 실패" }
    New-Item -ItemType File -Force -Path $CtReady | Out-Null
  }
}

# ------------------------------------------------------------
# 6-5) 3D: Blender (blender-3d 스킬용)
#      Blender는 PATH에 등록되지 않으므로 C:\tools\bin\blender.cmd 로 연결한다.
#      설치할 때 Windows 관리자 권한 확인 창이 뜰 수 있다.
# ------------------------------------------------------------
function Find-Blender {
  Get-ChildItem "$env:ProgramFiles\Blender Foundation\*\blender.exe" -ErrorAction SilentlyContinue |
    Sort-Object { [version](($_.Directory.Name -replace '[^\d.]', '') -replace '^(\d+)$', '$1.0') } | Select-Object -Last 1
}
if ((Find-Blender) -and -not $Update) {
  Skip "Blender"
} elseif (Find-Blender) {
  Say "업데이트: Blender"
  winget upgrade --id BlenderFoundation.Blender -e --accept-source-agreements --accept-package-agreements --silent
  Ok "업데이트 확인: Blender"
} else {
  Run "Blender" { winget install --id BlenderFoundation.Blender -e --accept-source-agreements --accept-package-agreements --silent }
}
$blenderExe = Find-Blender
if ($blenderExe) {
  New-Item -ItemType Directory -Force -Path "C:\tools\bin" | Out-Null
  Set-Content "C:\tools\bin\blender.cmd" "@`"$($blenderExe.FullName)`" %*" -Encoding ASCII
  $userPath = [Environment]::GetEnvironmentVariable("Path", "User")
  if ($userPath -notlike "*C:\tools\bin*") {
    [Environment]::SetEnvironmentVariable("Path", "C:\tools\bin;$userPath", "User")
  }
}

# ------------------------------------------------------------
# 6-6) 유튜브·디자인 레퍼런스
#      youtube-outliers: 채널 평균보다 크게 터진 영상 찾기 / yt-reference-search: 연출 기법별 영상 찾기
#      watch: 영상 화면·자막 분석 / find-references: 썸네일·디자인 레퍼런스 모으기
#      최신 yt-dlp는 유튜브에서 deno가 필요하다. 또 yt-reference-search는 yt-dlp.cmd를 실행하지 못해
#      6-3의 yt-dlp와 별도로 yt-dlp.exe가 있어야 한다.
# ------------------------------------------------------------
Winget-Install "Deno"         "DenoLand.Deno"  "deno"
Winget-Install "yt-dlp (exe)" "yt-dlp.yt-dlp"  "yt-dlp.exe"

# 플러그인 설치/업데이트. $name=플러그인, $market=마켓플레이스 이름, $repo=GitHub 저장소
function Add-Plugin($name, $market, $repo) {
  $id = "$name@$market"
  if ((claude plugin list 2>$null) -match [regex]::Escape($id)) {
    if ($Update) {
      Run "플러그인 업데이트: $name" {
        claude plugin marketplace update $market 2>$null
        $global:LASTEXITCODE = 0
        claude plugin update $id
      }
    } else { Skip "플러그인: $name" }
  } else {
    Run "플러그인: $name" {
      claude plugin marketplace add $repo 2>$null
      $global:LASTEXITCODE = 0
      claude plugin install $id
    }
  }
}
Add-Plugin "watch" "claude-video" "bradautomates/claude-video"
Add-Plugin "yt-reference-search" "yt-reference-search" "dljake/yt-reference-search"
Add-Skill "youtube-outliers" @("ravsau/youtuber-skills", "--skill", "youtube-outliers", "--copy")
Add-Skill "find-references"  @("ibelick/skills", "--skill", "find-references", "--copy")

# ------------------------------------------------------------
# 7) 내가 만든 스킬 (이 저장소의 skills\ 폴더)
#    여기 있는 스킬은 내 저장소에서 관리하므로, 실행할 때마다 최신 내용으로 덮어씁니다.
# ------------------------------------------------------------
New-Item -ItemType Directory -Force -Path $SkillsDir | Out-Null
$localSkills = Join-Path $PSScriptRoot "skills"
if (Test-Path $localSkills) {
  Get-ChildItem $localSkills -Directory | Where-Object { Test-Path (Join-Path $_.FullName "SKILL.md") } | ForEach-Object {
    $name = $_.Name
    $src  = $_.FullName
    $dst  = Join-Path $SkillsDir $name
    $same = $false
    if (Test-Path (Join-Path $dst "SKILL.md")) {
      # SKILL.md뿐 아니라 scripts 등 모든 파일을 비교한다 (실행하며 생기는 __pycache__는 제외)
      $sig = { param($d) (Get-ChildItem $d -Recurse -File | Where-Object { $_.FullName -notlike "*__pycache__*" } |
        ForEach-Object { $_.FullName.Substring($d.Length) + "=" + (Get-FileHash $_.FullName).Hash } | Sort-Object) -join "|" }
      $same = (& $sig $src) -eq (& $sig $dst)
    }
    if ($same) { Skip "내 스킬: $name" }
    else {
      Run "내 스킬: $name" {
        if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
        Copy-Item $src $dst -Recurse -ErrorAction Stop
      }
    }
  }
}

# ------------------------------------------------------------
# 결과 요약
# ------------------------------------------------------------
Write-Host "`n================ 결과 ================"
Write-Host "성공 ($($OK.Count))"   -ForegroundColor Green;  $OK   | ForEach-Object { Write-Host "  ✔ $_" }
Write-Host "건너뜀 ($($SKIP.Count))" -ForegroundColor Yellow; $SKIP | ForEach-Object { Write-Host "  ↷ $_" }
Write-Host "실패 ($($FAIL.Count))" -ForegroundColor Red;    $FAIL | ForEach-Object { Write-Host "  ✘ $_" }
Write-Host "======================================"
Write-Host "PowerShell 창과 Claude Code를 다시 연 뒤 /skills 로 목록을 확인하세요."
if ($FAIL.Count -gt 0) {
  Write-Host "실패한 항목은 문제를 해결한 뒤 이 스크립트를 다시 실행하면 그 항목만 다시 시도합니다."
}
