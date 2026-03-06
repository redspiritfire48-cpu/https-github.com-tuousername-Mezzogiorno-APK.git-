# Flusso completo APK: compilazione (opzionale), condivisione e installazione

Write-Host ""
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "FLUSSO COMPLETO APK - MEZZOGIORNO" -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host ""

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$binDir = Join-Path $scriptDir "bin"
$shareDir = Join-Path $scriptDir "Condivisione_Android"

function Get-LatestApk {
    param([string]$Directory)

    if (-not (Test-Path $Directory)) {
        return $null
    }

    return Get-ChildItem -Path $Directory -Filter *.apk -File |
        Sort-Object LastWriteTime -Descending |
        Select-Object -First 1
}

function Prepare-SharePackage {
    param(
        [System.IO.FileInfo]$ApkFile,
        [string]$OutputDir
    )

    if (-not (Test-Path $OutputDir)) {
        New-Item -ItemType Directory -Path $OutputDir | Out-Null
    }

    $timestamp = Get-Date -Format "yyyyMMdd_HHmm"
    $sharedApkName = "Mezzogiorno_Android_$timestamp.apk"
    $sharedApkPath = Join-Path $OutputDir $sharedApkName
    $zipPath = Join-Path $OutputDir "Mezzogiorno_Android_$timestamp.zip"
    $instructionsPath = Join-Path $OutputDir "ISTRUZIONI_INSTALLAZIONE_ANDROID.txt"

    Copy-Item -Path $ApkFile.FullName -Destination $sharedApkPath -Force

@"
ISTRUZIONI INSTALLAZIONE APK (ANDROID)

1) Copia il file APK sul telefono Android.
2) Apri il file APK dal telefono.
3) Se richiesto, abilita "Installa app sconosciute" per l'app usata (Files/Chrome/WhatsApp).
4) Conferma l'installazione.

Note:
- Se l'installazione fallisce, disinstalla prima la versione precedente e riprova.
- Usa solo APK provenienti da fonte fidata.
"@ | Set-Content -Path $instructionsPath -Encoding UTF8

    if (Test-Path $zipPath) {
        Remove-Item $zipPath -Force
    }

    Compress-Archive -Path $sharedApkPath, $instructionsPath -DestinationPath $zipPath -Force

    return @{
        SharedApkPath = $sharedApkPath
        ZipPath = $zipPath
        InstructionsPath = $instructionsPath
    }
}

# 1) Compilazione opzionale
Write-Host "FASE 1/3 - COMPILAZIONE" -ForegroundColor Yellow
$compileChoice = Read-Host "Vuoi compilare adesso l'APK? (S/N)"

if ($compileChoice -eq "S") {
    $autoBuildScript = Join-Path $scriptDir "Build_APK_Auto.ps1"
    if (-not (Test-Path $autoBuildScript)) {
        Write-Host "Script non trovato: Build_APK_Auto.ps1" -ForegroundColor Red
        exit 1
    }

    Write-Host "Avvio compilazione automatica..." -ForegroundColor Green
    & $autoBuildScript

    if ($LASTEXITCODE -ne 0) {
        Write-Host "Compilazione non completata correttamente." -ForegroundColor Red
        exit 1
    }
} else {
    Write-Host "Compilazione saltata: uso APK gia presente in bin/." -ForegroundColor DarkYellow
}

$latestApk = Get-LatestApk -Directory $binDir
if (-not $latestApk) {
    Write-Host "Nessun APK disponibile in: $binDir" -ForegroundColor Red
    Write-Host "Esegui prima una compilazione e riprova." -ForegroundColor Yellow
    exit 1
}

Write-Host "APK selezionato: $($latestApk.Name)" -ForegroundColor Green
Write-Host ""

# 2) Preparazione pacchetto condivisibile
Write-Host "FASE 2/3 - PACCHETTO CONDIVISIBILE" -ForegroundColor Yellow
$shareResult = Prepare-SharePackage -ApkFile $latestApk -OutputDir $shareDir
Write-Host "Pacchetto creato con successo." -ForegroundColor Green
Write-Host "APK condivisibile: $($shareResult.SharedApkPath)" -ForegroundColor White
Write-Host "ZIP da inviare: $($shareResult.ZipPath)" -ForegroundColor White
Write-Host "Istruzioni: $($shareResult.InstructionsPath)" -ForegroundColor White
Write-Host ""

# 3) Installazione su telefono (opzionale)
Write-Host "FASE 3/3 - INSTALLAZIONE SU TELEFONO" -ForegroundColor Yellow
$installChoice = Read-Host "Vuoi installare ora sul telefono Android collegato? (S/N)"

if ($installChoice -eq "S") {
    adb version | Out-Null
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ADB non trovato nel PATH." -ForegroundColor Red
        Write-Host "Installa Android Platform Tools e riprova." -ForegroundColor Yellow
        exit 1
    }

    $deviceLines = adb devices | Select-String "\tdevice$"
    if (-not $deviceLines) {
        Write-Host "Nessun dispositivo Android rilevato." -ForegroundColor Red
        Write-Host "Collega il telefono, abilita Debug USB e riprova." -ForegroundColor Yellow
        exit 1
    }

    Write-Host "Installazione in corso..." -ForegroundColor Green
    adb install -r "$($latestApk.FullName)"

    if ($LASTEXITCODE -eq 0) {
        Write-Host "Installazione completata con successo." -ForegroundColor Green
    } else {
        Write-Host "Installazione fallita." -ForegroundColor Red
        Write-Host "Prova a disinstallare la versione precedente e ripetere." -ForegroundColor Yellow
        exit 1
    }
} else {
    Write-Host "Installazione saltata." -ForegroundColor DarkYellow
}

$openShareDir = Read-Host "Vuoi aprire la cartella Condivisione_Android? (S/N)"
if ($openShareDir -eq "S") {
    Start-Process $shareDir
}

Write-Host ""
Write-Host "Flusso completo terminato." -ForegroundColor Cyan
Write-Host "Premi Invio per uscire..."
Read-Host
