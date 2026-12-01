# Spec Delta

## ADDED Requirements

### Requirement: Iconos de cada estilo
Cada uno de los 5 estilos SHALL dibujar a su manera, por código, los iconos de la interfaz: corona, pausa, seguir (play), leyenda (libro), casa y jugar otra vez (flecha circular). En cada estilo los iconos SHALL leerse con claridad sobre su fondo y SHALL cambiar al cambiar el estilo.

#### Scenario: Corona en cada estilo
- **WHEN** se muestra la cabecera con cada uno de los 5 estilos
- **THEN** la corona se dibuja con el aspecto de ese estilo y se reconoce como una corona

#### Scenario: Cambio de estilo en la partida
- **WHEN** el tablero se vacía y el juego pasa a otro estilo
- **THEN** la corona y el icono de pausa pasan a dibujarse con el nuevo estilo

## MODIFIED Requirements

### Requirement: Catálogo de estilos
El juego SHALL tener 5 estilos artísticos: Neón, Minimalista pastel, Pixel art retro, Madera y Gominolas. Cada estilo SHALL definir el aspecto del fondo, del tablero y su marco, de las celdas vacías, de los bloques de cada familia, de los bloques de color neutro, de los textos, de los iconos y de los efectos. Las celdas vacías SHALL ser más discretas que los bloques, para que el tablero se lea de un vistazo.

#### Scenario: Estilos distinguibles
- **WHEN** se muestra la misma partida con cada uno de los 5 estilos
- **THEN** cada uno se reconoce a simple vista como un estilo distinto

#### Scenario: Familias distinguibles
- **WHEN** se muestra un estilo cualquiera
- **THEN** los colores de las 7 familias de piezas se distinguen entre sí y de las celdas vacías

#### Scenario: Bloque neutro distinguible
- **WHEN** en el modo fantasía hay un bloque de color neutro creado por Purificar
- **THEN** se distingue de las 7 familias y de las celdas vacías

#### Scenario: Marco del tablero
- **WHEN** se muestra el tablero con cada uno de los 5 estilos
- **THEN** el tablero tiene un marco propio de ese estilo que lo separa del fondo
