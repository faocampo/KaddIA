# Issue 2: registrar un golpe y estimar su distancia

En una vuelta activa, elegí el palo y tocá **Ya pegué**. El golpe pendiente se
guarda antes de pedir ubicación. Tocá **Llegué a la pelota** para guardar una
sola vez; con dos ubicaciones recientes y suficientemente precisas, se muestra
la distancia aproximada en línea recta. Sin permiso, GPS o una de las
ubicaciones, se muestra **Sin distancia**. El GPS se consulta sólo en primer
plano al tocar, y puede desactivarse.

## Verificación

- `flutter analyze` y `flutter test`.
- Las pruebas recrean el repositorio tras empezar un golpe y tras guardar antes
  de confirmar. El mismo ID no se duplica, ni completa otro golpe si se reintenta
  tarde. La prueba de interfaz vuelve a abrir el almacenamiento real.
- Para el modelo acotado, copiá `docs/verification/ShotRecovery.{tla,cfg}` a un
  directorio temporal y usá `bash tools/pstack statechart` sobre el archivo TLA+.
  Modela un golpe y transiciones atómicas; no prueba el APK ni el GPS.
- En un teléfono, con modo avión y ubicación denegada: empezá un golpe, forzá
  el cierre, reabrí y completalo. Debe quedar un golpe sin distancia tras otro
  cierre y reapertura. Repetí al aire libre con permiso y dos puntos separados
  para verificar un valor aproximado y el comportamiento del permiso real.
