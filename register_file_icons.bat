@echo off
setlocal EnableDelayedExpansion

echo ============================================================
echo   AsmCodePad - Register Multi-Type Source Icons (No Admin Needed)
echo ============================================================

set "EXE_PATH=%~dp0bin\AsmCodePad.exe"
if not exist "!EXE_PATH!" (
    echo [ERROR] bin\AsmCodePad.exe not found! Please run build.bat first.
    pause
    exit /b 1
)

echo [1/3] Registering per-type ProgIDs (TXT=1, JSON=2, XML=3, CS=4, SQL=5, WEB=6)...
reg add "HKCU\Software\Classes\AsmCodePad.TXT\DefaultIcon" /ve /d "\"!EXE_PATH!\",1" /f >nul
reg add "HKCU\Software\Classes\AsmCodePad.TXT\shell\open\command" /ve /d "\"!EXE_PATH!\" \"%%1\"" /f >nul

reg add "HKCU\Software\Classes\AsmCodePad.JSON\DefaultIcon" /ve /d "\"!EXE_PATH!\",2" /f >nul
reg add "HKCU\Software\Classes\AsmCodePad.JSON\shell\open\command" /ve /d "\"!EXE_PATH!\" \"%%1\"" /f >nul

reg add "HKCU\Software\Classes\AsmCodePad.XML\DefaultIcon" /ve /d "\"!EXE_PATH!\",3" /f >nul
reg add "HKCU\Software\Classes\AsmCodePad.XML\shell\open\command" /ve /d "\"!EXE_PATH!\" \"%%1\"" /f >nul

reg add "HKCU\Software\Classes\AsmCodePad.CS\DefaultIcon" /ve /d "\"!EXE_PATH!\",4" /f >nul
reg add "HKCU\Software\Classes\AsmCodePad.CS\shell\open\command" /ve /d "\"!EXE_PATH!\" \"%%1\"" /f >nul

reg add "HKCU\Software\Classes\AsmCodePad.SQL\DefaultIcon" /ve /d "\"!EXE_PATH!\",5" /f >nul
reg add "HKCU\Software\Classes\AsmCodePad.SQL\shell\open\command" /ve /d "\"!EXE_PATH!\" \"%%1\"" /f >nul

reg add "HKCU\Software\Classes\AsmCodePad.WEB\DefaultIcon" /ve /d "\"!EXE_PATH!\",6" /f >nul
reg add "HKCU\Software\Classes\AsmCodePad.WEB\shell\open\command" /ve /d "\"!EXE_PATH!\" \"%%1\"" /f >nul

echo [2/3] Binding extensions in HKCU...
reg add "HKCU\Software\AsmCodePad\Capabilities" /v "ApplicationName" /d "AsmCodePad" /f >nul
reg add "HKCU\Software\AsmCodePad\Capabilities" /v "ApplicationDescription" /d "MASM64 Fast Source Viewer and Notepad" /f >nul
reg add "HKCU\Software\RegisteredApplications" /v "AsmCodePad" /d "Software\AsmCodePad\Capabilities" /f >nul

for %%e in (.txt .log .md .ini .conf) do (
    reg add "HKCU\Software\AsmCodePad\Capabilities\FileAssociations" /v "%%e" /d "AsmCodePad.TXT" /f >nul
    reg add "HKCU\Software\Classes\%%e\OpenWithProgids" /v "AsmCodePad.TXT" /t REG_NONE /f >nul
    reg add "HKCU\Software\Classes\%%e" /ve /d "AsmCodePad.TXT" /f >nul
)
for %%e in (.json .jsonc) do (
    reg add "HKCU\Software\AsmCodePad\Capabilities\FileAssociations" /v "%%e" /d "AsmCodePad.JSON" /f >nul
    reg add "HKCU\Software\Classes\%%e\OpenWithProgids" /v "AsmCodePad.JSON" /t REG_NONE /f >nul
    reg add "HKCU\Software\Classes\%%e" /ve /d "AsmCodePad.JSON" /f >nul
)
for %%e in (.xml .xaml .csproj .config .props .targets .svg .resx) do (
    reg add "HKCU\Software\AsmCodePad\Capabilities\FileAssociations" /v "%%e" /d "AsmCodePad.XML" /f >nul
    reg add "HKCU\Software\Classes\%%e\OpenWithProgids" /v "AsmCodePad.XML" /t REG_NONE /f >nul
    reg add "HKCU\Software\Classes\%%e" /ve /d "AsmCodePad.XML" /f >nul
)
for %%e in (.cs .py .pyw .java .c .h .cpp .cc .cxx .hpp .hh .hxx .rs) do (
    reg add "HKCU\Software\AsmCodePad\Capabilities\FileAssociations" /v "%%e" /d "AsmCodePad.CS" /f >nul
    reg add "HKCU\Software\Classes\%%e\OpenWithProgids" /v "AsmCodePad.CS" /t REG_NONE /f >nul
    reg add "HKCU\Software\Classes\%%e" /ve /d "AsmCodePad.CS" /f >nul
)
for %%e in (.sql) do (
    reg add "HKCU\Software\AsmCodePad\Capabilities\FileAssociations" /v "%%e" /d "AsmCodePad.SQL" /f >nul
    reg add "HKCU\Software\Classes\%%e\OpenWithProgids" /v "AsmCodePad.SQL" /t REG_NONE /f >nul
    reg add "HKCU\Software\Classes\%%e" /ve /d "AsmCodePad.SQL" /f >nul
)
for %%e in (.html .htm .vue .razor .cshtml .js .ts .jsx .tsx .css .scss .less) do (
    reg add "HKCU\Software\AsmCodePad\Capabilities\FileAssociations" /v "%%e" /d "AsmCodePad.WEB" /f >nul
    reg add "HKCU\Software\Classes\%%e\OpenWithProgids" /v "AsmCodePad.WEB" /t REG_NONE /f >nul
    reg add "HKCU\Software\Classes\%%e" /ve /d "AsmCodePad.WEB" /f >nul
)

echo [3/3] Refreshing Windows Explorer icon cache...
powershell -NoProfile -Command "Add-Type -MemberDefinition '[DllImport(\"shell32.dll\")] public static extern void SHChangeNotify(int wEventId, int uFlags, IntPtr dwItem1, IntPtr dwItem2);' -Name Sh -Namespace W32; [W32.Sh]::SHChangeNotify(0x08000000, 0, [IntPtr]::Zero, [IntPtr]::Zero)" >nul 2>nul
ie4uinit.exe -show >nul 2>nul

echo.
echo [SUCCESS] Multi-type icons registered for .txt, .json, .xml, .cs, .sql, .html/.vue!
pause
exit /b 0
