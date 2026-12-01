# Spec Delta

## ADDED Requirements

### Requirement: Récord del menú con corona
El récord del menú principal SHALL mostrarse con el icono de la corona seguido del número, en lugar del texto "Récord: N". La corona SHALL dibujarse con el estilo seleccionado.

#### Scenario: Récord con corona
- **WHEN** se muestra el menú con un récord de 1234
- **THEN** se ve la corona y "1234", sin la palabra "Récord"

#### Scenario: Cambiar de combinación
- **WHEN** el jugador activa "Girar piezas" y el récord con giro es 700
- **THEN** junto a la corona pasa a verse "700"

## MODIFIED Requirements

### Requirement: Volver al menú
La pantalla de juego SHALL tener un botón de pausa, dibujado como un icono de dos barras, que muestre una tarjeta de pausa con la puntuación actual y las opciones "Seguir jugando" y "Salir al menú" (y "Leyenda" en las partidas de fantasía), cada una con su icono (play, casa y libro) y su texto. La tarjeta SHALL aparecer con un fundido y un pequeño zoom. La pantalla de fin de partida SHALL tener además un botón "Menú".

#### Scenario: Pausa y seguir
- **WHEN** el jugador pulsa pausa y después "Seguir jugando"
- **THEN** vuelve a la partida exactamente como estaba

#### Scenario: Salir al menú desde la pausa
- **WHEN** el jugador pulsa pausa y después "Salir al menú"
- **THEN** se muestra el menú principal

#### Scenario: Menú desde el fin de partida
- **WHEN** el jugador pulsa "Menú" en la pantalla de fin de partida
- **THEN** se muestra el menú principal con el récord actualizado

#### Scenario: Tarjeta de pausa
- **WHEN** el jugador pulsa pausa con 5678 puntos
- **THEN** se muestra una tarjeta con "Pausa", la puntuación 5678 y los botones con su icono
