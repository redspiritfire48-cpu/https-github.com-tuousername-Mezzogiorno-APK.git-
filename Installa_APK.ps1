# Script per installare APK su dispositivo Android tramite ADB
# Cerca automaticamente l'APK nella cartella bin/

Write-Host ""
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "INSTALLAZIONE APK - MEZZOGIORNO" -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host ""

# Verifica presenza adb
Write-Host "Controllo ADB..." -ForegroundColor Yellow
adb version | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERRORE: adb non trovato nel PATH." -ForegroundColor Red
    Write-Host "Installa Android Platform Tools e aggiungi adb al PATH." -ForegroundColor Yellow
    Write-Host "Download: https://developer.android.com/tools/releases/platform-tools" -ForegroundColor Cyan
    exit 1
}

# Verifica dispositivo connesso
Write-Host "Controllo dispositivo collegato..." -ForegroundColor Yellow
$deviceLines = adb devices | Select-String "\tdevice$"
if (-not $deviceLines) {
    Write-Host "Nessun dispositivo rilevato." -ForegroundColor Red
    Write-Host "Controlla:" -ForegroundColor Yellow
    Write-Host "  - Cavo USB" -ForegroundColor White
    Write-Host "  - Debug USB attivo" -ForegroundColor White
    Write-Host "  - Autorizzazione adb sul telefono" -ForegroundColor White
    exit 1
}

Write-Host "Dispositivo rilevato!" -ForegroundColor Green

# Cerca APK nella cartella bin/
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$binDir = Join-Path $scriptDir "bin"

if (-not (Test-Path $binDir)) {
    Write-Host "Cartella bin/ non trovata in: $binDir" -ForegroundColor Red
    Write-Host "Compila prima l'APK con lo script di build." -ForegroundColor Yellow
    exit 1
}

$apkFiles = Get-ChildItem -Path $binDir -Filter *.apk -File | Sort-Object LastWriteTime -Descending
if (-not $apkFiles) {
    Write-Host "Nessun file APK trovato in: $binDir" -ForegroundColor Red
    Write-Host "Compila prima l'APK con lo script di build." -ForegroundColor Yellow
    exit 1
}

# Se ci sono piu APK, permette la scelta
$apkToInstall = $null
if ($apkFiles.Count -eq 1) {
    $apkToInstall = $apkFiles[0]
    Write-Host "APK trovato: $($apkToInstall.Name)" -ForegroundColor Green
} else {
    Write-Host "Trovati piu APK. Scegli quale installare:" -ForegroundColor Yellow
    for ($i = 0; $i -lt $apkFiles.Count; $i++) {
        Write-Host "$($i + 1). $($apkFiles[$i].Name)" -ForegroundColor White
    }

    $choice = Read-Host "Seleziona numero"
    $parsedChoice = 0
    if (-not [int]::TryParse($choice, [ref]$parsedChoice)) {
        Write-Host "Scelta non valida." -ForegroundColor Red
        exit 1
    }

    $index = $parsedChoice - 1
    if ($index -lt 0 -or $index -ge $apkFiles.Count) {
        Write-Host "Scelta fuori intervallo." -ForegroundColor Red
        exit 1
    }

    $apkToInstall = $apkFiles[$index]
}

Write-Host ""
Write-Host "Installazione in corso..." -ForegroundColor Yellow
Write-Host "File: $($apkToInstall.FullName)" -ForegroundColor White

# -r: reinstalla mantenendo i dati app quando possibile
adb install -r "$($apkToInstall.FullName)"

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "Installazione completata con successo!" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "Installazione fallita." -ForegroundColor Red
    Write-Host "Suggerimento: prova a disinstallare l'app e reinstallare." -ForegroundColor Yellow
}

Write-Host ""
Write-Host "Premi Invio per uscire..."
Read-Host
