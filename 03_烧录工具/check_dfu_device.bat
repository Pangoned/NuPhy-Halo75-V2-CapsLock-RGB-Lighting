@echo off
REM Check whether Windows sees the STM32 DFU bootloader (VID_0483 PID_DF11).
REM Run this AFTER you hold ESC and plug in the USB cable (wired mode).
echo.
echo === STM32 DFU device check (0483:DF11) ===
echo.
powershell -NoProfile -ExecutionPolicy Bypass -Command "$d = Get-PnpDevice -PresentOnly | Where-Object { $_.InstanceId -match 'VID_0483&PID_DF11' -or $_.FriendlyName -match 'STM32|DFU|BOOTLOADER' }; if ($d) { $d | Format-List FriendlyName,InstanceId,Status,Class } else { Write-Host 'NOT FOUND - check: wired mode, data USB cable, hold ESC while plugging in, WinUSB driver via Zadig.' }"
echo.
echo If Status is not OK / has a yellow mark in Device Manager,
echo use QMK Toolbox: Tools - Install Drivers, or Zadig: select
echo "STM32 BOOTLOADER" and install WinUSB.
echo.
pause
