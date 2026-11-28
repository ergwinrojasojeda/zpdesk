#!/usr/bin/env bash
# Marca ZPDesk (Zetrum Perú) sobre el código de RustDesk. Se ejecuta en cada trabajo de compilación, justo después del checkout.
# Cambia nombre, servidor por defecto, identificador de paquete e iconos. Así ZPDesk se instala junto a RustDesk sin chocar.
set -euo pipefail
cd "$(dirname "$0")/.."
M=zpdesk/marca
NOMBRE="ZPDesk"
SERVIDOR="multiservis.site"
LLAVE="C+pZfffYLi+saLwympxgaSFf0LFsXvZt1VnEqfX1pIU="
API="https://multiservis.site/zpdesk"
PAQUETE="pe.zetrumperu.zpdesk"

cambia() { # cambia ARCHIVO EXPRESION_SED TEXTO_QUE_DEBE_QUEDAR
  sed -i -E "$2" "$1"
  grep -qF -- "$3" "$1" || { echo "ZPDesk: no se pudo aplicar el cambio en $1 ($3)"; exit 1; }
}

# --- núcleo: nombre, servidor de ID, llave y servidor de cuentas ---
C=libs/hbb_common/src/config.rs
cambia $C 's|RwLock::new\("RustDesk"\.to_owned\(\)\)|RwLock::new("'$NOMBRE'".to_owned())|' "RwLock::new(\"$NOMBRE\".to_owned())"
cambia $C 's|^pub const RENDEZVOUS_SERVERS: &\[&str\] = &\[.*\];|pub const RENDEZVOUS_SERVERS: \&[\&str] = \&["'$SERVIDOR'"];|' "&[\"$SERVIDOR\"]"
cambia $C 's|^pub const RS_PUB_KEY: &str = ".*";|pub const RS_PUB_KEY: \&str = "'$LLAVE'";|' "$LLAVE"
cambia src/common.rs 's|^    "https://admin\.rustdesk\.com"\.to_owned\(\)|    "'$API'".to_owned()|' "\"$API\".to_owned()"

# --- Windows ---
sed -i -E 's|^ProductName = "RustDesk"|ProductName = "'$NOMBRE'"|; s|^FileDescription = "RustDesk Remote Desktop"|FileDescription = "'$NOMBRE' - Zetrum Perú"|; s|^OriginalFilename = "rustdesk.exe"|OriginalFilename = "zpdesk.exe"|' Cargo.toml
sed -i -E 's|"RustDesk Remote Desktop"|"'$NOMBRE' - Zetrum Peru"|; s|VALUE "ProductName", "RustDesk"|VALUE "ProductName", "'$NOMBRE'"|; s|VALUE "CompanyName", "[^"]*"|VALUE "CompanyName", "Zetrum Peru"|' flutter/windows/runner/Runner.rc
sed -i -E 's|std::wstring app_name = L"RustDesk";|std::wstring app_name = L"'$NOMBRE'";|' flutter/windows/runner/main.cpp
[ -f libs/portable/Cargo.toml ] && sed -i -E 's|ProductName = "RustDesk"|ProductName = "'$NOMBRE'"|; s|FileDescription = "RustDesk Remote Desktop"|FileDescription = "'$NOMBRE' - Zetrum Perú"|' libs/portable/Cargo.toml
cp $M/icon.ico res/icon.ico
cp $M/tray-icon.ico res/tray-icon.ico
cp $M/icon.ico flutter/windows/runner/resources/app_icon.ico

# --- iconos generales (Linux, interfaz) ---
cp $M/icon-1024.png res/icon.png
cp $M/32x32.png res/32x32.png
cp $M/64x64.png res/64x64.png
cp $M/128x128.png res/128x128.png
cp $M/256x256.png "res/128x128@2x.png"
cp $M/icon.svg res/scalable.svg
cp $M/icon.svg res/logo.svg
cp $M/icon.svg flutter/assets/icon.svg
sed -i -E 's|^Name=RustDesk$|Name='$NOMBRE'|' res/rustdesk.desktop res/rustdesk-link.desktop
sed -i -E 's|"RustDesk",$|"'$NOMBRE'",|' flutter/lib/desktop/widgets/tabbar_widget.dart

# --- Linux .deb: paquete propio «zpdesk» (usa las mismas rutas internas que rustdesk, por eso lo reemplaza en Linux) ---
python3 - <<'PY' || python - <<'PY2'
import re
p = 'build.py'; s = open(p, encoding='utf-8').read()
s = s.replace('content = """Package: rustdesk\n', 'content = """Package: zpdesk\nConflicts: rustdesk\nReplaces: rustdesk\n')
s = s.replace('Maintainer: rustdesk <info@rustdesk.com>\nHomepage: https://rustdesk.com', 'Maintainer: Zetrum Peru <soporte@zetrumperu.com>\nHomepage: https://multiservis.site/zpdesk')
s = s.replace('Description: A remote control software.', 'Description: ZPDesk, escritorio remoto de Zetrum Peru (basado en RustDesk, AGPL-3.0).')
open(p, 'w', encoding='utf-8').write(s)
PY
import re
p = 'build.py'; s = open(p, encoding='utf-8').read()
s = s.replace('content = """Package: rustdesk\n', 'content = """Package: zpdesk\nConflicts: rustdesk\nReplaces: rustdesk\n')
s = s.replace('Maintainer: rustdesk <info@rustdesk.com>\nHomepage: https://rustdesk.com', 'Maintainer: Zetrum Peru <soporte@zetrumperu.com>\nHomepage: https://multiservis.site/zpdesk')
s = s.replace('Description: A remote control software.', 'Description: ZPDesk, escritorio remoto de Zetrum Peru (basado en RustDesk, AGPL-3.0).')
open(p, 'w', encoding='utf-8').write(s)
PY2

# --- Android: otro identificador de paquete, nombre e iconos ---
G=flutter/android/app/build.gradle
cambia $G 's|applicationId "com\.carriez\.flutter_hbb"|applicationId "'$PAQUETE'"|' "applicationId \"$PAQUETE\""
A=flutter/android/app/src/main
sed -i -E 's|android:label="RustDesk"|android:label="'$NOMBRE'"|; s|android:label="RustDesk Input"|android:label="'$NOMBRE' Input"|' $A/AndroidManifest.xml
for f in $A/res/values*/strings.xml; do sed -i -E 's|RustDesk|'$NOMBRE'|g' "$f"; done
for d in mdpi hdpi xhdpi xxhdpi xxxhdpi; do cp $M/android/mipmap-$d/*.png $A/res/mipmap-$d/; done
sed -i -E 's|<color name="ic_launcher_background">#[0-9a-fA-F]+</color>|<color name="ic_launcher_background">#FFFFFF</color>|' $A/res/values/ic_launcher_background.xml

echo "ZPDesk: marca aplicada ($NOMBRE, $SERVIDOR, $PAQUETE)"

# Instalador MSI: nombre y código de actualización propios (si no, Windows lo toma como RustDesk)
sed -i 's|"--app-name", type=str, default="RustDesk"|"--app-name", type=str, default="ZPDesk"|; s|default="Purslane Tech Pte. Ltd."|default="Zetrum Peru"|' res/msi/preprocess.py
grep -q 'default="ZPDesk"' res/msi/preprocess.py || { echo "FALLO: nombre del MSI"; exit 1; }
# Texto de la barra de estado: el servidor ya viene configurado
sed -i 's|("setup_server_tip", "[^"]*")|("setup_server_tip", "Servidor de Zetrum Perú")|' src/lang/*.rs
