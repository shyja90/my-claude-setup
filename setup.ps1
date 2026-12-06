# ============================================================
#  Claude Code 공통 스킬 설치 스크립트 (Windows)
#  실행 (PowerShell):
#    powershell -ExecutionPolicy Bypass -File .\setup.ps1
#  - 이미 설치된 항목은 건너뜁니다.
#  - 중간에 하나가 실패해도 나머지는 계속 설치합니다.
#  - 마지막에 성공/건너뜀/실패 목록을 보여 줍니다.
#  - Tesseract 한국어 데이터 복사에는 관리자 권한이 필요할 수 있습니다.
# ============================================================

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
  $env:Path = "$machine;$user;$HOME\.local\bin"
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

# winget 패키지 설치 ($id=winget ID, $cmd=설치 여부 확인용 명령)
function Winget-Install($name, $id, $cmd) {
  if ($cmd -and (Has $cmd)) { Skip $name; return }
  Run $name { winget install --id $id -e --accept-source-agreements --accept-package-agreements --silent }
  Refresh-Path
}

# 스킬 설치 (전역 ~/.claude/skills). $name=확인용 폴더 이름
function Add-Skill($name, [string[]]$skillArgs) {
  if (Test-Path (Join-Path $SkillsDir $name)) { Skip "스킬: $name"; return }
  Run "스킬: $name" { npx --yes skills@latest add @skillArgs -g -a claude-code -y }
}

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
if (Test-Path (Join-Path $tessdata "kor.traineddata")) {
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

# pipx + Whisper
if (Has whisper) {
  Skip "Whisper"
} else {
  Run "pipx" { python -m pip install --user --upgrade pipx; python -m pipx ensurepath }
  Refresh-Path
  Run "Whisper (pipx)" { python -m pipx install openai-whisper }
}

# ------------------------------------------------------------
# 2) 영상편집: HyperFrames (Claude Code 플러그인)
# ------------------------------------------------------------
if ((claude plugin list 2>$null) -match "hyperframes") {
  Skip "플러그인: HyperFrames"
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

Run "earshot 설치 (~\tools\earshot)" {
  New-Item -ItemType Directory -Force -Path $ToolsDir | Out-Null
  if (Test-Path (Join-Path $Earshot ".git")) {
    git -C $Earshot pull --ff-only
    $global:LASTEXITCODE = 0
  } else {
    git clone https://github.com/Leonxlnx/earshot $Earshot
    if ($LASTEXITCODE -ne 0) { throw "git clone 실패" }
  }
  if (-not (Test-Path $Py)) { python -m venv (Join-Path $Earshot ".venv") }
  & $Py -m pip install --upgrade pip
  & $Py -m pip install torch --index-url https://download.pytorch.org/whl/cpu
  if ($LASTEXITCODE -ne 0) { throw "torch 설치 실패" }
  Push-Location $Earshot
  try {
    & $Py -m pip install -e ".[mcp,llm,dev]"
    if ($LASTEXITCODE -ne 0) { throw "earshot 설치 실패" }
    & $Py -m earshot doctor --load
  } finally { Pop-Location }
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

if (Has agent-browser) { Skip "agent-browser CLI" }
else { Run "agent-browser CLI" { npm install -g agent-browser }; Refresh-Path }
Run "agent-browser 브라우저 다운로드" { agent-browser install }
Add-Skill "agent-browser" @("vercel-labs/agent-browser", "--copy")

# ------------------------------------------------------------
# 6) 목소리: VoiceStudio
#    (공식 설치 스크립트 사용. NVIDIA GPU가 없으면 CPU로 동작하며 느립니다.)
# ------------------------------------------------------------
$vsInstalled = Get-ItemProperty "HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*", `
                                "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*" -ErrorAction SilentlyContinue |
               Where-Object { $_.DisplayName -like "*VoiceStudio*" }
if ($vsInstalled) {
  Skip "VoiceStudio 앱"
} else {
  Run "VoiceStudio 앱" { Invoke-RestMethod https://voicestudio.sh/install.ps1 | Invoke-Expression }
}
Add-Skill "voicestudio" @("debpalash/VoiceStudio")

# ------------------------------------------------------------
# 결과 요약
# ------------------------------------------------------------
Write-Host "`n================ 설치 결과 ================"
Write-Host "성공 ($($OK.Count))"   -ForegroundColor Green;  $OK   | ForEach-Object { Write-Host "  ✔ $_" }
Write-Host "건너뜀 ($($SKIP.Count))" -ForegroundColor Yellow; $SKIP | ForEach-Object { Write-Host "  ↷ $_" }
Write-Host "실패 ($($FAIL.Count))" -ForegroundColor Red;    $FAIL | ForEach-Object { Write-Host "  ✘ $_" }
Write-Host "==========================================="
Write-Host "PowerShell 창과 Claude Code를 다시 연 뒤 /skills 로 목록을 확인하세요."
if ($FAIL.Count -gt 0) {
  Write-Host "실패한 항목은 문제를 해결한 뒤 이 스크립트를 다시 실행하면 그 항목만 설치됩니다."
}
