#!/usr/bin/env bash
# Prepara la carpeta android/ (no se versiona). Uso: tool/prepare_android.sh <cliente|motocarrero>
# Cada app usa un id distinto, así se instalan las dos en el mismo celular.
set -euo pipefail

app="${1:?Indique cliente o motocarrero}"
cd "$(dirname "$0")/.."

if [ ! -d android ]; then
  flutter create --org "com.tukargo.$app" --project-name tukargo --platforms=android .
  rm -f test/widget_test.dart
fi

manifest=android/app/src/main/AndroidManifest.xml

# En release, Flutter no declara INTERNET por defecto.
if ! grep -q 'android.permission.INTERNET' "$manifest"; then
  sed -i 's#<application#<uses-permission android:name="android.permission.INTERNET"/>\n    <application#' "$manifest"
fi

label="TukarGo"
[ "$app" = "motocarrero" ] && label="TukarGo Motocarro"
sed -i "s#android:label=\"[^\"]*\"#android:label=\"$label\"#" "$manifest"
