# Menu principale per compilare APK Android

Write-Host ""
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "     COMPILAZIONE APK - MEZZOGIORNO APP             " -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "IMPORTANTE: Buildozer NON funziona su Windows" -ForegroundColor Yellow
Write-Host "Scegli uno dei metodi alternativi qui sotto" -ForegroundColor Yellow
Write-Host ""
Write-Host "----------------------------------------------------" -ForegroundColor DarkGray
Write-Host ""

Write-Host "1. " -ForegroundColor Cyan -NoNewline
Write-Host "GITHUB ACTIONS " -ForegroundColor White -NoNewline
Write-Host "(CONSIGLIATO)" -ForegroundColor Green
Write-Host "   - Build automatico e gratuito nel cloud" -ForegroundColor Gray
Write-Host "   - Richiede: Account GitHub" -ForegroundColor Gray
Write-Host ""

Write-Host "2. " -ForegroundColor Cyan -NoNewline
Write-Host "WSL2 (LINUX SU WINDOWS)" -ForegroundColor White
Write-Host "   - Compila localmente usando Ubuntu" -ForegroundColor Gray
Write-Host "   - Richiede: WSL2 installato (10-30 minuti)" -ForegroundColor Gray
Write-Host ""

Write-Host "3. " -ForegroundColor Cyan -NoNewline
Write-Host "BUILD ONLINE" -ForegroundColor White
Write-Host "   - Usa servizi web per compilare" -ForegroundColor Gray
Write-Host "   - Carica file e scarica APK" -ForegroundColor Gray
Write-Host ""

Write-Host "4. " -ForegroundColor Cyan -NoNewline
Write-Host "ISTRUZIONI DETTAGLIATE" -ForegroundColor White
Write-Host "   - Leggi il manuale completo" -ForegroundColor Gray
Write-Host ""

Write-Host "5. " -ForegroundColor Cyan -NoNewline
Write-Host "INSTALLA APK SU TELEFONO" -ForegroundColor White
Write-Host "   - Usa ADB per installare da cartella bin" -ForegroundColor Gray
Write-Host ""

Write-Host "6. " -ForegroundColor Cyan -NoNewline
Write-Host "PREPARA FILE DA CONDIVIDERE" -ForegroundColor White
Write-Host "   - Crea APK rinominato + ZIP + istruzioni" -ForegroundColor Gray
Write-Host ""

Write-Host "7. " -ForegroundColor Cyan -NoNewline
Write-Host "FLUSSO COMPLETO" -ForegroundColor White
Write-Host "   - Compila (opzionale) + Condividi + Installa" -ForegroundColor Gray
Write-Host ""

Write-Host "0. " -ForegroundColor DarkGray -NoNewline
Write-Host "Esci" -ForegroundColor DarkGray
Write-Host ""

Write-Host "----------------------------------------------------" -ForegroundColor DarkGray
Write-Host ""

$scelta = Read-Host "Scegli un'opzione (0-7)"

switch ($scelta) {
    "1" {
        Write-Host ""
        Write-Host "Avvio GitHub Actions..." -ForegroundColor Green
        & "$PSScriptRoot\Pubblica_GitHub.ps1"
    }
    
    "2" {
        Write-Host ""
        Write-Host "Avvio build con WSL2..." -ForegroundColor Green
        & "$PSScriptRoot\Build_WSL2.ps1"
    }
    
    "3" {
        Write-Host ""
        Write-Host "═══════════════════════════════════════════════════" -ForegroundColor Cyan
        Write-Host "BUILD ONLINE" -ForegroundColor Cyan
        Write-Host "═══════════════════════════════════════════════════" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "OPZIONE A: Buildozer Online" -ForegroundColor Yellow
        Write-Host "URL: https://buildozer-online.herokuapp.com" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "Passi:" -ForegroundColor White
        Write-Host "1. Apri il link" -ForegroundColor Gray
        Write-Host "2. Carica main_kivy.py e buildozer.spec" -ForegroundColor Gray
        Write-Host "3. Clicca BUILD" -ForegroundColor Gray
        Write-Host "4. Scarica APK" -ForegroundColor Gray
        Write-Host ""
        Write-Host "OPZIONE B: Replit" -ForegroundColor Yellow
        Write-Host "URL: https://replit.com" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "Passi:" -ForegroundColor White
        Write-Host "1. Crea nuovo Repl (Python)" -ForegroundColor Gray
        Write-Host "2. Carica i file" -ForegroundColor Gray
        Write-Host "3. Installa buildozer" -ForegroundColor Gray
        Write-Host "4. Esegui: buildozer android debug" -ForegroundColor Gray
        Write-Host ""
        
        $apri = Read-Host "Vuoi aprire Buildozer Online? (S/N)"
        if ($apri -eq "S") {
            Start-Process "https://buildozer-online.herokuapp.com"
        }
    }
    
    "4" {
        Write-Host ""
        Write-Host "Apertura istruzioni..." -ForegroundColor Green
        $istruzioni = Join-Path $PSScriptRoot "ISTRUZIONI_BUILD.md"
        if (Test-Path $istruzioni) {
            Start-Process $istruzioni
        } else {
            Write-Host "File istruzioni non trovato!" -ForegroundColor Red
        }
    }

    "5" {
        Write-Host ""
        Write-Host "Avvio installazione APK su telefono..." -ForegroundColor Green
        $installaScript = Join-Path $PSScriptRoot "Installa_APK.ps1"
        if (Test-Path $installaScript) {
            & $installaScript
        } else {
            Write-Host "Script non trovato: Installa_APK.ps1" -ForegroundColor Red
        }
    }

    "6" {
        Write-Host ""
        Write-Host "Avvio preparazione file da condividere..." -ForegroundColor Green
        $condividiScript = Join-Path $PSScriptRoot "Condividi_APK_Android.ps1"
        if (Test-Path $condividiScript) {
            & $condividiScript
        } else {
            Write-Host "Script non trovato: Condividi_APK_Android.ps1" -ForegroundColor Red
        }
    }

    "7" {
        Write-Host ""
        Write-Host "Avvio flusso completo..." -ForegroundColor Green
        $flussoScript = Join-Path $PSScriptRoot "Flusso_Completo_APK.ps1"
        if (Test-Path $flussoScript) {
            & $flussoScript
        } else {
            Write-Host "Script non trovato: Flusso_Completo_APK.ps1" -ForegroundColor Red
        }
    }
    
    "0" {
        Write-Host ""
        Write-Host "Uscita" -ForegroundColor Gray
        exit 0
    }
    
    default {
        Write-Host ""
        Write-Host "Opzione non valida!" -ForegroundColor Red
        Start-Sleep -Seconds 2
        & $PSCommandPath
    }
}
