# Guía para desarrollar KaddIA

Leé README.md y docs/roadmap.md antes de implementar. Trabajá sólo el issue asignado, en orden, sin anticipar otros hitos. El constructor para el primer hito es Sol con razonamiento High; reservar Astra para una segunda opinión sobre decisiones de arquitectura difíciles de revertir o un bloqueo reproducible, no para tareas rutinarias. El modelo se selecciona al lanzar la tarea, no desde este archivo.

Flutter y persistencia local. Mantener identidad estable de la vuelta y, cuando corresponda, de cada golpe. Separar lógica de vuelta, persistencia y pantallas; la lógica no necesita GPS ni conexión. Usar componentes estándar, controles grandes y textos en español. No sumar backend, microservicios, mapas, sincronización, reloj, voz, video, dependencias de IA ni datos de terceros en el primer hito. No versionar secretos, videos, ubicaciones personales ni datos reales de usuarios.

Trabajá en una rama. Probá el recorrido real de cada issue, automatizá regresiones y corré análisis/tests/build si el entorno lo permite. Indicá exactamente qué pasó y qué falta probar en un dispositivo; no declares validación en cancha sin evidencia. No avances al siguiente issue sin entregar el primero.
