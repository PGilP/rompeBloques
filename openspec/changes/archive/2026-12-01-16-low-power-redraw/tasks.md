# Tasks

Comando para ejecutar todos los tests headless (se usa en muchas tareas):
`C:\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/run_tests.gd`

## 1. Redibujar solo cuando algo cambia

- [x] 1.1 Medir antes de cambiar nada: con un script temporal fuera del proyecto (y con copia y restauración del guardado), contar `Engine.get_frames_drawn()` durante 3 s en el menú, en una partida quieta sin hechizo y en una partida con hechizo guardado. Verificar: se obtienen y se apuntan los tres números
- [x] 1.2 Activar `application/run/low_processor_mode = true` en `project.godot`. En el editor: Proyecto → Configuración del proyecto, activar "Configuración avanzada" arriba a la derecha y, en Aplicación → Ejecutar, marcar "Low Processor Mode". Añadir en `tests/test_app_shell.gd` un test que compruebe que la opción vale `true`. Verificar: el comando de tests headless termina sin fallos
- [x] 1.3 Repetir la medida de 1.1. Verificar: la partida quieta sin hechizo baja a casi 0 fotogramas en 3 s, y el menú y la partida con hechizo siguen animándose (unos 180)
- [x] 1.4 Documentar en `README.md` (sección "Cómo está montada la pantalla de juego" o una nueva "Consumo de batería"): qué hace la opción, qué animaciones siguen redibujando sin parar, y el aviso de que todo lo que se anime en un `_draw` tiene que llamar a `queue_redraw()` y de que un shader con `TIME` se vería parado. Verificar: la sección existe y nombra las 4 animaciones sin fin

## 2. Comprobación en el móvil

- [x] 2.1 Exportar e instalar el APK en el móvil y jugar una partida. Verificar a mano: arrastrar piezas, borrar líneas y la puntuación contando se ven igual de fluidos que antes, también al tocar tras un rato sin hacer nada
