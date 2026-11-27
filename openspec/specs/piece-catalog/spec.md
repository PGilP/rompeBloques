# piece-catalog Specification

## Purpose

Define el conjunto fijo de piezas del juego, su forma y su color, y establece que las piezas nunca se rotan.

## Requirements

### Requirement: Conjunto de piezas
El juego SHALL ofrecer exactamente estas 35 piezas, contando cada orientación como una pieza distinta: punto 1x1 (1); líneas de 2, 3, 4 y 5 celdas en horizontal y vertical (8); cuadrados 2x2 y 3x3 (2); esquina de 3 celdas (4 orientaciones); L grande de 5 celdas en 3x3 (4); L de 4 celdas (8); T de 4 celdas (4); S/Z de 4 celdas (4).

#### Scenario: Inventario completo
- **WHEN** se consulta el catálogo de piezas
- **THEN** contiene 35 piezas distintas y ninguna forma está repetida

#### Scenario: Piezas conectadas
- **WHEN** se examina cualquier pieza del catálogo
- **THEN** todas sus celdas están conectadas por un lado con al menos otra celda de la pieza (salvo el punto 1x1)

### Requirement: Sin rotación
Las piezas SHALL colocarse siempre con la orientación con la que aparecen. El jugador no SHALL tener ninguna forma de rotarlas.

#### Scenario: Tocar una pieza
- **WHEN** el jugador toca una pieza de la bandeja sin arrastrarla
- **THEN** la pieza mantiene su orientación

### Requirement: Color de las piezas
Cada pieza SHALL tener un color según su familia (punto, línea, cuadrado, esquina, L, T, S/Z). Sus celdas SHALL conservar ese color al quedar colocadas en el tablero.

#### Scenario: Celdas colocadas conservan el color
- **WHEN** el jugador coloca una pieza T en el tablero
- **THEN** las celdas que ocupa se muestran con el color de la familia T
