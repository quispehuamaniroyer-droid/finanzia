# FinanzIA

Aplicación móvil (Flutter) para controlar gastos personales y presupuestos, con asistente de IA (Gemini).
Todo es gratuito: Flutter, SQLite, GitHub Actions y la API key gratuita de Google AI Studio.

## Funciones
- Registrar, editar y eliminar ingresos y gastos (deslizar para eliminar).
- Categorías, presupuestos mensuales por categoría y alertas al llegar al 80% / 100%.
- Reportes: gráfico circular por categoría y barras de ingresos vs. gastos (6 meses).
- Metas de ahorro.
- Asistente IA: preguntas en lenguaje natural y registro con frases ("gasté 15 soles en almuerzo").
- Datos guardados localmente en SQLite.

## Opción A: compilar en tu PC
1. Instala Flutter y Android Studio, y ejecuta `flutter doctor`.
2. Crea el proyecto base y copia los archivos de este repo encima:
   ```
   flutter create finanzia --org com.finanzia --platforms=android
   ```
   Reemplaza `pubspec.yaml` y la carpeta `lib/` por los de este repo.
3. **Importante:** en `android/app/src/main/AndroidManifest.xml` agrega, justo antes de `<application`:
   ```xml
   <uses-permission android:name="android.permission.INTERNET"/>
   ```
   (Sin esto la IA no funciona en el APK release.)
4. Ejecuta en emulador o celular: `flutter pub get` y `flutter run`.
5. APK final: `flutter build apk --release`
   → `build/app/outputs/flutter-apk/app-release.apk`

## Opción B: compilar gratis sin instalar nada (GitHub Actions)
1. Crea un repositorio en GitHub y sube todo este contenido (incluida la carpeta `.github`).
2. Ve a la pestaña **Actions** → "Compilar APK" → **Run workflow**.
3. Al terminar (unos minutos), descarga el APK en **Artifacts → FinanzIA-apk**.

## Configurar la IA (gratis)
1. Entra a https://aistudio.google.com → **Get API key**.
2. En la app: Inicio → ⚙️ Configuración → pega la clave → Guardar.
   La clave queda solo en el celular, no dentro del código.
