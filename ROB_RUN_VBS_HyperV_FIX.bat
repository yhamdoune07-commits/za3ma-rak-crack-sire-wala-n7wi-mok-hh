@echo off
setlocal
title ROB RUN - VBS / Hyper-V Fix
color 0A

:: Request Administrator privileges
net session >nul 2>&1
if not "%errorlevel%"=="0" (
    echo Requesting Administrator privileges...
    powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
    exit /b
)

echo.
echo ==============================================
echo       ROB RUN - VBS / HYPER-V FIX
echo ==============================================
echo.
echo This changes Windows security/virtualization settings.
echo It may affect Hyper-V, VMware, WSL2 and some emulators.
echo A registry backup will be saved to your Desktop.
echo.
choice /C YN /N /M "Continue? [Y/N]: "
if errorlevel 2 exit /b

set "BACKUP=%USERPROFILE%\Desktop\RobRun_VBS_Backup"
if not exist "%BACKUP%" mkdir "%BACKUP%"

echo.
echo [1/4] Backing up current registry settings...
reg export "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard" "%BACKUP%\DeviceGuard.reg" /y >nul 2>&1
reg export "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" "%BACKUP%\HVCI.reg" /y >nul 2>&1
reg export "HKLM\SOFTWARE\Policies\Microsoft\Windows\DeviceGuard" "%BACKUP%\DeviceGuardPolicy.reg" /y >nul 2>&1
bcdedit /enum all > "%BACKUP%\BCD-current.txt" 2>&1

echo [2/4] Disabling Virtualization Based Security...
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard" /v EnableVirtualizationBasedSecurity /t REG_DWORD /d 0 /f

echo [3/4] Disabling Hypervisor-Enforced Code Integrity (Memory Integrity)...
reg add "HKLM\SYSTEM\CurrentControlSet\Control\DeviceGuard\Scenarios\HypervisorEnforcedCodeIntegrity" /v Enabled /t REG_DWORD /d 0 /f

echo [4/4] Preventing the Windows hypervisor from launching...
bcdedit /set hypervisorlaunchtype off

echo.
echo ==============================================
echo Finished. Restart Windows to apply the changes.
echo Backup folder: %BACKUP%
echo ==============================================
echo.
choice /C YN /N /M "Restart now? [Y/N]: "
if errorlevel 2 (
    echo Restart later to apply the changes.
    pause
    exit /b
)
shutdown /r /t 5
