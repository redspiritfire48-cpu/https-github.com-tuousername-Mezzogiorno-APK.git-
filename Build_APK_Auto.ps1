# Script automatico per compilare APK Android
# Esegue la build direttamente senza prompt

Write-Host ""
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "BUILD APK AUTOMATICO - MEZZOGIORNO" -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host ""

# Verifica Python
Write-Host "Controllo Python..." -ForegroundColor Yellow
python --version
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERRORE: Python non trovato!" -ForegroundColor Red
    exit 1
}

# Installa dipendenze
Write-Host ""
Write-Host "Installazione dipendenze..." -ForegroundColor Yellow
pip install --upgrade buildozer kivy Cython

Write-Host ""
Write-Host "Inizio compilazione APK..." -ForegroundColor Green
Write-Host "Questo processo richiede 10-30 minuti..." -ForegroundColor Yellow
Write-Host ""

# Esegui buildozer
buildozer -v android debug

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "====================================================" -ForegroundColor Green
    Write-Host "COMPILAZIONE COMPLETATA!" -ForegroundColor Green
    Write-Host "====================================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "L'APK si trova nella cartella: bin/" -ForegroundColor Yellow
    Write-Host ""
} else {
    Write-Host ""
    Write-Host "====================================================" -ForegroundColor Red
    Write-Host "ERRORE DURANTE LA COMPILAZIONE" -ForegroundColor Red
    Write-Host "====================================================" -ForegroundColor Red
    Write-Host ""
    Write-Host "Possibili cause:" -ForegroundColor Yellow
    Write-Host "- Android SDK/NDK non configurati" -ForegroundColor White
    Write-Host "- Java JDK non installato" -ForegroundColor White
    Write-Host "- File buildozer.spec non presente" -ForegroundColor White
    Write-Host ""
    Write-Host "ALTERNATIVA: Usa compilazione online" -ForegroundColor Cyan
    Write-Host "https://buildozer-online.herokuapp.com" -ForegroundColor Yellow
    Write-Host ""
}
