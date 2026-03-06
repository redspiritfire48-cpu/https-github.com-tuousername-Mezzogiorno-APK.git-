# Script per compilare APK Android da Python
# Richiede: Python 3.10+, Buildozer, Kivy

Write-Host ""
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "COMPILAZIONE APK - MEZZOGIORNO" -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Suggerimento: dopo la build usa Condividi_APK_Android.ps1 per creare il pacchetto da inviare" -ForegroundColor DarkCyan
Write-Host ""

# Verifica Python
Write-Host "Controllo Python..." -ForegroundColor Yellow
python --version
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERRORE: Python non trovato!" -ForegroundColor Red
    Write-Host "Scarica Python da https://www.python.org" -ForegroundColor Yellow
    exit 1
}

# Installa dipendenze
Write-Host ""
Write-Host "Installazione dipendenze..." -ForegroundColor Yellow
Write-Host "  - buildozer..." -ForegroundColor Yellow
pip install --upgrade buildozer

Write-Host "  - Kivy..." -ForegroundColor Yellow
pip install --upgrade kivy

Write-Host "  - Cython..." -ForegroundColor Yellow
pip install --upgrade Cython

Write-Host ""
Write-Host "Dipendenze installate!" -ForegroundColor Green

# Notifica importante
Write-Host ""
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "ATTENZIONE IMPORTANTE" -ForegroundColor Yellow
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "La compilazione APK su Windows ha limitazioni." -ForegroundColor Yellow
Write-Host ""
Write-Host "OPZIONI CONSIGLIATE:" -ForegroundColor Cyan
Write-Host ""
Write-Host "1. COMPILAZIONE ONLINE (piu semplice)" -ForegroundColor Green
Write-Host "   Usa Kivy Buildozer Cloud:" -ForegroundColor White
Write-Host "   https://buildozer-online.herokuapp.com" -ForegroundColor Cyan
Write-Host ""
Write-Host "   Oppure:" -ForegroundColor White
Write-Host "   https://kivy.org/doc/stable/guide/android.html" -ForegroundColor Cyan
Write-Host ""
Write-Host "2. CON LINUX/DOCKER (consigliato)" -ForegroundColor Green
Write-Host "   Installa Ubuntu WSL2 e compila da linea di comando" -ForegroundColor White
Write-Host ""
Write-Host "3. SU UBUNTU/LINUX DIRETTAMENTE" -ForegroundColor Green
Write-Host "   buildozer -u linux android debug" -ForegroundColor White
Write-Host ""
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host ""

# Opzione di compilazione
Write-Host "Cosa vuoi fare?" -ForegroundColor Yellow
Write-Host "1. Compilare APK (richiede setup completo)" -ForegroundColor White
Write-Host "2. Ottenere istruzioni compilazione online" -ForegroundColor White
Write-Host "3. Esci" -ForegroundColor White
$choice = Read-Host "Scegli (1-3)"

switch ($choice) {
    "1" {
        Write-Host ""
        Write-Host "Nota: La compilazione potrebbe richiedere 10-30 minuti" -ForegroundColor Yellow
        Write-Host "e necessita di Android SDK + NDK..." -ForegroundColor Yellow
        Write-Host ""
        Write-Host "Per continuare, hai bisogno di:" -ForegroundColor Cyan
        Write-Host "  - Java JDK 8 o superiore" -ForegroundColor White
        Write-Host "  - Android SDK" -ForegroundColor White
        Write-Host "  - Android NDK v25b" -ForegroundColor White
        Write-Host ""
        $continua = Read-Host "Vuoi continuare? (S/N)"
        if ($continua -ne "S") {
            Write-Host "Annullato" -ForegroundColor Yellow
            exit 0
        }
        
        Write-Host ""
        Write-Host "Inizio compilazione..." -ForegroundColor Green
        buildozer -u android debug
        
        Write-Host ""
        Write-Host "Compilazione terminata!" -ForegroundColor Green
        Write-Host "Cerca l'APK in: bin/" -ForegroundColor Yellow
    }
    
    "2" {
        Write-Host ""
        Write-Host "====================================================" -ForegroundColor Cyan
        Write-Host "COMPILAZIONE APK ONLINE (CONSIGLIATO)" -ForegroundColor Green
        Write-Host "====================================================" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "METODO 1: Buildozer Online (piu semplice)" -ForegroundColor Cyan
        Write-Host "URL: https://buildozer-online.herokuapp.com" -ForegroundColor Yellow
        Write-Host ""
        Write-Host "PASSI:" -ForegroundColor White
        Write-Host "1. Apri il link sopra nel browser" -ForegroundColor White
        Write-Host "2. Carica i file:" -ForegroundColor White
        Write-Host "   - main_kivy.py" -ForegroundColor Yellow
        Write-Host "   - buildozer.spec" -ForegroundColor Yellow
        Write-Host "3. Clicca BUILD" -ForegroundColor White
        Write-Host "4. Scarica l'APK generato" -ForegroundColor White
        Write-Host ""
        Write-Host "METODO 2: GitHub Actions (gratuito, illimitato)" -ForegroundColor Cyan
        Write-Host ""
        Write-Host "1. Crea repo GitHub" -ForegroundColor White
        Write-Host "2. Carica files Python/buildozer.spec" -ForegroundColor White
        Write-Host "3. Usa GitHub Actions + Buildozer" -ForegroundColor White
        Write-Host "4. Scarica APK dagli artifact" -ForegroundColor White
        Write-Host ""
        Write-Host "====================================================" -ForegroundColor Cyan
        Write-Host ""
        
        $apri = Read-Host "Vuoi aprire il sito di compilazione online? (S/N)"
        if ($apri -eq "S") {
            Start-Process "https://buildozer-online.herokuapp.com"
        }
    }
    
    "3" {
        Write-Host "Uscita" -ForegroundColor Yellow
        exit 0
    }
    
    default {
        Write-Host "Scelta non valida" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""
Write-Host "Premi un tasto per uscire..."
Read-Host
