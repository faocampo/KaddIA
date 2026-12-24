# Issue 3: cerrar hoyos y consultar la tarjeta

El contador de **Putts** es separado de los golpes marcados con palo.
**Cerrar hoyo** avanza una sola vez; permanece deshabilitado para un hoyo sin
registros o con un golpe pendiente. En **Ver tarjeta**, tocá un hoyo jugado
para ajustar putts, corregir el palo de un golpe o eliminarlo con confirmación.
Las correcciones no retroceden el hoyo en juego. El último cierre muestra
la tarjeta final, que queda disponible después de cerrar y volver a abrir.
El historial por palo resume distancias medidas de esta vuelta; no reemplaza
las mediciones faltantes por cero.

## Verificación

- `flutter analyze` y `flutter test`. La prueba de archivos juega nueve hoyos,
  abre una segunda instancia en el hoyo cinco y una tercera tras finalizar.
  Reintenta los cierres y la asignación de putts, verifica el total y la
  conservación de un golpe medido, y prueba correcciones sobre un hoyo cerrado.
- Copiá `docs/verification/ScorecardRecovery.{tla,cfg}` a un directorio temporal
  para correr el modelo de dos hoyos con `bash tools/pstack statechart`. Verifica
  progreso y persistencia idealizada, no simula el dispositivo ni requisitos de
  golf (por ejemplo, el bloqueo de un hoyo vacío lo prueba Flutter).
- En teléfono: empezá una vuelta de nueve hoyos, activá modo avión, registrá
  al menos un golpe y putts por hoyo. Forzá el cierre entre hoyos cuatro y cinco.
  Reabrí, comprobá el hoyo y los datos, terminá los nueve y reabrí la tarjeta.
  Compará el total con un registro manual y probá una corrección. Distinguir
  este resultado del build instalable y de las pruebas de Flutter.
