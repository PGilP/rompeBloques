# board Specification

## Purpose

Define las reglas del tablero de 8x8: dónde se puede colocar una pieza y cómo se eliminan las filas y columnas completas.

## Requirements

### Requirement: Tablero de 8x8
El tablero SHALL tener 8 filas y 8 columnas, y SHALL estar vacío al empezar una partida.

#### Scenario: Tablero inicial
- **WHEN** empieza una partida nueva
- **THEN** las 64 celdas del tablero están vacías

### Requirement: Colocación válida
Una pieza SHALL poder colocarse en una posición solo si todas sus celdas caen dentro del tablero y sobre celdas vacías. Las celdas con criatura o piedra SHALL contar como ocupadas. Los hechizos del modo fantasía siguen sus propias reglas de colocación (ver la capacidad `fantasy-spells`).

#### Scenario: Posición libre
- **WHEN** el jugador suelta una pieza en una posición donde todas sus celdas caen sobre celdas vacías del tablero
- **THEN** la pieza queda colocada y esas celdas pasan a estar ocupadas

#### Scenario: Celda ocupada
- **WHEN** el jugador suelta una pieza en una posición donde al menos una de sus celdas cae sobre una celda ocupada
- **THEN** la pieza no se coloca y el tablero no cambia

#### Scenario: Fuera del tablero
- **WHEN** el jugador suelta una pieza en una posición donde al menos una de sus celdas queda fuera del tablero
- **THEN** la pieza no se coloca y el tablero no cambia

#### Scenario: Sobre una criatura
- **WHEN** en el modo fantasía el jugador suelta una pieza con una de sus celdas sobre un Limo
- **THEN** la pieza no se coloca y el tablero no cambia

### Requirement: Eliminación de filas y columnas completas
Tras colocar una pieza, toda fila y toda columna con sus 8 celdas ocupadas SHALL eliminarse a la vez, dejando vacías sus celdas. Las celdas con criatura o piedra que aguantan más de un golpe SHALL recibir un golpe en vez de vaciarse. El resto de celdas no se mueve.

#### Scenario: Una fila completa
- **WHEN** una pieza completa la fila 3
- **THEN** las 8 celdas de la fila 3 quedan vacías y las demás celdas no cambian de sitio

#### Scenario: Fila y columna a la vez
- **WHEN** una pieza completa a la vez la fila 2 y la columna 5
- **THEN** se vacían las 15 celdas de esa fila y esa columna, y la celda donde se cruzan cuenta una sola vez

#### Scenario: Varias filas a la vez
- **WHEN** una pieza completa a la vez las filas 6 y 7
- **THEN** se vacían las 16 celdas de ambas filas

#### Scenario: Sin líneas completas
- **WHEN** una pieza se coloca sin completar ninguna fila ni columna
- **THEN** no se elimina ninguna celda

#### Scenario: Fila con un Golem
- **WHEN** en el modo fantasía una pieza completa una fila que contiene un Golem intacto
- **THEN** se vacían las otras 7 celdas y el Golem se queda en su celda, agrietado

### Requirement: Sin gravedad
Las celdas ocupadas SHALL permanecer en su posición hasta que se eliminen. Nunca caen ni se desplazan.

#### Scenario: Celdas sobre una fila eliminada
- **WHEN** se elimina la fila 5 y había celdas ocupadas en la fila 4
- **THEN** esas celdas siguen en la fila 4
