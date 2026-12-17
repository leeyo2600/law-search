@echo off
setlocal EnableExtensions
cd /d "%~dp0"
title LAWGO

set "PYTHONUTF8=1"
set "PYTHONIOENCODING=utf-8"
set "HF_HUB_DISABLE_SYMLINKS_WARNING=1"
set "HF_HOME=%~dp0runtime_cache\huggingface"
set "SENTENCE_TRANSFORMERS_HOME=%~dp0runtime_cache\sentence_transformers"
set "LAWGO_EMBEDDING_CACHE=%~dp0runtime_cache\embedding"
set "PYTHONPATH=%~dp0.dev-deps;%~dp0vendor;%PYTHONPATH%"

set "PYEXE="
if exist "%LOCALAPPDATA%\Programs\Python\Python313\python.exe" set "PYEXE=%LOCALAPPDATA%\Programs\Python\Python313\python.exe"
if not defined PYEXE if exist "%USERPROFILE%\anaconda3\python.exe" set "PYEXE=%USERPROFILE%\anaconda3\python.exe"
if not defined PYEXE if exist "%LOCALAPPDATA%\Programs\Python\Python312\python.exe" set "PYEXE=%LOCALAPPDATA%\Programs\Python\Python312\python.exe"
if not defined PYEXE for /f "delims=" %%P in ('where python 2^>nul') do if not defined PYEXE set "PYEXE=%%P"

if not defined PYEXE (
  echo ============================================================
  echo LAWGO could not find Python on this PC.
  echo This no-download build needs an existing Python 3.12 or 3.13.
  echo ============================================================
  pause
  exit /b 1
)

echo ============================================================
echo LAWGO NO-DOWNLOAD START
echo Python: %PYEXE%
echo No Python.org or PyPI download will be attempted.
echo ============================================================

"%PYEXE%" -c "import flask,waitress,requests,xlsxwriter; print('Core dependencies: OK')"
if errorlevel 1 (
  echo.
  echo Core dependency check failed.
  echo Run this command in this folder, then start again:
  echo "%PYEXE%" -m pip install -r requirements.txt
  pause
  exit /b 1
)

if not exist "config.json" if exist "config.example.json" copy /y "config.example.json" "config.json" >nul
if not exist "runtime_cache" mkdir "runtime_cache" >nul 2>nul

start "" /b powershell.exe -NoLogo -NoProfile -Command "Start-Sleep -Seconds 3; Start-Process 'http://127.0.0.1:8000'" >nul 2>nul
"%PYEXE%" web_app.py
set "RC=%ERRORLEVEL%"
if not "%RC%"=="0" (
  echo.
  echo LAWGO stopped with error code %RC%.
  pause
)
exit /b %RC%
