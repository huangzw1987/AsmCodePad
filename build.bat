@echo off
setlocal EnableDelayedExpansion

echo ========================================================
echo   AsmCodePad v42 (Fix Text Select vs TOC Scrollbar + Exact Mid-Table Rowspan)
echo ========================================================

where ml64.exe >nul 2>nul
if %errorlevel% neq 0 (
    set "VSWHERE=%ProgramFiles(x86)%\Microsoft Visual Studio\Installer\vswhere.exe"
    if exist "!VSWHERE!" (
        for /f "usebackq tokens=*" %%i in (`"!VSWHERE!" -latest -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath`) do (
            set "VS_PATH=%%i"
        )
    )
    if not defined VS_PATH (
        for %%d in (C D E F) do (
            if exist "%%d:\Visual Studio 2022\VC\Auxiliary\Build\vcvars64.bat" set "VS_PATH=%%d:\Visual Studio 2022"
            if exist "%%d:\Program Files\Microsoft Visual Studio\2022\Community\VC\Auxiliary\Build\vcvars64.bat" set "VS_PATH=%%d:\Program Files\Microsoft Visual Studio\2022\Community"
            if exist "%%d:\Program Files\Microsoft Visual Studio\2022\Professional\VC\Auxiliary\Build\vcvars64.bat" set "VS_PATH=%%d:\Program Files\Microsoft Visual Studio\2022\Professional"
            if exist "%%d:\Program Files\Microsoft Visual Studio\2022\Enterprise\VC\Auxiliary\Build\vcvars64.bat" set "VS_PATH=%%d:\Program Files\Microsoft Visual Studio\2022\Enterprise"
        )
    )
    if defined VS_PATH (
        echo [INFO] Loading x64 toolchain from !VS_PATH!
        call "!VS_PATH!\VC\Auxiliary\Build\vcvars64.bat" >nul
    ) else (
        echo [ERROR] Visual Studio 2022 x64 C++ Build Tools not found.
        pause
        exit /b 1
    )
)

if not exist obj mkdir obj
if not exist bin mkdir bin
del /q obj\*.obj obj\*.res >nul 2>nul

echo [1/7] Compiling resources (resource.rc)...
rc.exe /nologo /fo obj\resource.res resource.rc
if %errorlevel% neq 0 goto :build_fail

echo [2/7] Assembling src\regex_engine.asm...
ml64.exe /nologo /c /W3 /I include /Fo obj\regex_engine.obj src\regex_engine.asm
if %errorlevel% neq 0 goto :build_fail

echo [3/7] Assembling src\formatter.asm...
ml64.exe /nologo /c /W3 /I include /Fo obj\formatter.obj src\formatter.asm
if %errorlevel% neq 0 goto :build_fail

echo [4/7] Assembling src\syntax_hl.asm...
ml64.exe /nologo /c /W3 /I include /Fo obj\syntax_hl.obj src\syntax_hl.asm
if %errorlevel% neq 0 goto :build_fail

echo [5/7] Assembling src\md_preview.asm...
ml64.exe /nologo /c /W3 /I include /Fo obj\md_preview.obj src\md_preview.asm
if %errorlevel% neq 0 goto :build_fail

echo [6/7] Assembling src\file_assoc.asm...
ml64.exe /nologo /c /W3 /I include /Fo obj\file_assoc.obj src\file_assoc.asm
if %errorlevel% neq 0 goto :build_fail

echo [7/7] Assembling src\main.asm and linking...
ml64.exe /nologo /c /W3 /I include /Fo obj\main.obj src\main.asm
if %errorlevel% neq 0 goto :build_fail

link.exe /nologo /SUBSYSTEM:WINDOWS,6.01 /ENTRY:WinMainCRTStartup /MACHINE:X64 /OPT:REF /OPT:ICF /OUT:bin\AsmCodePad.exe ^
    obj\main.obj obj\syntax_hl.obj obj\formatter.obj obj\regex_engine.obj obj\md_preview.obj obj\file_assoc.obj obj\resource.res ^
    kernel32.lib user32.lib gdi32.lib comdlg32.lib shell32.lib imm32.lib advapi32.lib
if %errorlevel% neq 0 goto :build_fail

echo.
echo [SUCCESS] Build complete: bin\AsmCodePad.exe
echo.
pause
exit /b 0

:build_fail
echo.
echo [FAILED] Build encountered an error. Check the messages above.
pause
exit /b 1
