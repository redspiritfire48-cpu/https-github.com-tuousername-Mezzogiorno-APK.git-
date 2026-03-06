@echo off
REM ============================================================
REM COMPILAZIONE APK - MEZZOGIORNO
REM ============================================================

setlocal enabledelayedexpansion

cls
echo.
echo ============================================================
echo COMPILAZIONE APK ANDROID - MEZZOGIORNO
echo ============================================================
echo.

echo OPZIONI DI COMPILAZIONE:
echo.
echo 1. Compilare APK localmente (richiede Android SDK + NDK)
echo 2. Compilare online via Buildozer Cloud (consigliato)
echo 3. Mostra istruzioni GitHub Actions
echo 4. Esci
echo.

set /p choice="Scegli opzione (1-4): "

if "%choice%"=="1" (
    echo.
    echo Installed required packages...
    python -m pip install --upgrade buildozer cython kivy
    echo.
    echo Starting compilation...
    echo This may take 10-30 minutes...
    echo.
    buildozer -u android debug
    echo.
    echo APK generato in: bin\
    echo.
)

if "%choice%"=="2" (
    cls
    echo.
    echo ============================================================
    echo COMPILAZIONE ONLINE - BUILDOZER CLOUD
    echo ============================================================
    echo.
    echo METODO PIU SEMPLICE: Non richiede Android SDK/NDK!
    echo.
    echo PASSI:
    echo 1. Apri nel browser: https://buildozer-online.herokuapp.com
    echo 2. Carica questi file:
    echo    - main_kivy.py
    echo    - buildozer.spec
    echo 3. Clicca BUILD
    echo 4. Scarica l'APK quando finisce
    echo.
    echo ============================================================
    echo.
    
    set /p apri="Vuoi aprire il sito ora? (S/N): "
    if "%apri%"=="S" (
        start https://buildozer-online.herokuapp.com
    )
)

if "%choice%"=="3" (
    cls
    echo.
    echo ============================================================
    echo COMPILAZIONE CON GITHUB ACTIONS
    echo ============================================================
    echo.
    echo METODO CONSIGLIATO PER PRODUZIONE!
    echo Compilazione gratuita, illimitata, automatica
    echo.
    echo PASSI:
    echo 1. Crea un account GitHub (gratuito)
    echo 2. Crea un nuovo repository
    echo 3. Carica questi file:
    echo    - main_kivy.py
    echo    - buildozer.spec
    echo    - .github/workflows/build.yml (il file di compilazione)
    echo 4. Ogni push triggera la compilazione automatica
    echo 5. Scarica l'APK dalla sezione "Actions"
    echo.
    echo VANTAGGI:
    echo   - Compilazione automatica ogni volta che fai push
    echo   - Nessun setup locale richiesto
    echo   - Sempre aggiornato online
    echo   - Per condividere basta condividere il link GitHub
    echo.
    echo ============================================================
    echo.
    
    set /p github="Vuoi il link per creare repositorio GitHub? (S/N): "
    if "%github%"=="S" (
        start https://github.com/new
    )
)

if "%choice%"=="4" (
    exit /b
)

echo.
pause
