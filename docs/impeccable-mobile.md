# Auditoría visual nativa de KaddIA

KaddIA es Flutter para Android y iOS. Su interfaz se usa al aire libre,
con una mano y a veces sin red. La prioridad es que el jugador identifique
el hoyo y pueda registrar la acción siguiente, incluso durante guardado,
sin ubicación o al recuperar una vuelta. No asumir una pantalla web.

## Instalación limitada al proyecto

1. Desde la raíz, `bash tools/impeccable-reference` descarga referencias de
   [Impeccable skill-v4.13.19](https://github.com/pbakaus/impeccable/tree/6df22262fda8ad18dafced5b4f5ab5c77c5250e3)
   y devuelve el directorio de caché. Necesita Bash, Git, Python 3 e Internet
   sólo en la primera descarga. `KADDIA_IMPECCABLE_CACHE` permite usar una
   carpeta de caché propia con escritura. No hacen falta Node, paquete npm
   ni cambios de usuario globales.
2. Codex reconoce la adaptación desde `.agents/skills/impeccable/SKILL.md`.
   Desde el repositorio, invocá `$impeccable audit el registro de golpes` o
   aplicá el archivo directamente en sesiones sin invocación interactiva.
3. El instalador copia sólo las referencias Markdown nativas y conserva los
   archivos de licencia Apache-2.0 y avisos de upstream en la caché. No
   instala ni ejecuta el launcher de upstream, el detector de sitios,
   hooks, captura remota, cuenta, informes remotos ni telemetría.
   Esta es una [adaptación de audit nativo](https://impeccable.style/docs/audit/),
   no una instalación del motor web ni de todos los comandos.

## Evidencia Flutter: capturas locales

1. Registrá commit/build, dispositivo o simulador, SO, orientación, escala
   de texto y tema. Instalá el APK o abrí el build iOS y navegá al flujo con
   una vuelta de datos ficticios. Guardá las imágenes fuera del repositorio.
2. Capturá estados visibles antes/después, donde correspondan: arranque,
   vuelta recuperada, golpe pendiente, GPS denegado o sin señal, putts,
   tarjeta y corrección. Probá pantalla angosta, fuente grande y si está
   disponible modo oscuro. En un teléfono físico sumá legibilidad en cancha.
3. La captura puede hacerse localmente con la función nativa del teléfono.
   Si el dispositivo ya está seleccionado y en la pantalla correcta:

   ```bash
   # Android, teléfono o emulador ya conectado.
   adb -s "$SERIAL" exec-out screencap -p > "$OUT/estado-android.png"
   # iOS Simulator ya iniciado; para iPhone físico, captura nativa.
   xcrun simctl io "$UDID" screenshot "$OUT/estado-ios.png"
   ```

   Usá una carpeta privada `$OUT` ya creada. No publicar ni subir capturas
   sin permiso; no fotografiar coordenadas, datos personales ni notificaciones.
4. Usá las imágenes y el código para legibilidad (incluida luz exterior),
   jerarquía, contraste, tamaño de controles, desbordes, áreas seguras y
   estados comprensibles. Verificá aparte con interacción: TalkBack/
   VoiceOver, foco, toque, navegación, escalado sin recortes, método de
   captura de GPS, guardado offline, reapertura y rendimiento en modo profile
   si el alcance lo necesita. Etiquetá lo que quedó sin verificar.

Formato de hallazgo: `[P0–P3] pantalla/estado · problema · impacto para el
jugador · evidencia (captura, código o prueba) · ajuste y forma de validarlo`.
No confundir un análisis estático con una prueba del APK en dispositivo.
