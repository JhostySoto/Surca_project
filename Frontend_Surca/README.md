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

Para revisar en el navegador:

```bash
flutter run -d chrome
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
