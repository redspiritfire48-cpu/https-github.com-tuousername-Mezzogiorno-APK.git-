# Come Compilare l'APK Android

## ✅ METODO 1: GitHub Actions (CONSIGLIATO)

Hai già il file workflow! Segui questi passi:

1. **Crea un repository GitHub**
   - Vai su https://github.com/new
   - Crea un nuovo repository (pubblico o privato)

2. **Carica i file**
   ```bash
   cd "C:\Users\angelo\OneDrive\Documenti\Mezzogiorno_Master\Android"
   git init
   git add .
   git commit -m "Initial commit"
   git remote add origin https://github.com/TUO_USERNAME/TUO_REPO.git
   git push -u origin main
   ```

3. **Crea la cartella GitHub Actions**
   - Rinomina `.github_workflows_build.yml` in `.github/workflows/build.yml`

4. **Avvia la build**
   - Vai su GitHub → Actions
   - La build partirà automaticamente
   - Scarica l'APK dagli "Artifacts"

---

## ✅ METODO 2: WSL2 + Linux (Per build locali)

1. **Installa WSL2**
   ```powershell
   wsl --install Ubuntu
   ```

2. **Apri Ubuntu e installa dipendenze**
   ```bash
   sudo apt update
   sudo apt install -y python3-pip git zip unzip openjdk-17-jdk
   pip3 install buildozer cython
   ```

3. **Naviga alla cartella del progetto**
   ```bash
   cd /mnt/c/Users/angelo/OneDrive/Documenti/Mezzogiorno_Master/Android
   ```

4. **Compila l'APK**
   ```bash
   buildozer android debug
   ```

5. **L'APK sarà in: `bin/`**

---

## ✅ METODO 3: Build Online

Usa: https://buildozer-online.herokuapp.com

1. Carica `main_kivy.py` e `buildozer.spec`
2. Clicca "Build"
3. Scarica l'APK generato

---

## 📝 Note

- **buildozer NON funziona su Windows** (solo Linux/macOS)
- GitHub Actions è gratuito e illimitato per repository pubblici
- WSL2 permette di usare Linux dentro Windows
