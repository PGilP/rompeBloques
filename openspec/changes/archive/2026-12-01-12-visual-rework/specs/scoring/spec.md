# Spec Delta

## ADDED Requirements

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

## MODIFIED Requirements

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

### Requirement: Puntuación en el fin de partida
La pantalla de fin de partida SHALL mostrar la puntuación final, contando desde 0 hasta su valor, y el récord con el icono de la corona. Si la partida superó el récord, SHALL mostrar el aviso "¡Nuevo récord!" y la corona SHALL aparecer con un destello.

#### Scenario: Partida con récord
- **WHEN** termina una partida cuya puntuación superó el récord anterior
- **THEN** la pantalla de fin de partida muestra la puntuación, la corona con el récord, el destello y "¡Nuevo récord!"

#### Scenario: Partida sin récord
- **WHEN** termina una partida sin superar el récord anterior
- **THEN** la pantalla muestra la puntuación y la corona con el récord, sin el aviso ni el destello
