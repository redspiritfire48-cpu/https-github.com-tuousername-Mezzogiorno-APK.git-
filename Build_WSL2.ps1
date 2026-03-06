# Script per compilare APK usando WSL2 (Windows Subsystem for Linux)

Write-Host ""
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "COMPILA APK CON WSL2" -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host ""

# Verifica WSL
Write-Host "Controllo WSL..." -ForegroundColor Yellow
$wslCheck = wsl --status 2>&1

if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "WSL non è installato!" -ForegroundColor Red
    Write-Host ""
    Write-Host "Per installare WSL2:" -ForegroundColor Cyan
    Write-Host "1. Apri PowerShell come Amministratore" -ForegroundColor White
    Write-Host "2. Esegui: wsl --install Ubuntu" -ForegroundColor Yellow
    Write-Host "3. Riavvia il PC" -ForegroundColor White
    Write-Host "4. Configura username e password Linux" -ForegroundColor White
    Write-Host ""
    
    $installa = Read-Host "Vuoi installare WSL2 ora? (S/N - richiede diritti amministrativi)"
    if ($installa -eq "S") {
        Write-Host ""
        Write-Host "Installazione WSL2..." -ForegroundColor Yellow
        Start-Process powershell -Verb RunAs -ArgumentList "wsl --install Ubuntu"
        Write-Host ""
        Write-Host "DOPO il riavvio, rilancia questo script" -ForegroundColor Cyan
    }
    exit 0
}

Write-Host "WSL trovato!" -ForegroundColor Green
Write-Host ""

# Verifica distribuzione Linux installata
$wslDistros = wsl --list --quiet 2>$null | Where-Object { $_.Trim() -ne "" }
if (-not $wslDistros) {
    Write-Host "Nessuna distribuzione WSL installata." -ForegroundColor Red
    Write-Host "Installa Ubuntu con: wsl --install Ubuntu" -ForegroundColor Yellow
    Write-Host "Poi riavvia e rilancia questo script." -ForegroundColor Yellow
    exit 1
}

# Percorso Windows → Linux
$windowsPath = $PSScriptRoot
$driveLetter = $windowsPath.Substring(0,1).ToLower()
$pathWithoutDrive = $windowsPath.Substring(2) -replace '\\', '/'
$linuxPath = "/mnt/$driveLetter$pathWithoutDrive"

Write-Host "Percorso progetto:" -ForegroundColor Yellow
Write-Host "  Windows: $windowsPath" -ForegroundColor Gray
Write-Host "  Linux:   $linuxPath" -ForegroundColor Gray
Write-Host ""

# Script di build per WSL
$buildScript = @"
#!/bin/bash
set -e

echo ""
echo "===================================================="
echo "SETUP AMBIENTE BUILDOZER"
echo "===================================================="
echo ""

# Aggiorna sistema
echo "Aggiornamento pacchetti..."
sudo apt-get update -qq

# Installa dipendenze
echo "Installazione dipendenze..."
sudo apt-get install -y -qq \
    python3-pip git zip unzip openjdk-17-jdk wget \
    libsdl2-dev libsdl2-image-dev libsdl2-mixer-dev \
    libsdl2-ttf-dev libportmidi-dev libswscale-dev \
    libavformat-dev libavcodec-dev zlib1g-dev \
    libgstreamer1.0 gstreamer1.0-plugins-base \
    gstreamer1.0-plugins-good autoconf libtool pkg-config

# Installa buildozer
echo "Installazione Buildozer..."
pip3 install --upgrade pip
pip3 install --upgrade buildozer cython==0.29.33 kivy==2.3.0

echo ""
echo "===================================================="
echo "COMPILAZIONE APK"
echo "===================================================="
echo ""

# Vai alla directory del progetto
cd "$linuxPath"

# Pulisci build precedenti (opzionale)
# buildozer android clean

# Compila APK
echo "Inizio compilazione (questo richiederà 10-30 minuti)..."
buildozer -v android debug

if [ \$? -eq 0 ]; then
    echo ""
    echo "===================================================="
    echo "COMPILAZIONE COMPLETATA!"
    echo "===================================================="
    echo ""
    echo "L'APK si trova in: bin/"
    ls -lh bin/*.apk
    echo ""
else
    echo ""
    echo "===================================================="
    echo "ERRORE NELLA COMPILAZIONE"
    echo "===================================================="
    echo ""
    exit 1
fi
"@

# Salva script temporaneo
$tempScript = Join-Path $env:TEMP "build_apk.sh"
$buildScript | Out-File -FilePath $tempScript -Encoding UTF8 -NoNewline
$tempScriptLinux = "/mnt/$($tempScript.Substring(0,1).ToLower())$($tempScript.Substring(2) -replace '\\', '/')"

Write-Host "Avvio compilazione in WSL..." -ForegroundColor Green
Write-Host "ATTENZIONE: Questo processo richiede 10-30 minuti" -ForegroundColor Yellow
Write-Host ""

# Esegui in WSL
wsl bash $tempScriptLinux

# Pulisci
Remove-Item $tempScript -Force

Write-Host ""
Write-Host "Processo completato!" -ForegroundColor Green
Write-Host ""
Read-Host "Premi Invio per uscire"
