@echo off
title Parallel Sentiment Analysis - Web Interface
setlocal

:: ================================================================
::  RUNPROJECT.BAT - Parallel Sentiment Analysis
::  One-click launcher untuk web interface
::  Tugas Mata Kuliah Komputasi Paralel
:: ================================================================

:: ----- Deteksi Python -------------------------------------------
echo.
echo ============================================================
echo   PARALLEL SENTIMENT ANALYSIS
echo   One-Click Web Interface Launcher
echo ============================================================
echo.

where python >nul 2>&1
if %ERRORLEVEL% neq 0 goto PYTHON_NOT_FOUND
for /f "tokens=2" %%V in ('python --version 2^>^&1') do set PY_VER=%%V
echo [OK] Python %PY_VER% terdeteksi.

:: ----- Cek direktori --------------------------------------------
if not exist "requirements.txt" goto WRONG_DIR
if not exist "src\webapp.py" goto MISSING_FILE

:: ----- Virtual Environment --------------------------------------
set VENV_ACTIVE=
if not exist "venv\" (
    echo.
    echo [INFO] Membuat virtual environment...
    python -m venv venv
    if %ERRORLEVEL% neq 0 (
        echo [WARNING] Gagal membuat venv.
        goto INSTALL_DEPS
    )
    echo [OK] Virtual environment dibuat.
)
if exist "venv\Scripts\activate.bat" (
    echo [INFO] Mengaktifkan virtual environment...
    call venv\Scripts\activate.bat
    set VENV_ACTIVE=1
)

:INSTALL_DEPS
echo.
echo [1/3] Menginstall dependencies (butuh internet)...
python -m pip install --upgrade pip -q
pip install -r requirements.txt -q
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Gagal menginstall dependencies!
    goto FAILURE
)
echo [OK] Semua dependencies terinstall.

:CHECK_CORPUS
echo.
echo [2/3] Memeriksa TextBlob corpus...
python -c "from textblob import TextBlob; TextBlob('x').sentiment" >nul 2>&1
if %ERRORLEVEL% neq 0 goto DOWNLOAD_CORPUS
echo [OK] TextBlob corpus sudah tersedia.
goto CHECK_DATASET

:DOWNLOAD_CORPUS
echo [INFO] Mengunduh TextBlob corpus (hanya sekali, butuh internet)...
python -m textblob.download_corpora
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Gagal mengunduh corpus TextBlob.
    goto FAILURE
)
echo [OK] TextBlob corpus siap.

:CHECK_DATASET
echo.
echo [3/3] Memeriksa dataset...
if exist "data\reviews.csv" (
    echo [OK] Dataset sudah ada.
    goto LAUNCH
)
echo [INFO] Membuat dataset 50.000 review...
python -c "from src.dataset import generate_dataset; generate_dataset(50000)"
if %ERRORLEVEL% neq 0 (
    echo [WARNING] Gagal membuat dataset.
) else (
    echo [OK] Dataset siap.
)

:LAUNCH
echo.
echo ============================================================
echo   SEMUA SIAP!
echo   Web server akan dimulai dalam 3 detik...
echo ============================================================
echo.
echo   Buka manual: http://127.0.0.1:5000
echo   atau:        http://localhost:5000
echo.
echo   Tekan CTRL+C untuk menghentikan server
echo.
timeout /t 3 /nobreak >nul
start http://127.0.0.1:5000
python src\webapp.py
set EXIT_CODE=%ERRORLEVEL%

:END
if defined VENV_ACTIVE (
    deactivate >nul 2>&1
)
echo.
echo Server berhenti dengan kode: %EXIT_CODE%
echo.
pause
exit /b %EXIT_CODE%

:PYTHON_NOT_FOUND
echo [ERROR] Python tidak ditemukan!
echo.
echo Silakan install Python 3.9+ dari https://www.python.org/downloads/
echo PASTIKAN centang "Add Python to PATH" saat instalasi.
echo.
pause
exit /b 1

:WRONG_DIR
echo [ERROR] Jalankan file ini dari folder parallel-sentiment-analysis/
echo.
pause
exit /b 1

:MISSING_FILE
echo [ERROR] File src\webapp.py tidak ditemukan!
echo.
pause
exit /b 1

:FAILURE
if defined VENV_ACTIVE (
    deactivate >nul 2>&1
)
echo.
pause
exit /b 1
