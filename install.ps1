# Ставит agency-design и 21st-ui из этого репозитория, остальные скиллы качает из оригиналов.
$ErrorActionPreference = 'Stop'
$here = $PSScriptRoot
$dest = if ($env:CLAUDE_SKILLS_DIR) { $env:CLAUDE_SKILLS_DIR } else { Join-Path $HOME '.claude\skills' }
New-Item -ItemType Directory -Force $dest | Out-Null
foreach ($s in 'agency-design','21st-ui') {
  $t = Join-Path $dest $s; if (Test-Path $t) { Remove-Item -Recurse -Force $t }
  Copy-Item -Recurse (Join-Path $here "skills\$s") $t; Write-Host "ok  $s"
}
$tmp = Join-Path ([IO.Path]::GetTempPath()) ("cps-" + [guid]::NewGuid()); New-Item -ItemType Directory $tmp | Out-Null
try {
  foreach ($line in Get-Content -Encoding UTF8 (Join-Path $here 'skills.txt')) {
    if ($line -match '^\s*#' -or -not $line.Trim()) { continue }
    $name, $repo, $path = $line.Split('|') | ForEach-Object { $_.Trim() }
    $dir = Join-Path $tmp ($repo -replace '/','_')
    if (-not (Test-Path $dir)) { git clone -q --depth 1 "https://github.com/$repo.git" $dir }
    $src = Join-Path $dir $path
    if (Test-Path (Join-Path $src 'SKILL.md')) {
      $t = Join-Path $dest $name; if (Test-Path $t) { Remove-Item -Recurse -Force $t }
      New-Item -ItemType Directory $t | Out-Null
      Get-ChildItem -Force $src | Where-Object Name -ne '.git' | Copy-Item -Recurse -Destination $t
      Write-Host "ok  $name  <- github.com/$repo"
    } else { Write-Host "!!  ${name}: не найден $path в $repo" }
  }
} finally { Remove-Item -Recurse -Force $tmp }
Write-Host "Готово: $dest. Перезапусти Claude Code."
