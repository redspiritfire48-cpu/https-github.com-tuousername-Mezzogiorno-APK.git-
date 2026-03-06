# Script per preparare APK da condividere con utenti Android
# Crea una copia dell'APK piu recente in una cartella di condivisione
# e genera un archivio zip pronto da inviare.

Write-Host ""
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "PREPARAZIONE APK DA CONDIVIDERE" -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host ""

$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$binDir = Join-Path $scriptDir "bin"
$shareDir = Join-Path $scriptDir "Condivisione_Android"

if (-not (Test-Path $binDir)) {
    Write-Host "Cartella bin non trovata: $binDir" -ForegroundColor Red
    Write-Host "Compila prima l'APK." -ForegroundColor Yellow
    exit 1
}

$apkFiles = Get-ChildItem -Path $binDir -Filter *.apk -File | Sort-Object LastWriteTime -Descending
if (-not $apkFiles) {
    Write-Host "Nessun APK trovato in: $binDir" -ForegroundColor Red
    Write-Host "Compila prima l'APK." -ForegroundColor Yellow
    exit 1
}

$latestApk = $apkFiles[0]
$timestamp = Get-Date -Format "yyyyMMdd_HHmm"
$sharedApkName = "Mezzogiorno_Android_$timestamp.apk"
$sharedApkPath = Join-Path $shareDir $sharedApkName
$zipPath = Join-Path $shareDir "Mezzogiorno_Android_$timestamp.zip"
$instructionsPath = Join-Path $shareDir "ISTRUZIONI_INSTALLAZIONE_ANDROID.txt"

if (-not (Test-Path $shareDir)) {
    New-Item -ItemType Directory -Path $shareDir | Out-Null
}

Copy-Item -Path $latestApk.FullName -Destination $sharedApkPath -Force

# Crea file istruzioni da inviare insieme all'APK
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

# Ricrea lo zip se esiste gia
if (Test-Path $zipPath) {
    Remove-Item $zipPath -Force
}

Compress-Archive -Path $sharedApkPath, $instructionsPath -DestinationPath $zipPath -Force

Write-Host "APK pronto per la condivisione!" -ForegroundColor Green
Write-Host ""
Write-Host "APK: $sharedApkPath" -ForegroundColor White
Write-Host "ZIP: $zipPath" -ForegroundColor White
Write-Host "Istruzioni: $instructionsPath" -ForegroundColor White
Write-Host ""

$openFolder = Read-Host "Aprire la cartella di condivisione ora? (S/N)"
if ($openFolder -eq "S") {
    Start-Process $shareDir
}

Write-Host ""
Write-Host "Premi Invio per uscire..."
Read-Host
