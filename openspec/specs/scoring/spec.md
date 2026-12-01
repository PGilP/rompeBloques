# scoring Specification

## Purpose

Define cómo se ganan puntos en una partida (celdas, líneas, racha y tablero vacío), cómo se lleva el récord y cómo se muestra todo al jugador.

## Requirements

### Requirement: Puntos por celda colocada
Cada pieza colocada SHALL sumar 1 punto por cada celda de la pieza.

#### Scenario: Pieza sin líneas
- **WHEN** el jugador coloca una pieza de 4 celdas que no completa ninguna línea
- **THEN** la puntuación aumenta en 4

### Requirement: Puntos por líneas eliminadas
Al eliminar líneas, la puntuación SHALL aumentar en 10 × celdas eliminadas × líneas eliminadas a la vez × multiplicador de racha. Estos puntos se suman a los de las celdas colocadas.

#### Scenario: Una fila sin racha previa
- **WHEN** con la racha a 0 el jugador coloca una pieza de 3 celdas que completa una fila
- **THEN** la puntuación aumenta en 83 (3 + 10 × 8 × 1 × 1)

#### Scenario: Fila y columna a la vez
- **WHEN** con la racha a 0 el jugador coloca una pieza de 1 celda que completa una fila y una columna
- **THEN** la puntuación aumenta en 301 (1 + 10 × 15 × 2 × 1)

### Requirement: Racha
La racha SHALL empezar en 0 y subir en 1 con cada colocación que elimine al menos una línea. El multiplicador es el valor de la racha tras esa subida. La racha SHALL volver a 0 cuando se hacen 3 colocaciones seguidas sin eliminar líneas.

#### Scenario: Dos colocaciones seguidas con líneas
- **WHEN** con la racha a 1 el jugador coloca una pieza de 2 celdas que completa dos filas
- **THEN** la racha pasa a 2 y la puntuación aumenta en 642 (2 + 10 × 16 × 2 × 2)

#### Scenario: Dos fallos no rompen la racha
- **WHEN** con la racha a 2 el jugador hace 2 colocaciones sin líneas y en la tercera completa una fila
- **THEN** la racha pasa a 3

#### Scenario: Tres fallos rompen la racha
- **WHEN** con la racha a 2 el jugador hace 3 colocaciones seguidas sin eliminar líneas
- **THEN** la racha vuelve a 0

### Requirement: Premio por tablero vacío
Si tras eliminar líneas el tablero queda completamente vacío, la puntuación SHALL aumentar en 500 puntos adicionales, sin multiplicador.

#### Scenario: Vaciar el tablero
- **WHEN** una colocación elimina líneas y deja las 64 celdas vacías
- **THEN** la puntuación aumenta en los puntos de celdas y líneas más 500

### Requirement: Marcador
La cabecera SHALL mostrar el récord con el icono de una corona en lugar de la palabra "Récord". La puntuación actual SHALL mostrarse en grande justo encima del tablero. Los dos SHALL actualizarse tras cada colocación. Cuando la racha sea 2 o más, SHALL mostrarse también la racha actual debajo de la puntuación.

#### Scenario: Actualización tras colocar
- **WHEN** el jugador coloca una pieza
- **THEN** el marcador muestra la nueva puntuación

#### Scenario: Récord con corona
- **WHEN** se muestra la pantalla de juego con un récord de 1234
- **THEN** la cabecera muestra la corona y "1234", sin la palabra "Récord"

#### Scenario: Racha visible
- **WHEN** la racha llega a 2
- **THEN** el marcador muestra la racha "x2"

### Requirement: Récord
Cada combinación de modos SHALL tener su propio récord: clásico, con giro, fantasía y fantasía con giro. El récord de una combinación SHALL ser la puntuación más alta alcanzada en partidas de esa combinación. Cuando la puntuación actual lo supera, el récord SHALL actualizarse al momento. El marcador, la pantalla de fin de partida y el aviso de "¡Nuevo récord!" SHALL usar el récord de la combinación de la partida. Los puntos de cada colocación SHALL calcularse igual en los dos modos sin fantasía.

#### Scenario: Superar el récord
- **WHEN** el récord es 1000 y la puntuación pasa a 1050
- **THEN** el marcador muestra 1050 como récord

#### Scenario: Récords independientes
- **WHEN** el récord del modo clásico es 2000, el del modo con giro es 500 y el jugador termina una partida con giro con 900 puntos
- **THEN** el récord del modo con giro pasa a 900, la pantalla de fin de partida muestra "¡Nuevo récord!" y el récord del modo clásico sigue en 2000

#### Scenario: Récord de fantasía
- **WHEN** el récord de fantasía sin giro es 3000, el de fantasía con giro es 1000 y el jugador termina una partida de fantasía con giro con 1500 puntos
- **THEN** el récord de fantasía con giro pasa a 1500 y el de fantasía sin giro sigue en 3000

### Requirement: Puntuación en el fin de partida
La pantalla de fin de partida SHALL mostrar la puntuación final, contando desde 0 hasta su valor, y el récord con el icono de la corona. Si la partida superó el récord, SHALL mostrar el aviso "¡Nuevo récord!" y la corona SHALL aparecer con un destello.

#### Scenario: Partida con récord
- **WHEN** termina una partida cuya puntuación superó el récord anterior
- **THEN** la pantalla de fin de partida muestra la puntuación, la corona con el récord, el destello y "¡Nuevo récord!"

#### Scenario: Partida sin récord
- **WHEN** termina una partida sin superar el récord anterior
- **THEN** la pantalla muestra la puntuación y la corona con el récord, sin el aviso ni el destello

### Requirement: Reinicio de puntuación
Al empezar una partida nueva, la puntuación y la racha SHALL volver a 0, y el récord SHALL mantenerse.

#### Scenario: Jugar otra vez
- **WHEN** el jugador empieza una partida nueva tras terminar otra con 800 puntos
- **THEN** la puntuación y la racha son 0 y el récord es al menos 800

### Requirement: Puntos de fantasía
En el modo fantasía, los puntos por golpear o vencer criaturas y piedra, por abrir Cofres y por hechizos sobrantes SHALL sumarse aparte de los puntos de líneas, sin multiplicador de racha y sin el multiplicador de las runas de Oro. Los valores de cada uno son los definidos en las capacidades `fantasy-creatures` y `fantasy-spells`.

#### Scenario: Golem con racha
- **WHEN** con la racha a 3 una colocación elimina una fila y rompe un Golem agrietado
- **THEN** la fila suma sus puntos con el multiplicador x3 y el Golem suma 150 puntos sin multiplicar

### Requirement: Puntos de líneas en el modo fantasía
En el modo fantasía, los puntos de líneas SHALL calcularse igual que en los demás modos, contando solo las filas y columnas completadas y sus celdas. Las celdas con criatura o piedra de esas líneas SHALL contar como celdas eliminadas aunque solo reciban un golpe. Las celdas eliminadas por hechizos o por runas fuera de esas líneas no SHALL sumar puntos de líneas.

#### Scenario: Fila con un Golem
- **WHEN** con la racha a 0 una pieza de 3 celdas completa una fila que contiene un Golem intacto
- **THEN** la fila suma 83 puntos (3 + 10 × 8 × 1 × 1) y el Golem, agrietado, 50 más

#### Scenario: Columna de la Cruz
- **WHEN** una fila completada activa una runa Cruz que elimina su columna
- **THEN** solo la fila suma puntos de líneas

### Requirement: Hechizos y racha
Usar un hechizo no SHALL subir la racha ni contar como colocación sin líneas para romperla. Si en esa colocación se eliminan líneas completas, la racha SHALL subir como en cualquier colocación que elimina líneas.

#### Scenario: Bomba sin líneas
- **WHEN** con la racha a 2 y 2 colocaciones seguidas sin líneas, el jugador usa una Bomba que no deja ninguna línea completa
- **THEN** la racha sigue en 2

### Requirement: Animación de la puntuación
Al ganar puntos, la puntuación actual SHALL subir contando desde el valor anterior hasta el nuevo en menos de 0,5 segundos y dar un salto breve, mayor cuantos más puntos se ganen en la jugada. La animación no SHALL retrasar el juego: se puede seguir colocando mientras cuenta.

#### Scenario: Sumar puntos
- **WHEN** la puntuación es 100 y una jugada suma 50 puntos
- **THEN** el número pasa por valores intermedios hasta mostrar 150 y da un salto

#### Scenario: Salto proporcional
- **WHEN** una jugada suma 10 puntos y otra suma 200
- **THEN** el salto de la segunda es mayor que el de la primera

#### Scenario: Jugar durante la cuenta
- **WHEN** el jugador coloca otra pieza antes de que termine de contar
- **THEN** la pieza se coloca y el número sigue contando hasta la puntuación final

### Requirement: Corona al batir el récord
Cuando durante la partida la puntuación supere un récord anterior mayor que 0, la corona de la cabecera SHALL brillar un momento y SHALL mostrarse una corona junto a la puntuación actual durante el resto de la partida. Si el récord anterior era 0, no SHALL mostrarse la corona junto a la puntuación.

#### Scenario: Batir el récord
- **WHEN** el récord es 1000 y la puntuación pasa a 1050
- **THEN** la corona de la cabecera brilla y aparece una corona junto a la puntuación

#### Scenario: Sin récord anterior
- **WHEN** es la primera partida de la combinación de modos (récord 0) y el jugador gana puntos
- **THEN** no aparece la corona junto a la puntuación

#### Scenario: Partida nueva
- **WHEN** el jugador empieza una partida nueva tras batir el récord
- **THEN** la puntuación vuelve a 0 sin corona
