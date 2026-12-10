#!/usr/bin/env bash
# Paso 1 de la GTA S6: radiografía automática.
# Uso (desde Git Bash, en la raíz del repositorio):
#   bash docs/auditoria-s6/deyvi-masache/radiografia.sh antes
#   bash docs/auditoria-s6/deyvi-masache/radiografia.sh despues
set -u
etapa="${1:?Indica antes o despues}"
raiz="$(cd "$(dirname "$0")/../../.." && pwd)"
salida="$raiz/docs/auditoria-s6/deyvi-masache/$etapa"
mkdir -p "$salida"
cd "$raiz/Frontend_Surca"

# Mis archivos (Deyvi Masache)
mios="lib/screens/detalle_producto_screen.dart lib/screens/carrito_screen.dart lib/screens/pedido_enviado_screen.dart lib/screens/pedidos_screen.dart lib/widgets/dialogo_pedido.dart"

if [ "${SOLO_RESUMEN:-0}" != 1 ]; then
flutter analyze > "$salida/01_flutter_analyze.txt" 2>&1
flutter test --no-pub -r expanded > "$salida/02_flutter_test.txt" 2>&1

g() { # nombre patrón carpetas...
  local nombre="$1" patron="$2"; shift 2
  grep -rnE "$patron" "$@" > "$salida/$nombre.txt" 2>&1
  # La misma búsqueda solo en mis archivos
  # shellcheck disable=SC2086
  grep -nE "$patron" $mios > "$salida/${nombre}_mis_archivos.txt" 2>&1
}

g 03_eje1_colores_estilos 'Color\(0x|Colors\.|withOpacity|surfaceVariant|textScaleFactor|primarySwatch|useMaterial3: false|fontSize:' lib/
g 04_eje2_medidas_mediaquery 'MediaQuery\.of\(|width: [0-9]{3}|height: [0-9]{3}' lib/
g 05_eje3_red_firebase "import 'package:http|http\.(get|post|put|delete)\(|FirebaseFirestore\.instance" lib/
g 06_eje4_navigator 'Navigator\.(push|pushNamed|pushReplacement|of)|MaterialPageRoute' lib/
g 07_eje4_rutas_texto "context\.(go|push)\('" lib/
g 08_eje5_provider 'context\.watch|context\.read|Provider\.of\(' lib/
find lib -name "*.dart" -exec wc -l {} + | sort -n | tail -6 > "$salida/09_archivos_grandes.txt"
# shellcheck disable=SC2086
wc -l $mios | sort -n > "$salida/09_archivos_grandes_mis_archivos.txt"
grep -rniE 'api[_-]?key|password|secret|bearer [a-z0-9]' lib/ assets/ > "$salida/10_eje7_datos_sensibles.txt" 2>&1
fi

# Resumen: líneas marcadas por búsqueda
{
  echo "Etapa: $etapa  ·  commit $(git rev-parse --short HEAD)  ·  $(date '+%Y-%m-%d %H:%M')"
  echo "flutter analyze: $(grep -cE '^\s*(info|warning|error) ' "$salida/01_flutter_analyze.txt") problemas"
  echo "flutter test: $(grep -oE '\+[0-9]+(: | -[0-9]+: )?(All tests passed|Some tests failed)' "$salida/02_flutter_test.txt" | tail -1)"
  for f in 03_eje1_colores_estilos 04_eje2_medidas_mediaquery 05_eje3_red_firebase 06_eje4_navigator 07_eje4_rutas_texto 08_eje5_provider 10_eje7_datos_sensibles; do
    todo=$(grep -c . "$salida/$f.txt" 2>/dev/null); todo=${todo:-0}
    if [ -f "$salida/${f}_mis_archivos.txt" ]; then
      mio=$(grep -c . "$salida/${f}_mis_archivos.txt"); mio=${mio:-0}
      echo "$f: $todo líneas en todo lib/, $mio en mis archivos"
    else
      echo "$f: $todo líneas"
    fi
  done
} > "$salida/00_resumen.txt"
cat "$salida/00_resumen.txt"
