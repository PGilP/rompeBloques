# placement-feedback Specification

## Purpose

Define la información visual que recibe el jugador al arrastrar una pieza y las animaciones con las que el juego responde al colocar piezas y eliminar líneas.

## Requirements

### Requirement: Sombra de previsualización
Mientras se arrastra una pieza sobre una posición válida del tablero, SHALL mostrarse una sombra semitransparente de la pieza en las celdas donde quedaría colocada. Sobre una posición inválida no SHALL mostrarse sombra.

#### Scenario: Posición válida
- **WHEN** el jugador arrastra una pieza sobre una zona libre del tablero
- **THEN** se ve la sombra de la pieza en las celdas exactas donde caería al soltar

#### Scenario: Posición inválida
- **WHEN** el jugador arrastra una pieza sobre celdas ocupadas o fuera del tablero
- **THEN** no se muestra ninguna sombra

#### Scenario: Soltar sobre la sombra
- **WHEN** hay una sombra visible y el jugador suelta la pieza
- **THEN** la pieza queda colocada exactamente en las celdas de la sombra

### Requirement: Resaltado de líneas a completar
Mientras se muestra la sombra, las filas y columnas que quedarían completas al soltar SHALL resaltarse.

#### Scenario: Fila a punto de completarse
- **WHEN** la sombra de la pieza completaría la fila 4
- **THEN** la fila 4 aparece resaltada mientras la pieza esté en esa posición

#### Scenario: Mover fuera
- **WHEN** el jugador mueve la pieza a una posición que no completa ninguna línea
- **THEN** desaparece el resaltado

### Requirement: Piezas que no caben atenuadas
Las piezas de la bandeja que no quepan en ninguna posición del tablero SHALL mostrarse atenuadas. En el modo con giro, una pieza solo SHALL atenuarse si no cabe en ninguna posición en ninguna de sus orientaciones. Siguen pudiendo arrastrarse.

#### Scenario: Pieza sin hueco
- **WHEN** el cuadrado 3x3 está en la bandeja y no hay ningún hueco de 3x3 libre
- **THEN** el cuadrado 3x3 se ve atenuado

#### Scenario: Vuelve a caber
- **WHEN** se eliminan líneas y la pieza atenuada vuelve a tener hueco
- **THEN** deja de verse atenuada

#### Scenario: Cabe solo girada
- **WHEN** en el modo con giro la línea de 4 vertical no cabe en el tablero pero sí cabría en horizontal
- **THEN** la pieza no se ve atenuada

### Requirement: Retorno animado a la bandeja
Al soltar una pieza en una posición inválida, SHALL volver a su hueco con un movimiento animado en lugar de aparecer de golpe.

#### Scenario: Soltar fuera
- **WHEN** el jugador suelta una pieza fuera del tablero
- **THEN** la pieza se desplaza de forma animada hasta su hueco

### Requirement: Animación de eliminación
Las celdas eliminadas SHALL desaparecer con una animación de como máximo 0,5 segundos. La animación no SHALL impedir empezar a arrastrar la siguiente pieza.

#### Scenario: Eliminar una fila
- **WHEN** se completa una fila
- **THEN** sus celdas se encogen y desaparecen con partículas en 0,5 segundos o menos

#### Scenario: Jugar durante la animación
- **WHEN** el jugador toca una pieza de la bandeja mientras termina la animación de eliminación
- **THEN** puede arrastrarla y las celdas eliminadas ya cuentan como libres

### Requirement: Textos flotantes
Al eliminar líneas SHALL mostrarse brevemente sobre el tablero un texto con los puntos ganados. SHALL añadirse "¡Combo xN!" si la racha es 2 o más, y "¡Tablero limpio!" si el tablero quedó vacío. En el modo fantasía, los puntos de criaturas, de Cofres y de hechizos sobrantes SHALL mostrarse también como texto flotante, junto a la celda que los ha dado.

#### Scenario: Línea con racha
- **WHEN** una colocación elimina una línea y la racha pasa a 3
- **THEN** aparecen los puntos ganados y "¡Combo x3!", que se desvanecen solos

#### Scenario: Tablero limpio
- **WHEN** una colocación deja el tablero vacío
- **THEN** aparece "¡Tablero limpio!" junto a los puntos ganados

#### Scenario: Colocación sin líneas
- **WHEN** una colocación no elimina líneas ni da puntos de fantasía
- **THEN** no aparece ningún texto flotante

#### Scenario: Romper un Golem
- **WHEN** una colocación rompe un Golem agrietado
- **THEN** aparece "+150" junto a la celda donde estaba el Golem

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

### Requirement: Previsualización de hechizos
Mientras se arrastra un hechizo sobre una celda donde se puede usar, SHALL resaltarse la zona a la que afectará: el 3x3 de la Bomba, la fila o columna del Rayo, todas las criaturas en el caso de la Escarcha, o la criatura de Purificar. Sobre una celda donde no se puede usar no SHALL resaltarse nada.

#### Scenario: Arrastrar la Bomba
- **WHEN** el jugador arrastra la Bomba sobre la celda (4,4)
- **THEN** se resaltan las celdas de (3,3) a (5,5)

#### Scenario: Purificar sobre una celda vacía
- **WHEN** el jugador arrastra Purificar sobre una celda sin criatura
- **THEN** no se resalta nada

### Requirement: Golpes visibles
En el modo fantasía, cada golpe a una criatura o a la piedra que no la vence SHALL verse con una animación breve, y su nuevo estado (por ejemplo, agrietado) SHALL quedar visible en su celda.

#### Scenario: Golem agrietado
- **WHEN** una línea golpea a un Golem intacto
- **THEN** el Golem se sacude brevemente y desde entonces se ve agrietado
