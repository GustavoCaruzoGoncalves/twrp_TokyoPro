# Bloqueia comandos destrutivos comuns. Use antes de qualquer operação no aparelho.
param(
  [Parameter(Mandatory = $true)]
  [string]$ProposedCommand
)

$blocked = @(
  'erase',
  'format',
  'flashing lock',
  'oem lock',
  'flashing lock_critical',
  'oem device-info' # informational; kept allowed below
)

$alwaysBlock = @(
  '\berase\b',
  '\bformat\b',
  'flashing\s+lock',
  'oem\s+lock',
  'flash\s+preloader',
  'flash\s+lk\b',
  'flash\s+lk2\b',
  'flash\s+tee',
  'flash\s+nvram',
  'flash\s+nvdata',
  'flash\s+nvcfg',
  'flash\s+seccfg',
  'flash\s+persist',
  'flash\s+proinfo'
)

foreach ($pat in $alwaysBlock) {
  if ($ProposedCommand -match $pat) {
    Write-Error "BLOQUEADO por política de segurança: $ProposedCommand"
    exit 2
  }
}

Write-Host "OK (não corresponde a padrões destrutivos conhecidos): $ProposedCommand"
exit 0
