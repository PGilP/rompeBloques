# Spec Delta

## ADDED Requirements

### Requirement: Vibración al eliminar líneas
En los dispositivos que pueden vibrar, cada colocación que elimine al menos una fila o columna SHALL producir una única vibración corta, de como máximo 0,1 segundos. La vibración SHALL ser igual sin importar cuántas líneas se eliminen a la vez. Las colocaciones que no eliminan líneas, las piezas soltadas en una posición inválida y las pantallas de menú, pausa y fin de partida no SHALL producir vibración. En los dispositivos sin vibración, el juego SHALL funcionar igual, sin errores.

#### Scenario: Eliminar una fila
- **WHEN** el jugador coloca una pieza que completa la fila 4
- **THEN** el móvil vibra una vez brevemente mientras se ve la animación de eliminación

#### Scenario: Eliminar varias líneas a la vez
- **WHEN** una colocación completa a la vez dos filas y una columna
- **THEN** el móvil vibra una sola vez, con la misma duración que al eliminar una sola línea

#### Scenario: Colocación sin líneas
- **WHEN** el jugador coloca una pieza que no completa ninguna fila ni columna
- **THEN** el móvil no vibra

#### Scenario: Soltar en posición inválida
- **WHEN** el jugador suelta una pieza fuera del tablero y vuelve a la bandeja
- **THEN** el móvil no vibra

#### Scenario: Tablero limpio
- **WHEN** una colocación elimina líneas y deja el tablero vacío, cambiando el estilo
- **THEN** el móvil vibra una sola vez, igual que en cualquier otra eliminación

#### Scenario: Vibración al tocar desactivada en el sistema
- **WHEN** el móvil Android tiene desactivada la "vibración al tocar" (respuesta háptica) en sus ajustes y una colocación elimina líneas
- **THEN** el móvil vibra igualmente una vez

#### Scenario: Dispositivo sin vibración
- **WHEN** se juega en el PC o en un navegador sin soporte de vibración y se eliminan líneas
- **THEN** no ocurre ninguna vibración, no aparece ningún error y el resto de la respuesta (animación y textos) se muestra igual
