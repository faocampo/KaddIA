# Guía para desarrollar KaddIA

Leé README.md y roadmap.md antes de implementar. Trabajá sólo el issue asignado, en orden, sin anticipar otros hitos. El constructor para el primer hito es Sol con razonamiento High; reservar Astra para una segunda opinión sobre decisiones de arquitectura difíciles de revertir o un bloqueo reproducible, no para tareas rutinarias. El modelo se selecciona al lanzar la tarea, no desde este archivo.

Flutter y persistencia local. Mantener identidad estable de la vuelta y, cuando corresponda, de cada golpe. Separar lógica de vuelta, persistencia y pantallas; la lógica no necesita GPS ni conexión. Usar componentes estándar, controles grandes y textos en español. No sumar backend, microservicios, mapas, sincronización, reloj, voz, video, dependencias de IA ni datos de terceros en el primer hito. No versionar secretos, videos, ubicaciones personales ni datos reales de usuarios.

Trabajá en una rama. Probá el recorrido real de cada issue, automatizá regresiones y corré análisis/tests/build si el entorno lo permite. Indicá exactamente qué pasó y qué falta probar en un dispositivo; no declares validación en cancha sin evidencia. No avances al siguiente issue sin entregar el primero.

## Arranque obligatorio: poteto-mode

Al comenzar cada feature o issue, antes de escribir código, activá `$poteto-mode` si el cliente admite menciones de skills. Para automatizaciones y sesiones headless de Codex, leé y aplicá explícitamente `.agents/skills/poteto-mode/SKILL.md`; `/poteto-mode` es el nombre de la acción original en Cursor, no un comando de terminal. Si delegás una implementación autorizada, pasá este mismo arranque en el encargo. Anotá el objetivo, el cambio mínimo y cómo lo vas a verificar.

Usá `statechart` cuando la tarea cambie transiciones o persistencia (por ejemplo, golpe pendiente, cierre y reapertura). Es una herramienta de desarrollo, no una dependencia de la app. El flujo sigue siendo secuencial, con Sol High por defecto y sin autorizar merges por la activación de la skill.

## Seguimiento en GitHub

Al empezar, actualizá el issue a «en desarrollo» con la rama o el PR cuando exista. Agregá evidencia y lo pendiente al abrir el PR, verificar y entregar. Conservá un PR por issue y no lo cierres por un borrador ni por tests locales. Actualizá roadmap.md con cambios de alcance, orden o estado de hitos. No dupliques tareas existentes.

## Auditoría visual

Para cambios de interfaz o de movimiento, aplicá `$impeccable` con la [guía de auditoría móvil](docs/impeccable-mobile.md) antes de entregar el PR. Adjuntá evidencia de pantallas Flutter y separá las verificaciones de emulador y dispositivo. El detector web no valida iOS ni Android.
