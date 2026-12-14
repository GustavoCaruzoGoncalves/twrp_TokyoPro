# Somente LEITURA — recusa qualquer comando w/e/unlock.
param(
  [Parameter(Mandatory = $true)][string]$OutDir,
  [string]$MirrorDir = ''
)

$ErrorActionPreference = 'Stop'
$py = 'C:\Users\Administrator\AppData\Local\Programs\Python\Python311\python.exe'
$mtk = 'C:\Users\Administrator\Documents\twrp_TokyoPro\tools\mtkclient'
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

$parts = @(
  'recovery',
  'recovery2',
  'boot',
  'boot2',
  'vbmeta',
  'vbmeta_system',
  'vbmeta_vendor',
  'dtbo'
)
$files = $parts | ForEach-Object { Join-Path $OutDir "$_.img" }
$partList = ($parts -join ',')
$fileList = ($files -join ',')

Push-Location $mtk
try {
  Write-Host "MTK READ-ONLY dump -> $OutDir"
  Write-Host "Waiting for BROM/preloader (power-off + Vol+/Vol- + USB, or catch reboot preloader)..."
  # Guard: only 'r' command.
  # IMPORTANT: connection flags MUST come AFTER subcommand `r` (argparse quirk).
  & $py mtk.py r --skipwdt --serialport=DETECT $partList $fileList
  $code = $LASTEXITCODE
} finally {
  Pop-Location
}

if ($code -ne 0) { throw "mtk.py r failed with exit $code" }

$meta = @()
foreach ($f in Get-ChildItem $OutDir -Filter *.img) {
  $h = (Get-FileHash $f.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
  $meta += [pscustomobject]@{ file = $f.Name; bytes = $f.Length; sha256 = $h }
  "{0}  {1}" -f $h, $f.Name | Add-Content (Join-Path $OutDir 'SHA256SUMS.txt')
}
$meta | ConvertTo-Json -Depth 4 | Set-Content (Join-Path $OutDir 'manifest.json') -Encoding utf8

# Independent mirror copy
if ($MirrorDir) {
  New-Item -ItemType Directory -Force -Path $MirrorDir | Out-Null
  Copy-Item (Join-Path $OutDir '*') $MirrorDir -Force
  Write-Host "Mirrored to $MirrorDir"
}

Write-Host 'DUMP_OK'
$meta | Format-Table -AutoSize
