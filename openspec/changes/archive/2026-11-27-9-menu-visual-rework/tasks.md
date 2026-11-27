# Tasks

## 1. Logo de bloques

- [x] 1.1 Añadir `BlockPainter.block_fill_color(color, style)` y crear `scripts/ui/menu_logo.gd` (`MenuLogo`), que dibuja "ROMPE" y "BLOQUES" con una letra por bloque, tamaño según el ancho (máximo 80 px), letra clara u oscura según el relleno y contorno del tono contrario. Debe repintarse con `style_changed`. Verificar con F6 en una escena de prueba o en el menú que se lee en los 5 estilos (cambiando el estilo con el selector)
- [x] 1.2 Sustituir el Label `Title` de `scenes/menu.tscn` por un `MenuLogo`: en el editor, abrir `menu.tscn`, seleccionar `Center/Box/Title`, borrarlo y añadir en su lugar un nodo `Control` con el script `menu_logo.gd`, arrastrado a la primera posición de `Box`. Actualizar `tests/test_main_menu.gd` para comprobar que el logo existe y que su `text` es "RompeBloques", y ejecutar los tests headless

## 2. Fondo animado

- [x] 2.1 Crear `scripts/ui/rain_field.gd` (`RainField`, `RefCounted`) con 12 bloques, `step(delta, area)` y semilla configurable. Verificar con `tests/test_rain_field.gd` que el número de bloques es constante, que todos bajan, que el que sale por abajo reaparece arriba y que con la misma semilla el resultado es idéntico
- [x] 2.2 Crear `scripts/ui/block_rain.gd` (`BlockRain`), que dibuja el `RainField` con `draw_family_block` y alpha 0,18, ignora toques y para su `_process` si no es visible. Añadirlo a `menu.tscn` entre `Background` y `Center`, a pantalla completa (en el editor: botón **Anclaje** > **Rectángulo completo**). Comprobar con F5 que los bloques caen despacio detrás del contenido, que cambian al elegir otro estilo y que los botones siguen respondiendo

## 3. Animaciones

- [x] 3.1 Añadir `intro` a `MenuController` y `_intro_played` a `main.gd`, para que solo el primer menú de la sesión tenga `intro = true`. Implementar la caída con rebote de las letras y el fundido del resto con `INTRO_DURATION` menor que 1 s, y el fundido de 0,2 s al volver. Verificar con tests headless que `intro` es `true` al arrancar y `false` tras salir de una partida, que `INTRO_DURATION` es menor que 1 s y que pulsar "Jugar" en el primer frame emite `play_pressed`. Comprobar con F5 que el logo cae al abrir y no al volver de una partida
- [x] 3.2 Hacer que "Jugar" respire (escala 1,00 a 1,04 en bucle, 1,2 s por ciclo, pivote en el centro). Verificar con un test headless que las posiciones de los nodos de `Box` no cambian mientras el botón está escalado, y con F5 que el efecto es suave
- [x] 3.3 Añadir a `StyleSwatch` el brillo que late solo en la casilla seleccionada. Verificar con un test headless que solo la seleccionada tiene el proceso activo y que al seleccionar otra el brillo cambia de casilla. Comprobarlo con F5

## 4. Verificación integrada

- [x] 4.1 Hacer capturas del menú en los 5 estilos, a mitad de la entrada y en reposo, y revisar la legibilidad del logo, el récord y los botones sobre la lluvia, sobre todo en Pastel y Gominolas. Ajustar el alpha si hace falta. Actualizar la descripción del menú en `README.md`. Ejecutar los tests headless y verificar que pasan
- [x] 4.2 Exportar la APK, instalarla y comprobar en el móvil que la entrada se ve fluida, que la lluvia no da tirones y que "Jugar" responde durante la entrada

## Workflow follow-up

- Volver a exportar la versión web.
- Archivar este change y hacer commit cuando se vea bien en el móvil.
