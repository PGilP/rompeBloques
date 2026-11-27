# piece-generation Specification

## Purpose

Define cómo se eligen al azar las piezas de cada tanda, favoreciendo las pequeñas cuando el tablero está lleno para que las partidas no sean injustas.

## Requirements

### Requirement: Tandas de 3 piezas
Cada tanda SHALL contener 3 piezas elegidas al azar del catálogo, de forma independiente (se pueden repetir).

#### Scenario: Nueva tanda
- **WHEN** se genera una tanda
- **THEN** contiene exactamente 3 piezas del catálogo

### Requirement: Todas las piezas son posibles
Cualquier pieza del catálogo SHALL tener una probabilidad mayor que cero de aparecer, esté como esté el tablero.

#### Scenario: Tablero casi lleno
- **WHEN** el tablero tiene 60 celdas ocupadas y se generan muchas tandas
- **THEN** sigue siendo posible que aparezca el cuadrado 3x3

### Requirement: Pesos según lo lleno que está el tablero
La probabilidad de las piezas pequeñas (3 celdas o menos) SHALL aumentar y la de las grandes (5 celdas o más) SHALL disminuir a medida que aumentan las celdas ocupadas.

#### Scenario: Comparación vacío frente a lleno
- **WHEN** se generan 10.000 piezas con el tablero vacío y otras 10.000 con 48 celdas ocupadas
- **THEN** la proporción de piezas pequeñas es claramente mayor con el tablero ocupado y la de piezas grandes claramente menor

### Requirement: Familias equilibradas
Una familia de piezas no SHALL aparecer más a menudo solo por tener más orientaciones. Con el tablero vacío, cada familia SHALL tener aproximadamente la misma probabilidad total que las demás de su tamaño.

#### Scenario: L de 4 celdas frente a T
- **WHEN** se generan 10.000 piezas con el tablero vacío
- **THEN** la familia L de 4 celdas (8 orientaciones) y la familia T (4 orientaciones) aparecen un número de veces parecido

### Requirement: Sin garantía de que quepan
El generador no SHALL garantizar que las piezas generadas quepan en el tablero. Que no quepan es lo que permite el fin de partida.

#### Scenario: Tanda que no cabe
- **WHEN** el tablero está muy lleno
- **THEN** puede generarse una tanda en la que ninguna pieza cabe
