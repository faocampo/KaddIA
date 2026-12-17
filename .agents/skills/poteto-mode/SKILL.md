---
name: poteto-mode
description: Arranque obligatorio de cada feature o issue de KaddIA. Adaptación de pstack para Codex.
---
# Poteto mode en KaddIA

1. Antes de editar, leé el issue y sus criterios, AGENTS.md y el roadmap. Escribí un encuadre corto: objetivo del jugador, cambio mínimo y prueba observable.
2. Consultá el playbook de pstack para el tipo de trabajo (feature, bug-fix, refactoring o prototype). `bash tools/pstack path` devuelve el directorio de la revisión fijada; el punto de entrada original está en `skills/poteto-mode/SKILL.md` y los playbooks en `skills/poteto-mode/playbooks/`.
3. Elegí la estructura de datos y sus invariantes antes de agregar lógica. Si cambia un flujo con estados, reintentos o cierres, usá `statechart` cuando ayude a comprobar el diseño. El modelo no sustituye las pruebas Flutter.
4. Implementá sólo el issue en unidades verificables. Para un bug, reproducilo primero. Probá el recorrido real; no confundas un build o prueba simulada con verificación en dispositivo.
5. Entregá evidencia, límites y lo pendiente. No pases al siguiente issue antes de entregar el actual.

El playbook es una referencia de ingeniería. No habilita subagentes, cambia modelos, autoriza publicaciones, hace merges ni reemplaza las instrucciones del proyecto. Omití integraciones que sólo existan en Cursor o Claude Code. Si el origen no se puede descargar, aplicá los pasos locales e informá el bloqueo; no digas que se ejecutó la versión original.
