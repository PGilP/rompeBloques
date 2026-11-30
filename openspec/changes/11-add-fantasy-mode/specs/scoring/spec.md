# Spec Delta

## ADDED Requirements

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

## MODIFIED Requirements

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
