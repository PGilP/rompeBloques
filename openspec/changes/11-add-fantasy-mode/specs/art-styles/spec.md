# Spec Delta

## ADDED Requirements

### Requirement: Aspecto de la fantasía en cada estilo
Cada uno de los 5 estilos SHALL dibujar a su manera las 4 criaturas, la piedra, los 4 hechizos y las 4 runas, todo por código. En cada estilo, cada una de esas cosas SHALL distinguirse a simple vista de las demás y de los bloques normales, y el estado visible de cada criatura (Golem agrietado, número del Reloj) SHALL leerse con claridad.

#### Scenario: Golem en Píxel
- **WHEN** aparece un Golem con el estilo Pixel art retro
- **THEN** se dibuja con el aspecto de Píxel y se distingue de un bloque normal

#### Scenario: Mismo Reloj en otro estilo
- **WHEN** el tablero cambia de estilo con un Reloj en 3
- **THEN** el Reloj pasa a dibujarse con el nuevo estilo y sigue mostrando 3

#### Scenario: Mímico distinguible
- **WHEN** hay un Cofre y un mímico en el tablero, en cualquier estilo
- **THEN** el mímico tiene un detalle que lo distingue del Cofre al fijarse

## MODIFIED Requirements

### Requirement: Catálogo de estilos
El juego SHALL tener 5 estilos artísticos: Neón, Minimalista pastel, Pixel art retro, Madera y Gominolas. Cada estilo SHALL definir el aspecto del fondo, del tablero, de las celdas vacías, de los bloques de cada familia, de los bloques de color neutro, de los textos y de los efectos.

#### Scenario: Estilos distinguibles
- **WHEN** se muestra la misma partida con cada uno de los 5 estilos
- **THEN** cada uno se reconoce a simple vista como un estilo distinto

#### Scenario: Familias distinguibles
- **WHEN** se muestra un estilo cualquiera
- **THEN** los colores de las 7 familias de piezas se distinguen entre sí y de las celdas vacías

#### Scenario: Bloque neutro distinguible
- **WHEN** en el modo fantasía hay un bloque de color neutro creado por Purificar
- **THEN** se distingue de las 7 familias y de las celdas vacías
