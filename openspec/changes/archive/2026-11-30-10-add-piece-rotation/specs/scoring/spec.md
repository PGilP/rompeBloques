# Spec Delta

## MODIFIED Requirements

### Requirement: Récord
Cada modo SHALL tener su propio récord: el del modo clásico y el del modo con giro. El récord de un modo SHALL ser la puntuación más alta alcanzada en partidas de ese modo. Cuando la puntuación actual lo supera, el récord SHALL actualizarse al momento. El marcador, la pantalla de fin de partida y el aviso de "¡Nuevo récord!" SHALL usar el récord del modo de la partida. Los puntos de cada colocación SHALL calcularse igual en los dos modos.

#### Scenario: Superar el récord
- **WHEN** el récord es 1000 y la puntuación pasa a 1050
- **THEN** el marcador muestra 1050 como récord

#### Scenario: Récords independientes
- **WHEN** el récord del modo clásico es 2000, el del modo con giro es 500 y el jugador termina una partida con giro con 900 puntos
- **THEN** el récord del modo con giro pasa a 900, la pantalla de fin de partida muestra "¡Nuevo récord!" y el récord del modo clásico sigue en 2000
