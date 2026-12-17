---
name: statechart
description: Modelar y verificar transiciones e invariantes de KaddIA con pstack Statechart y TLC.
---
# Statechart

Leé el SKILL.md original: ejecutá `bash tools/pstack path` y abrí `skills/statechart/SKILL.md` debajo de la ruta devuelta. Usá su flujo TLA+ y no instales globalmente otras herramientas.

1. Creá un modelo TLA+ acotado en un directorio temporal. Declarar explícitamente las invariantes y cómo se representan reinicios, fallos y reintentos.
2. Ejecutá `bash tools/pstack statechart /ruta/Modelo.tla --config /ruta/Modelo.cfg --out /ruta/nueva`.
3. Revisá `report.md` y `chart.mmd`. Señalá qué quedó comprobado en el modelo, los contraejemplos y los supuestos. Conservá una prueba contra la implementación real.

En registro de golpes, distinguí listo, pendiente y guardado. La misma acción no debe crear dos golpes, y la falta de GPS no debe inventar una distancia.
