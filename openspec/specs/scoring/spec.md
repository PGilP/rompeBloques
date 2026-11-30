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
La zona superior SHALL mostrar la puntuación actual y el récord, actualizados tras cada colocación. Cuando la racha sea 2 o más, SHALL mostrar también la racha actual.

#### Scenario: Actualización tras colocar
- **WHEN** el jugador coloca una pieza
- **THEN** el marcador muestra la nueva puntuación

#### Scenario: Racha visible
- **WHEN** la racha llega a 2
- **THEN** el marcador muestra la racha "x2"

### Requirement: Récord
Cada modo SHALL tener su propio récord: el del modo clásico y el del modo con giro. El récord de un modo SHALL ser la puntuación más alta alcanzada en partidas de ese modo. Cuando la puntuación actual lo supera, el récord SHALL actualizarse al momento. El marcador, la pantalla de fin de partida y el aviso de "¡Nuevo récord!" SHALL usar el récord del modo de la partida. Los puntos de cada colocación SHALL calcularse igual en los dos modos.

#### Scenario: Superar el récord
- **WHEN** el récord es 1000 y la puntuación pasa a 1050
- **THEN** el marcador muestra 1050 como récord

#### Scenario: Récords independientes
- **WHEN** el récord del modo clásico es 2000, el del modo con giro es 500 y el jugador termina una partida con giro con 900 puntos
- **THEN** el récord del modo con giro pasa a 900, la pantalla de fin de partida muestra "¡Nuevo récord!" y el récord del modo clásico sigue en 2000

### Requirement: Puntuación en el fin de partida
La pantalla de fin de partida SHALL mostrar la puntuación final y el récord, y un aviso de "¡Nuevo récord!" si la partida lo superó.

#### Scenario: Partida con récord
- **WHEN** termina una partida cuya puntuación superó el récord anterior
- **THEN** la pantalla de fin de partida muestra la puntuación, el récord y "¡Nuevo récord!"

#### Scenario: Partida sin récord
- **WHEN** termina una partida sin superar el récord anterior
- **THEN** la pantalla muestra la puntuación y el récord, sin el aviso

### Requirement: Reinicio de puntuación
Al empezar una partida nueva, la puntuación y la racha SHALL volver a 0, y el récord SHALL mantenerse.

#### Scenario: Jugar otra vez
- **WHEN** el jugador empieza una partida nueva tras terminar otra con 800 puntos
- **THEN** la puntuación y la racha son 0 y el récord es al menos 800
