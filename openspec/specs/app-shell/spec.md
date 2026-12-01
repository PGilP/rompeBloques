# app-shell Specification

## Purpose

Define cómo arranca la aplicación y cómo se reparte la pantalla de juego en vertical, adaptándose a distintos tamaños de móvil.

## Requirements

### Requirement: Pantalla inicial
La aplicación SHALL abrir el menú principal al iniciarse.

#### Scenario: Primer arranque
- **WHEN** el usuario inicia la aplicación
- **THEN** se muestra el menú principal

### Requirement: Orientación vertical
La aplicación SHALL mostrarse siempre en orientación vertical (retrato).

#### Scenario: Pantalla en vertical
- **WHEN** la aplicación está en marcha
- **THEN** la pantalla de juego se muestra en vertical, más alta que ancha

### Requirement: Zonas de la pantalla de juego
La pantalla de juego SHALL tener cuatro zonas de arriba abajo: cabecera (récord a la izquierda y pausa a la derecha), puntuación actual, cuadrícula y bandeja de piezas. Ni la cabecera ni la bandeja SHALL ir dentro de un panel: se dibujan directamente sobre el fondo. La cabecera SHALL respetar la zona segura de la pantalla.

#### Scenario: Distribución vertical
- **WHEN** se muestra la pantalla de juego
- **THEN** la cabecera está arriba, la puntuación justo encima de la cuadrícula y la bandeja de piezas debajo, sin solaparse

#### Scenario: Pantalla con notch
- **WHEN** el móvil tiene un notch en la parte de arriba
- **THEN** la corona del récord y el botón de pausa quedan por debajo del notch y se pueden tocar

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
