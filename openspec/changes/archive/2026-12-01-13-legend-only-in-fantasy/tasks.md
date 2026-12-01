# Tasks

Comando para ejecutar todos los tests headless (se usa en muchas tareas):
`C:\Godot\Godot_v4.7.2-stable_win64_console.exe --headless --path . --script res://tests/run_tests.gd`

## 1. Botón "Leyenda" según el modo fantasía

- [x] 1.1 En `scripts/ui/menu_controller.gd`, al abrir el menú (`_ready`), poner `legend_button.visible` igual al interruptor "Modo fantasía" guardado. En `_on_fantasy_toggled`, ponerlo igual a `enabled`. Añadir un comentario en español que explique por qué: la leyenda solo habla del modo fantasía, y un nodo oculto no ocupa sitio en el `VBoxContainer`, así que no queda hueco. Verificar con los tests de la tarea 1.2
- [x] 1.2 En `tests/test_main_menu.gd`, hacer que `test_leyenda_desde_el_menu` active antes el modo fantasía (`SaveService.fantasy_enabled = true` antes de abrir el menú). Añadir tests para estos casos: con el modo fantasía apagado, el botón está oculto al abrir el menú; con el modo guardado como activado, el botón se ve al abrir; activar el interruptor muestra el botón al momento y apagarlo lo oculta. Verificar: el comando de tests headless termina sin fallos
- [x] 1.3 Comprobación manual en el editor: pulsar F5 y, en el menú, apagar y encender el interruptor "Modo fantasía". Verificar: el botón "Leyenda" desaparece y aparece al momento, sin dejar hueco entre el interruptor y el selector de estilo; con el modo activado, "Leyenda" abre la leyenda y "Cerrar" vuelve al menú
