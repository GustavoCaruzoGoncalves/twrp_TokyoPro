# Catch MediaTek BROM/Preloader on reboot and attach to WSL for mtkclient.
$ErrorActionPreference = 'Continue'
$env:Path = [System.Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [System.Environment]::GetEnvironmentVariable('Path','User')

Write-Host 'Rebooting TECTOY from LK fastboot...'
fastboot -s EYDYTOAQAYLROBWO reboot 2>&1 | Out-Null

$deadline = (Get-Date).AddSeconds(25)
$attached = $false
while ((Get-Date) -lt $deadline) {
  $stateJson = usbipd state 2>$null | Out-String
  $list = usbipd list 2>$null | Out-String
  if ($list -match '0e8d:0003' -or $list -match '0e8d:2000') {
    Write-Host "SEEN:`n$list"
    # parse busid from matching line
    foreach ($line in ($list -split "`n")) {
      if ($line -match '^(?<bus>\d+-\d+)\s+0e8d:(0003|2000)\b') {
        $bus = $Matches['bus']
        Write-Host "Binding/attaching busid $bus"
        usbipd bind --busid $bus --force 2>&1 | Write-Host
        usbipd attach --wsl --busid $bus 2>&1 | Write-Host
        $attached = $true
        break
      }
    }
    if ($attached) { break }
  }
  Start-Sleep -Milliseconds 50
}

if (-not $attached) {
  Write-Host 'FAIL: BROM/Preloader window missed'
  usbipd list
  exit 2
}

Write-Host 'ATTACHED_OK'
usbipd list
exit 0
