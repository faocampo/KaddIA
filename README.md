# KaddIA

Un caddie personal para jugar con el mínimo de interrupciones y entender qué practicar después. El primer objetivo es completar una vuelta real sin conexión ni cuenta. Ver [roadmap](roadmap.md) e [issues](../../issues).

## Preparar Android

| Componente | Requisito |
| --- | --- |
| Flutter | 3.50.3; incluye Dart 3.14.3. Agregá Flutter a PATH. No hace falta instalar Dart aparte. |
| Java | JDK 17 como mínimo; el entorno cloud usado tiene JDK 21. Configurá JAVA_HOME o usá el JDK de Android Studio y comprobá cuál toma Flutter. |
| Android SDK | SDK Platform 36, Build Tools 36.0.0, Platform Tools (adb), Command-line Tools (sdkmanager), NDK 28.2.13676358. |
| Gradle | Flutter usa el wrapper del proyecto: Gradle 9.5.0, AGP 9.3.1 y Kotlin 2.4.20. No instales Gradle por separado. |
| Teléfono | Android API 24 o posterior, con depuración USB para usar adb. |

Instalá el SDK y las Command-line Tools en Android Studio (SDK Manager), o con las herramientas del [SDK de Android](https://developer.android.com/tools/sdkmanager). Configurá ANDROID_HOME con la ruta real de tu SDK; agregá cmdline-tools/latest/bin y platform-tools a PATH. Desde una terminal:

~~~sh
sdkmanager "platform-tools" "platforms;android-36" "build-tools;36.0.0" "ndk;28.2.13676358"
flutter doctor --android-licenses
flutter doctor -v
~~~

La primera compilación necesita Internet para descargar paquetes de Pub, componentes de Android, la distribución de Gradle y dependencias de Google Maven, Maven Central y Gradle Plugin Portal. Jugar no requiere conexión. Git sirve para obtener el código; no se necesitan claves ni un servidor de KaddIA.

## Compilar e instalar el APK de prueba

Usá una revisión que contenga la aplicación. Mientras esté en revisión, usá la rama del PR que querés probar; el [PR #4](../../pull/4) es el primer flujo. Confirmá que tu directorio actual contiene pubspec.yaml.

~~~sh
flutter --version
flutter pub get
flutter analyze
flutter test
flutter build apk --debug

adb devices
adb install -r build/app/outputs/flutter-apk/app-debug.apk
~~~

El archivo termina en **build/app/outputs/flutter-apk/app-debug.apk**. Si aparecen varios dispositivos, seleccioná uno con `adb -s SERIAL install -r ...`. El APK usa firma de depuración, no es un paquete para publicar. Una compilación exitosa no sustituye la prueba de cerrar y recuperar la vuelta en el teléfono en modo avión.

## Dependencias de la app

- **Base:** Flutter SDK, material_ui y path_provider. **Pruebas/análisis:** flutter_test y flutter_lints.
- **Rama de registro de golpes:** añade geolocator 14.2.0, con permiso de ubicación sólo durante el uso. Si no hay permiso o posición, se guarda el golpe sin distancia.
- Versiones efectivas y transitivas: pubspec.yaml y pubspec.lock **de la rama que compilás**. No copies el lockfile de otra revisión.
- No hay backend, cuenta, mapas pagos ni claves en el hito offline.
- **Desarrollo opcional:** Poteto Mode y Statechart. Para Statechart: Bash, Git, curl, Python 3, Node 22.18–22.x o 23.6+, Java y acceso inicial a GitHub. El script tools/pstack verifica el checksum de TLC. Nada de esto es necesario para ejecutar la app ni compilar el APK.
- iOS: se compila por separado en macOS con Xcode, no genera un APK. Para ramas con geolocator, el build iOS debe conservar el permiso sólo durante el uso (ver pubspec y ajustes del target).

Si falla `flutter doctor -v`, resolvé el SDK/JDK o las licencias antes de compilar. Si Gradle no puede descargarse, revisá acceso a la distribución y repositorios; no reemplaces versiones fijadas para esconder el error.
