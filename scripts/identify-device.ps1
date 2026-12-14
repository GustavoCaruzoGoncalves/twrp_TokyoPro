# Identifica TokyoPro em adb/fastboot sem operações destrutivas.
$ErrorActionPreference = 'Continue'
Write-Host '=== fastboot devices ==='
fastboot devices -l 2>&1
Write-Host '=== adb devices ==='
adb devices -l 2>&1
$fbList = (fastboot devices 2>&1 | Out-String)
if ($fbList -match 'fastboot') {
  Write-Host '=== key vars (fastboot) ==='
  foreach ($v in @('product','serialno','unlocked','is-userspace','secure','slot-count','current-slot','max-download-size')) {
    fastboot getvar $v 2>&1 | Select-String -Pattern $v
  }
} else {
  Write-Host '=== key vars (fastboot) === (nenhum device fastboot — pulado)'
}
Write-Host '=== USB Android/MTK ==='
Get-PnpDevice -PresentOnly |
  Where-Object { $_.FriendlyName -match 'Android|ADB|Bootloader|Fastboot|PreLoader|VCOM|MediaTek USB' -or $_.InstanceId -match 'VID_18D1|VID_0E8D' } |
  Select-Object Status, FriendlyName, InstanceId |
  Format-Table -AutoSize -Wrap
