# Tasks

## 1. Serialización

- [x] 1.1 Añadir `to_dict` / `from_dict` a `game_state` y `score_model`; verificar con `tests/test_serialization.gd` que guardar y restaurar una partida a medias produce un estado idéntico
- [x] 1.2 Añadir la validación en `from_dict` (celdas, ids de pieza, números y versión); verificar con tests que datos inválidos devuelven false y no modifican el estado
- [x] 1.3 Añadir `to_dict` / `from_dict` a `StyleManager` (desbloqueados, seleccionado y actual); verificar con tests que un estilo inexistente se rechaza

## 2. Servicio de guardado

- [x] 2.1 Crear el autoload `SaveService` con lectura y escritura segura (`.tmp` y renombrado) de `profile.json` y `current_game.json`; verificar con un test headless que escribe, lee y obtiene los mismos datos
- [x] 2.2 Guardar el perfil al cambiar el récord, los desbloqueos o la selección; comprobar con F5 que tras cerrar y reabrir se conservan el récord y los estilos
- [x] 2.3 Guardar la partida tras cada colocación, al salir al menú y en las notificaciones de segundo plano o cierre, y borrarla en fin de partida y al pulsar "Jugar"; comprobar con F5 cerrando la ventana a mitad de partida y mirando el archivo en `%APPDATA%\Godot\app_userdata\RompeBloques\`

## 3. Menú

- [x] 3.1 Mostrar "Continuar" en el menú solo si hay partida guardada y restaurarla al pulsarlo; comprobar con F5 los tres escenarios de "Continuar partida" del spec

## 4. Robustez

- [x] 4.1 Editar a mano `current_game.json` con contenido inválido y comprobar con F5 que la app abre el menú sin "Continuar" y conserva el récord
- [x] 4.2 Editar a mano `profile.json` con contenido inválido y comprobar con F5 que la app abre con récord 0 y solo Neón; ejecutar los tests headless y verificar que pasan

## Workflow follow-up

- Archivar este change antes de aplicar `7-add-android-export`.
