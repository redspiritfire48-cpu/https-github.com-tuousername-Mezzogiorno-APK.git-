# Script per pubblicare su GitHub e avviare la build APK

Write-Host ""
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host "PUBBLICA SU GITHUB E COMPILA APK" -ForegroundColor Cyan
Write-Host "====================================================" -ForegroundColor Cyan
Write-Host ""

# Verifica Git
if (!(Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Host "ERRORE: Git non trovato!" -ForegroundColor Red
    Write-Host "Scarica Git da: https://git-scm.com/download/win" -ForegroundColor Yellow
    Write-Host ""
    $apri = Read-Host "Vuoi aprire il sito di download? (S/N)"
    if ($apri -eq "S") {
        Start-Process "https://git-scm.com/download/win"
    }
    exit 1
}

Write-Host "Git trovato!" -ForegroundColor Green
Write-Host ""

# Chiedi informazioni repository
Write-Host "Inserisci l'URL del tuo repository GitHub" -ForegroundColor Yellow
Write-Host "Esempio: https://github.com/tuousername/mezzogiorno-app.git" -ForegroundColor Gray
$repoUrl = Read-Host "URL"

if ([string]::IsNullOrWhiteSpace($repoUrl)) {
    Write-Host ""
    Write-Host "PRIMA DEVI CREARE UN REPOSITORY:" -ForegroundColor Cyan
    Write-Host "1. Vai su https://github.com/new" -ForegroundColor White
    Write-Host "2. Crea un nuovo repository (pubblico)" -ForegroundColor White
    Write-Host "3. NON aggiungere README o .gitignore" -ForegroundColor White
    Write-Host "4. Copia l'URL del repository" -ForegroundColor White
    Write-Host "5. Rilancia questo script" -ForegroundColor White
    Write-Host ""
    
    $apri = Read-Host "Vuoi aprire GitHub per creare il repository? (S/N)"
    if ($apri -eq "S") {
        Start-Process "https://github.com/new"
    }
    exit 0
}

# Inizializza Git
Write-Host ""
Write-Host "Inizializzazione repository..." -ForegroundColor Yellow

if (Test-Path ".git") {
    Write-Host "Repository Git già esistente" -ForegroundColor Gray
} else {
    git init
    Write-Host "Repository inizializzato" -ForegroundColor Green
}

# Aggiungi file
Write-Host ""
Write-Host "Aggiunta file..." -ForegroundColor Yellow
git add .

# Commit
Write-Host "Creazione commit..." -ForegroundColor Yellow
git commit -m "Build APK Android - Mezzogiorno App"

# Aggiungi remote
Write-Host "Collegamento a GitHub..." -ForegroundColor Yellow
git remote remove origin 2>$null
git remote add origin $repoUrl

# Rinomina branch se necessario
$currentBranch = git branch --show-current
if ($currentBranch -ne "main" -and $currentBranch -ne "master") {
    git branch -M main
}

# Push
Write-Host ""
Write-Host "Caricamento su GitHub..." -ForegroundColor Yellow
Write-Host "(Ti potrebbe essere chiesto di autenticarti)" -ForegroundColor Gray
Write-Host ""

git push -u origin main

if ($LASTEXITCODE -eq 0) {
    Write-Host ""
    Write-Host "====================================================" -ForegroundColor Green
    Write-Host "CARICAMENTO COMPLETATO!" -ForegroundColor Green
    Write-Host "====================================================" -ForegroundColor Green
    Write-Host ""
    Write-Host "La build dell'APK è partita automaticamente!" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Per vedere lo stato e scaricare l'APK:" -ForegroundColor Yellow
    Write-Host "1. Vai su: $($repoUrl -replace '.git$','')" -ForegroundColor White
    Write-Host "2. Clicca su 'Actions'" -ForegroundColor White
    Write-Host "3. Aspetta che la build finisca (10-30 min)" -ForegroundColor White
    Write-Host "4. Scarica l'APK dagli 'Artifacts'" -ForegroundColor White
    Write-Host ""
    
    $apri = Read-Host "Vuoi aprire il repository su GitHub? (S/N)"
    if ($apri -eq "S") {
        Start-Process ($repoUrl -replace '.git$','')
    }
} else {
    Write-Host ""
    Write-Host "====================================================" -ForegroundColor Red
    Write-Host "ERRORE DURANTE IL CARICAMENTO" -ForegroundColor Red
    Write-Host "====================================================" -ForegroundColor Red
    Write-Host ""
    Write-Host "Possibili cause:" -ForegroundColor Yellow
    Write-Host "- URL repository non valido" -ForegroundColor White
    Write-Host "- Non hai i permessi di scrittura" -ForegroundColor White
    Write-Host "- Devi autenticarti con GitHub" -ForegroundColor White
    Write-Host ""
    Write-Host "Configurazione Git (se non l'hai mai fatto):" -ForegroundColor Cyan
    Write-Host "git config --global user.name ""Tuo Nome""" -ForegroundColor Gray
    Write-Host "git config --global user.email ""tua@email.com""" -ForegroundColor Gray
    Write-Host ""
}

Write-Host ""
Read-Host "Premi Invio per uscire"
