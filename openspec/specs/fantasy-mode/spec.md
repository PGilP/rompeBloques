# fantasy-mode Specification

## Purpose

Define el modo fantasía: cómo se activa y se combina con el giro, cómo crece la dificultad, en qué orden se resuelve cada jugada y cómo se presentan al jugador las cosas nuevas que aparecen.

## Requirements

### Requirement: Activación del modo fantasía
Una partida SHALL jugarse en modo fantasía cuando empieza con el interruptor "Modo fantasía" activado. El modo fantasía SHALL poder combinarse con el modo con giro. Las partidas sin fantasía SHALL jugarse exactamente igual que sin este cambio: sin criaturas, hechizos, runas ni hueco mágico.

#### Scenario: Partida de fantasía
- **WHEN** el jugador empieza una partida con "Modo fantasía" activado
- **THEN** pueden aparecer criaturas, hechizos y runas, y la bandeja muestra el hueco mágico

#### Scenario: Fantasía con giro
- **WHEN** el jugador empieza una partida con "Modo fantasía" y "Girar piezas" activados
- **THEN** hay criaturas, hechizos y runas, y tocar una pieza la gira

#### Scenario: Partida sin fantasía
- **WHEN** el jugador empieza una partida con "Modo fantasía" desactivado
- **THEN** no aparece ninguna criatura, hechizo ni runa, y no hay hueco mágico

### Requirement: Colocaciones
En el modo fantasía, una colocación SHALL ser cualquier jugada que use una pieza de la bandeja o el hechizo del hueco mágico. Girar una pieza o cambiar la dirección del Rayo no SHALL contar como colocación. Las colocaciones SHALL contarse desde el inicio de la partida y marcan el ritmo de la rampa y de las criaturas.

#### Scenario: Usar un hechizo cuenta
- **WHEN** el jugador usa el hechizo del hueco mágico
- **THEN** cuenta como una colocación más

#### Scenario: Girar no cuenta
- **WHEN** el jugador gira una pieza en una partida de fantasía con giro
- **THEN** el número de colocaciones no cambia

### Requirement: Rampa de dificultad
El nivel de amenaza SHALL empezar en 1 y subir 1 cada 15 colocaciones. Cada nivel SHALL fijar cada cuántas colocaciones aparece una criatura: 6 en el nivel 1, 5 en el 2, 4 en el 3 y 3 a partir del 4. A partir del nivel 5, algunas apariciones SHALL ser de 2 criaturas a la vez.

#### Scenario: Principio de partida
- **WHEN** se llevan 6 colocaciones en una partida de fantasía nueva
- **THEN** ha aparecido una criatura

#### Scenario: Nivel 4
- **WHEN** se llevan entre 45 y 59 colocaciones
- **THEN** aparece una criatura cada 3 colocaciones

### Requirement: Presentación gradual de las criaturas
Las criaturas posibles SHALL depender del nivel de amenaza: en el nivel 1 solo Golem y Cofre; en el nivel 2 también Limo; desde el nivel 3, también Reloj.

#### Scenario: Sin Relojes al principio
- **WHEN** el nivel de amenaza es 1 o 2
- **THEN** no aparece ningún Reloj

#### Scenario: Limo en el nivel 2
- **WHEN** el nivel de amenaza es 2
- **THEN** pueden aparecer Golems, Cofres y Limos

### Requirement: Cofre garantizado
Entre cada 4 criaturas que aparecen seguidas, al menos una SHALL ser un Cofre (normal o mímico).

#### Scenario: Racha sin cofres
- **WHEN** las 3 últimas criaturas que han aparecido no eran Cofres
- **THEN** la siguiente criatura que aparece es un Cofre

### Requirement: Solo las jugadas del jugador eliminan líneas
En el modo fantasía, las filas y columnas completas SHALL eliminarse solo como resultado de una colocación del jugador. Si una fila o columna queda completa por un efecto de las criaturas, SHALL eliminarse en la siguiente colocación, junto con las líneas que complete esa colocación.

#### Scenario: El Limo completa una fila
- **WHEN** el Limo crece hasta la última celda vacía de una fila
- **THEN** la fila no se elimina hasta la siguiente colocación del jugador

#### Scenario: Se elimina en la jugada siguiente
- **WHEN** hay una fila completa por el Limo y el jugador coloca una pieza en otro sitio
- **THEN** esa fila se elimina y puntúa como parte de esa colocación

### Requirement: Orden de una jugada
Cada colocación en el modo fantasía SHALL resolverse en este orden: colocar la pieza o aplicar el hechizo; eliminar líneas y resolver los golpes, las runas y las cadenas; sumar los puntos; turno de las criaturas; aparición de criaturas nuevas; reponer la bandeja; comprobar el fin de partida.

#### Scenario: Una criatura nueva no se golpea en su turno
- **WHEN** una colocación elimina una fila y a continuación aparece una criatura en esa misma fila
- **THEN** la criatura no recibe ningún golpe de esa eliminación

#### Scenario: Las criaturas actúan después de los golpes
- **WHEN** una colocación elimina la línea de un Reloj al que le quedaba 1 turno
- **THEN** el Reloj se vence antes de bajar su cuenta, y no petrifica su fila

### Requirement: Animación paso a paso
Cuando una colocación provoca varios efectos encadenados (líneas, runas, golpes, hechizos y criaturas), el juego SHALL mostrarlos en el orden en que ocurren, uno detrás de otro. La animación no SHALL impedir empezar la siguiente jugada.

#### Scenario: Cadena de runas
- **WHEN** una fila con una runa Cruz se elimina y su columna contiene una runa Fuego
- **THEN** se ve primero la fila, luego la columna de la Cruz y después el fuego en las celdas vecinas

### Requirement: Tarjetas de la primera vez
La primera vez que aparece en una partida cada tipo de criatura, hechizo o runa, SHALL mostrarse una tarjeta breve con su nombre, su dibujo y lo que hace. La tarjeta SHALL cerrarse con un toque. Una vez vista, la tarjeta de ese tipo no SHALL volver a mostrarse, ni en esa partida ni en las siguientes.

#### Scenario: Primer Reloj
- **WHEN** aparece un Reloj por primera vez
- **THEN** se muestra una tarjeta que explica que hay que eliminarlo antes de que su cuenta llegue a 0

#### Scenario: Segundo Reloj
- **WHEN** aparece un Reloj y su tarjeta ya se vio antes
- **THEN** no se muestra ninguna tarjeta

#### Scenario: Cerrar la tarjeta
- **WHEN** hay una tarjeta en pantalla y el jugador la toca
- **THEN** la tarjeta se cierra y la partida sigue

### Requirement: Leyenda del modo fantasía
El juego SHALL tener una leyenda que muestre, con su dibujo, su nombre y lo que hace, todas las casillas especiales del modo fantasía: las 4 criaturas, el mímico, la piedra, los 4 hechizos y las 4 runas. La leyenda SHALL mostrarlas todas, aunque el jugador aún no haya visto alguna. SHALL poder abrirse desde el menú principal con el modo fantasía activado y desde el menú de pausa de las partidas de fantasía, y SHALL cerrarse con un botón que devuelve a donde estaba el jugador.

#### Scenario: Abrir la leyenda desde el menú
- **WHEN** con el interruptor "Modo fantasía" activado, el jugador pulsa "Leyenda" en el menú principal
- **THEN** se ven las 14 casillas especiales con su dibujo, su nombre y lo que hacen

#### Scenario: Menú sin fantasía
- **WHEN** el interruptor "Modo fantasía" está apagado
- **THEN** el menú principal no muestra el botón "Leyenda"

#### Scenario: Abrir la leyenda en una partida
- **WHEN** en una partida de fantasía el jugador abre la pausa y pulsa "Leyenda"
- **THEN** se ve la leyenda y, al cerrarla, vuelve a la pausa con la partida intacta

#### Scenario: Partida sin fantasía
- **WHEN** el jugador abre la pausa en una partida sin fantasía
- **THEN** la pausa no muestra el botón "Leyenda"
