# humanize 실행 파일 + humanize-korean 스킬 설치 (Windows). 사용자 폴더에만 쓴다.
$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$Repo = "clazic/pes-humanize-releases"
$Ver = if ($env:HUMANIZE_VERSION) { $env:HUMANIZE_VERSION } else { "v0.1.3" }
$A = "humanize-windows-x64.exe"
$B = "https://github.com/$Repo/releases/download/$Ver"
$T = Join-Path $env:TEMP "humanize-$(Get-Random)"; New-Item -ItemType Directory $T | Out-Null
try {
  $wc = New-Object Net.WebClient
  $wc.DownloadFile("$B/$A", "$T\$A"); $wc.DownloadFile("$B/SHA256SUMS", "$T\SHA256SUMS")
  $want = ((Get-Content "$T\SHA256SUMS") | Where-Object { $_ -match " $([regex]::Escape($A))$" } | Select-Object -First 1) -split "\s+" | Select-Object -First 1
  $got = (Get-FileHash "$T\$A" -Algorithm SHA256).Hash.ToLower()
  if (-not $want -or $want -ne $got) { throw "내려받은 파일 확인값이 달라요" }
  $bin = Join-Path $env:USERPROFILE ".local\bin"; $sk = Join-Path $env:USERPROFILE ".claude\skills\humanize-korean"
  New-Item -ItemType Directory -Force $bin, $sk | Out-Null
  Copy-Item "$T\$A" (Join-Path $bin "humanize.exe") -Force
  $wc.Encoding = [Text.Encoding]::UTF8
  [IO.File]::WriteAllText((Join-Path $sk "SKILL.md"), $wc.DownloadString("$B/SKILL.md"), (New-Object Text.UTF8Encoding($false)))
  $rd = Join-Path $sk "references"; New-Item -ItemType Directory -Force $rd | Out-Null
  $raw = "https://raw.githubusercontent.com/$Repo/$Ver"
  foreach ($f in @("quick-rules.md", "ai-tell-taxonomy.md", "rewriting-playbook.md", "diagnosis-rules.md", "original-agent-humanize-monolith.md")) {
    try { [IO.File]::WriteAllText((Join-Path $rd $f), $wc.DownloadString("$raw/skills/humanize-korean/references/$f"), (New-Object Text.UTF8Encoding($false))) } catch { }
  }
  try { [IO.File]::WriteAllText((Join-Path $sk "LICENSE-im-not-ai.txt"), $wc.DownloadString("$raw/LICENSE-im-not-ai.txt"), (New-Object Text.UTF8Encoding($false))) } catch { }
  Write-Output "humanize $Ver → $bin\humanize.exe"
} finally { Remove-Item -Recurse -Force $T -ErrorAction SilentlyContinue }
