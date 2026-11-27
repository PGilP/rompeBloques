# Spec Delta

## Purpose

Define cómo arranca la aplicación y cómo se reparte la pantalla de juego en vertical, adaptándose a distintos tamaños de móvil.

## ADDED Requirements

### Requirement: Pantalla inicial
La aplicación SHALL abrir directamente la pantalla de juego al iniciarse.

#### Scenario: Primer arranque
- **WHEN** el usuario inicia la aplicación
- **THEN** se muestra la pantalla de juego con la cuadrícula de 8x8 celdas vacías

### Requirement: Orientación vertical
La aplicación SHALL mostrarse siempre en orientación vertical (retrato).

#### Scenario: Pantalla en vertical
- **WHEN** la aplicación está en marcha
- **THEN** la pantalla de juego se muestra en vertical, más alta que ancha

### Requirement: Zonas de la pantalla de juego
La pantalla de juego SHALL tener tres zonas de arriba abajo: marcador, cuadrícula y bandeja de piezas.

#### Scenario: Distribución vertical
- **WHEN** se muestra la pantalla de juego
- **THEN** el marcador está encima de la cuadrícula y la bandeja de piezas debajo, sin solaparse

### Requirement: Cuadrícula cuadrada adaptada al ancho
La cuadrícula SHALL ser siempre cuadrada, ocupar casi todo el ancho de la pantalla con un margen lateral y no deformarse en ninguna proporción de pantalla.

#### Scenario: Móvil alargado
- **WHEN** la pantalla tiene una proporción 9:20
- **THEN** la cuadrícula sigue siendo cuadrada, con todas las celdas del mismo tamaño, y las tres zonas caben en pantalla

#### Scenario: Móvil corto
- **WHEN** la pantalla tiene una proporción 9:16
- **THEN** la cuadrícula sigue siendo cuadrada y las tres zonas caben en pantalla sin recortes

### Requirement: Uso con ratón en escritorio
En escritorio, el ratón SHALL comportarse como un dedo, para poder probar el juego en el PC.

#### Scenario: Pulsar con el ratón
- **WHEN** el usuario hace clic y arrastra con el ratón en la ventana del juego
- **THEN** el juego lo recibe como un toque y arrastre táctil
