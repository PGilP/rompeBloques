# game-session Specification

## Purpose

Define el ciclo de vida de una partida: cómo empieza, cuándo termina porque no caben las piezas y cómo se vuelve a jugar.

## Requirements

### Requirement: Inicio de partida
Una partida nueva SHALL empezar con el tablero vacío y una tanda nueva en la bandeja.

#### Scenario: Partida nueva
- **WHEN** empieza una partida
- **THEN** el tablero está vacío y la bandeja tiene 3 piezas

### Requirement: Fin de partida
La partida SHALL terminar cuando ninguna de las piezas que quedan en la bandeja pueda colocarse en ninguna posición del tablero. En el modo con giro, una pieza cuenta como colocable si cabe en alguna posición en cualquiera de sus orientaciones. Se comprueba tras cada colocación, después de eliminar líneas y de reponer la bandeja si toca.

#### Scenario: Ninguna pieza cabe
- **WHEN** tras una colocación ninguna de las piezas restantes de la bandeja cabe en el tablero
- **THEN** la partida termina

#### Scenario: Al menos una cabe
- **WHEN** tras una colocación al menos una pieza de la bandeja cabe en algún sitio
- **THEN** la partida continúa

#### Scenario: Tanda nueva que no cabe
- **WHEN** se repone la bandeja y ninguna de las 3 piezas nuevas cabe
- **THEN** la partida termina

#### Scenario: Cabe girada
- **WHEN** en el modo con giro la única pieza de la bandeja es una línea de 4 vertical que no cabe, pero sí cabría en horizontal
- **THEN** la partida continúa

#### Scenario: Cabe girada en el modo clásico
- **WHEN** en el modo clásico la única pieza de la bandeja es una línea de 4 vertical que no cabe, aunque cabría en horizontal
- **THEN** la partida termina

### Requirement: Pantalla de fin de partida
Al terminar la partida SHALL mostrarse una pantalla de fin de partida sobre el tablero con un botón para jugar otra vez. Mientras se muestra, no SHALL poder arrastrarse ninguna pieza.

#### Scenario: Jugar otra vez
- **WHEN** el jugador pulsa "Jugar otra vez" en la pantalla de fin de partida
- **THEN** empieza una partida nueva

#### Scenario: Piezas bloqueadas
- **WHEN** se muestra la pantalla de fin de partida y el jugador intenta arrastrar una pieza
- **THEN** la pieza no se mueve
