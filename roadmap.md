# Roadmap de KaddIA

La prioridad es **una vuelta personal, barata y usable sin conexión**. Primero validamos la experiencia en cancha. El orden posterior puede cambiar según lo que moleste en una vuelta real. Las ideas de Ideame están ordenadas abajo; no son fechas ni compromisos de implementación.

## 1. Primera vuelta offline · en desarrollo

- [#1 Iniciar y recuperar](../../issues/1): 9/18 hoyos y estado local estable; [PR #4](../../pull/4) en borrador. Flutter tuvo análisis limpio y 8 pruebas aprobadas; validación física pendiente.
- [#2 Registrar golpes](../../issues/2) ([PR #13 en borrador](../../pull/13)): elegir palo, marcar golpe y llegada; recuperar el pendiente y evitar duplicados aun después de reiniciar. Distancia estimada con dos posiciones válidas, no cero como sustituto de GPS ausente.
- [#3 Cerrar hoyos y tarjeta](../../issues/3) ([PR #14 en borrador](../../pull/14)): putts, correcciones, score final e historial por palo. Criterio del hito: completar nueve hoyos en modo avión, cerrando la app a mitad sin perder ni duplicar datos. En cloud pasaron 17 pruebas, incluida una vuelta de nueve hoyos sobre almacenamiento real. Faltan APK y prueba física.
- Android/iOS con Flutter y persistencia local. Nada de cuentas, backend, mapas pagos, reloj, voz o swing en este hito.

## 2. Caddie en una cancha · [#6](../../issues/6)

Elegir hoyo manualmente, mapa 2D y distancia al green y, donde haya datos verificables, obstáculos. OpenStreetMap puede aportar ubicación, no se asume detalle hoyo por hoyo. Comparar muestras, licencia y uso offline antes de pagar a un proveedor. Probar primero una cancha. Luego: recomendación de palo por historial y dispersión real, práctica versus torneo, hándicap estimado (no oficial por defecto) y sesión de práctica sugerida después de la vuelta. Detección automática de hoyo y cobertura global quedan para más adelante.

## 3. Reloj y voz · [#7](../../issues/7) · [#8](../../issues/8)

Empezar con el reloj que ya use el jugador, watchOS o Wear OS, y adelantarlo si el teléfono interrumpe más que la falta de mapas. Registro manual: elegir palo, indicar listo, marcar golpe/llegada, contar putts, corregir y cerrar hoyo. Sin detección automática; una desconexión no debe duplicar registros. Después: priorizar el reconocimiento nativo de Android e iOS si resulta confiable en español y sin conexión; no agregar otro motor de entrada. Mismas acciones por voz en reloj o celular, confirmaciones cortas, corrección y alternativa manual. Validar un hoyo entero sin pantalla, ruido de cancha y disponibilidad offline.

## 4. Swing y entrenamiento · [#9](../../issues/9)

Procesar clips cortos localmente primero. Captura guiada, fases, postura y ritmo; comparación antes/después sincronizada en la misma fase y desde el mismo ángulo. Si cambia la toma, mostrar videos lado a lado. La referencia profesional ilustra qué intentar, no impone un swing ideal. No prometer medidas de radar. Sin LLM para jugar, reconocer comandos ni comparar swings. Un LLM puede ayudar a desarrollar la app; un LLM o modelo multimodal en el producto queda reservado a coaching avanzado opcional. IA avanzada optativa: enviar puntos o fotogramas sólo a pedido y validar calidad/costo. Si hace falta, backend liviano como intermediario (por ejemplo Workers); procesamiento de video en servidor sólo si se justifica. Mantener el motor de movimiento separado del juego y prepararlo para reutilización, sin construir una plataforma multideporte.

## 5. Profesores · [#10](../../issues/10)

Captura guiada solicitada por el profesor, bandeja de revisión, comparaciones, anotaciones, ficha de progreso y biblioteca de ejercicios. El profesor corrige o aprueba la devolución de IA. Compartir por invitación del alumno; permisos y persistencia remota sólo cuando haga falta. Panel web, grupos o agenda más adelante.

## 6. Comunidad y plan Pro · [#11](../../issues/11)

Explorar compartir vueltas, buscar compañeros y armar salidas. Prioridad menor: enlaces a clubes primero y reservas directas sólo con integración confirmada. Posible plan gratis para jugar y pago para entrenar mejor, sujeto a validar interés, costos de análisis y mapas por separado. Dispersión por palo, plan de práctica y comparación de swings son hipótesis de valor; no hay precios ni suscripción comprometidos.

## Diseño y auditoría visual · [#15](https://github.com/faocampo/KaddIA/issues/15)

Dos ritmos: controles directos y legibles al sol en cancha; más expresión en la tarjeta final. Dirección «Tierra y mar» aprobada: verde pino, azul petróleo, terracota, arena, dorado y crema; números grandes y líneas topográficas decorativas. Mockups de hoyo en juego, confirmación de golpe y tarjeta con datos ficticios aprobados; [PR #17](https://github.com/faocampo/KaddIA/pull/17) implementado en borrador; análisis limpio, 19 pruebas aprobadas y render Flutter de prueba; faltan APK y auditoría física. Usar vibración breve y movimiento sólo si aclaran el estado; preservar la versión con animaciones reducidas. Validar lectura al sol y uso con una mano. Revisar pantallas Flutter reales con Impeccable, sin confundir pruebas web con aceptación nativa. Llevar el diseño en su propio PR, sin tocar persistencia ni reglas del juego.

## Interacción móvil fluida · [#16](https://github.com/faocampo/KaddIA/issues/16) · ideas

Después de validar la primera vuelta: explorar vibraciones diferenciadas para confirmación o error, deslizamiento lateral para consultar hoyos sin cambiar el actual, palos recientes a un toque con acceso a la bolsa completa, modo cancha opcional y atajos nativos para retomar la vuelta. Gestos con alternativa visible, jamás registrar/cerrar por un gesto involuntario, respetar batería y accesibilidad. Medir toques y tiempo del flujo antes de priorizar. No son compromisos del primer build.

## Cómo se mantiene

GitHub es el seguimiento del desarrollo. Cada implementación tiene un issue con criterio de aceptación y un PR enlazado; los hitos futuros viven en el backlog. Actualizar estado y evidencia en el issue al comenzar, abrir el PR, probar y entregar. Mantener abierto lo no aceptado. Actualizar este roadmap en el mismo PR si cambió alcance, orden o estado de un hito. No convertir un borrador en «entregado» ni cerrar el issue sólo por tener pruebas locales.
