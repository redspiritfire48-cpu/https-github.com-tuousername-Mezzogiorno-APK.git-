[app]
# Nome e informazioni app
title = Mezzogiorno
package.name = mezzogiorno
package.domain = org.mezzogiorno

# File sorgente
source.dir = .
source.include_exts = py,png,jpg,kv,atlas

# Versione
version = 1.0
requirements = python3,kivy,android

# Orientamento
orientation = portrait
fullscreen = 0

# Permessi Android
android.permissions = INTERNET,WRITE_EXTERNAL_STORAGE,READ_EXTERNAL_STORAGE

# Features
android.features = android.hardware.touchscreen

# API min e target
android.api = 21
android.minapi = 21
android.ndk = 25b
android.accept_sdk_license = True

# Logging
log_level = 2
warn_on_root = 1

[buildozer]
log_level = 2
warn_on_root = 1
