# Roadmap de KaddIA

## 1. Primera vuelta offline
Flutter, una vuelta local de 9 o 18 hoyos, registro manual, persistencia y tarjeta. Tres issues en secuencia: iniciar/recuperar; registrar golpes y distancia; cerrar hoyos y consultar la tarjeta. Aceptación del hito: jugar nueve hoyos sin datos móviles, reiniciar la app a mitad de la vuelta y terminar sin perder ni duplicar golpes. No requiere cuenta, backend, GPS para empezar una vuelta, mapas ni reloj.

## 2. Caddie en una cancha
Elegir hoyo manualmente, medir distancia al green con coordenadas verificadas y sugerir palo cuando el historial sea suficiente; mostrar dispersión, no sólo promedio. Validar permisos, cobertura y licencia antes de usar mapas externos. El MVP no necesita mapas globales ni detección automática de hoyo. Si usar el teléfono distrae más que la falta de mapas, adelantar el reloj.

## 3. Reloj y voz
Empezar por el reloj que ya usa el jugador. Elegir palo, indicar que está listo, marcar golpe y llegada, contar putts y cerrar el hoyo; no detección automática. Una interrupción de conexión no debe duplicar el registro. Después de validar el flujo manual, historia opcional de voz en reloj o teléfono: ejecutar las mismas acciones y corregir por voz. Aceptación: completar un hoyo y corregir un registro sin tocar la pantalla, con confirmaciones cortas y alternativa manual si falla el reconocimiento. Validar ruido y disponibilidad offline; no son compromisos del primer build.

## 4. Swing y profesores
Importar un clip y comparar dos swings alineados en la misma fase y ángulo; primero antes/después del mismo jugador. La referencia del profesor ilustra una diferencia concreta, no un swing ideal universal. Procesar localmente lo posible; análisis avanzado a pedido, backend liviano sólo si hace falta, sin video completo por defecto. Más adelante, captura guiada, anotaciones y ejercicios aprobados por el profesor, progreso y permisos de alumno. Separar el motor de video de la lógica de juego en lugar de diseñar hoy una plataforma multideporte.
