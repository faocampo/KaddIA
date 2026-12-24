# Issue 15 — Tierra y mar
## Encuadre Poteto Mode
Objetivo: jugar y consultar la tarjeta con confianza, al sol y con una mano, con una identidad visual premium aprobada.
Cambio mínimo: tema, componentes de presentación, arte decorativo vectorial y confirmación efímera posterior a un guardado exitoso. No se cambian repositorios, modelos persistidos, estados de juego, permisos ni cálculos.
Prueba observable: iniciar 9/18, seleccionar palo, marcar golpe, reabrir pendiente, llegar (con/sin distancia), sumar putts, cerrar y revisar tarjeta; sin desbordes en pantalla estrecha/texto grande. Verificar movimiento reducido y confirmar que no se emite éxito con error de guardado.
Bloqueantes: SDK Flutter del proyecto y revisión de la rama base. Trabajo acoplado: un solo propietario para tema/pantallas; arte decorativo no comparte estado de dominio. Nada de mapas ficticios. No hay transiciones persistidas nuevas.

## Diseño de referencia
Mockups aprobados, Tierra y mar, entregados al usuario el 23/12/2026. La paleta completa y el alcance están en [issue #15](https://github.com/faocampo/KaddIA/issues/15). Son ilustraciones y datos ficticios, no capturas de Flutter. Las curvas topográficas se dibujan como decoración vectorial escalable, no se interpretan como distancias ni trayectorias. La distancia visible se convierte de metros almacenados a yardas y se marca como aproximada; los golpes sin GPS conservan «Sin distancia». La tarjeta usa celdas grandes que se adaptan al ancho y permiten correcciones. El guardado exitoso activa una confirmación efímera y feedback táctil opcional. Abrir una vuelta recuperada no reproduce la confirmación como si fuera un nuevo golpe.

## Verificación y auditoría (23/12/2026)
- Flutter 3.50.3 / Dart 3.14.3: análisis sin hallazgos y 19 pruebas persistentes aprobadas, incluidas las regresiones offline, corrección y dos pruebas de presentación (distancia medida/ausente y movimiento reducido; tarjeta a 320 dp y texto 1,8x).
- Render adicional de tres estados con motor Flutter de prueba, 390×844 dp, datos ficticios y fuentes de prueba. Se revisaron jerarquía, iconos, contraste y acciones; no es una captura del APK ni un test en Android físico.
- Impeccable referencia nativa 4.13.19 y Android consultados. Contraste crema/pino 9,96:1, crema/petróleo 8,77:1 y crema/terracota 4,92:1 según luminancia relativa; el dorado es acento sobre petróleo, no texto sobre crema.
- [P2] Dispositivo real · legibilidad al sol, vibración, back del sistema, lector de pantalla y rendimiento no verificados · validar con el APK. [P2] Pantalla estrecha y texto grande · controles pueden necesitar scroll; verificar alcance del pulgar y tamaños de toque en Android. No se afirma validación nativa ni de modo oscuro, que no forma parte de esta variante de diseño.
- Pendientes: APK instalable, prueba integral en modo avión, captura en emulador o dispositivo, revisión de accesibilidad y prueba física. Sin ningún cambio de dominio.
