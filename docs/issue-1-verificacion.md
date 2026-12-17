# Issue 1: iniciar y recuperar una vuelta

## Alcance
- Iniciar una vuelta de 9 o 18 hoyos sin red ni cuenta.
- Guardar en el directorio privado de soporte de la app un identificador estable,
  la cantidad de hoyos y el hoyo actual. La interfaz no confirma el inicio
  hasta que se haya guardado.
- Volver a la misma vuelta al relanzar. Un pedido de inicio repetido no reemplaza
  la vuelta activa. Si no se puede leer, la app permite reintentar sin sobrescribirla.
- Este issue no avanza hoyos, registra golpes, pide GPS ni tiene botón para
  finalizar o reiniciar la vuelta: esas funciones pertenecen a otros issues.

## Checks
Con un SDK de Flutter instalado:

```sh
flutter pub get
flutter analyze
flutter test
flutter build apk --debug
```

En un Android real:

1. Instalá el APK de prueba y activá modo avión.
2. Abrí KaddIA, elegí **Jugar 9 hoyos** y confirmá **Hoyo 1 de 9**.
3. Forzá el cierre de KaddIA. Reabrila sin desactivar modo avión.
4. Debe mostrar **Vuelta recuperada**, **Hoyo 1 de 9** y ningún botón
   para empezar otra vuelta.
5. Repetí con los datos de la app limpios y 18 hoyos. Limpiar los datos es sólo
   parte de esta prueba con datos descartables, no una función para el jugador.

Las pruebas del repositorio cubren la identidad recuperada, intentos de inicio
simultáneos, escritura fallida y el comportamiento ante un archivo inválido.
La prueba de pantalla monta una nueva instancia de la app contra la misma
carpeta temporal: no sustituye la prueba del dispositivo físico.
