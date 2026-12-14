# Frontend_Surca

App móvil de Surca (Flutter): productores de Loja publican su catálogo y los compradores hacen pedidos, sin intermediarios.

**Tecnologías:** Flutter · Dart · Material 3 · SQLite (solo caché del catálogo)

## Cómo correrlo

Necesitas Flutter instalado y un Android con la depuración USB activa.

```bash
flutter pub get
flutter run            # con el Android conectado
flutter test
flutter analyze
```

## Estructura

```
lib/
  main.dart        rutas nombradas y tema
  data/            API simulada y datos de ejemplo
  models/          productos, pedidos, usuarios y demanda
  screens/         una pantalla por archivo
  widgets/         piezas reutilizables (botones, logo)
  theme/           colores y estilo
```

## Estado

Las pantallas de comprador y productor funcionan con una **API simulada**: los datos son inventados y se pierden al cerrar la app. Falta conectar la API real, Firebase Authentication y la caché con SQLite.

Versión web (vista de computadora, con datos simulados):

```bash
flutter run -d chrome
```

Para ver en el navegador la app dentro de un marco de teléfono:

```bash
flutter run -d chrome --dart-define=SURCA_MARCO=true
```

## Versión para Google Play

Se necesita una llave de subida. Se crea una sola vez, se guarda fuera del repositorio y se respalda; la contraseña no se comparte por chat ni se sube a Git.

```bash
keytool -genkey -v -keystore surca-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Luego crea `android/key.properties` (ya está ignorado por Git):

```
storeFile=C:/ruta/surca-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

```bash
flutter build appbundle
```

El archivo queda en `build/app/outputs/bundle/release/`. En cada subida hay que aumentar el número después del `+` en `version` de `pubspec.yaml`.

## Conectar la app a la API de Surca

Sin indicar nada, la app usa Firestore. Para que use la API (y esta la base de datos), con el Android conectado por USB:

1. En `Backend_Surca`: `pnpm dev` (usa la base del `.env`). Para la base de esta computadora, sin cambiar el `.env`: `.\scripts\api-local.ps1`
2. En otra terminal, para que el teléfono llegue a la API de la computadora:
   `& "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" reverse tcp:3000 tcp:3000`
3. En `Frontend_Surca`: `flutter run --dart-define=SURCA_API=http://localhost:3000/api`

Solo funciona en Android, porque el inicio de sesión real de Firebase no está configurado en Chrome. Las cuentas y datos que ya estaban en Firestore no pasan solos a la base nueva. Las fotos y la demanda todavía no vienen de la API.

