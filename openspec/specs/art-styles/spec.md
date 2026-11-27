# art-styles Specification

## Purpose

Define los estilos artísticos del juego, cómo cambian al vaciar el tablero, cómo se desbloquean y con qué estilo empieza cada partida.

## Requirements

### Requirement: Catálogo de estilos
El juego SHALL tener 5 estilos artísticos: Neón, Minimalista pastel, Pixel art retro, Madera y Gominolas. Cada estilo SHALL definir el aspecto del fondo, del tablero, de las celdas vacías, de los bloques de cada familia, de los textos y de los efectos.

#### Scenario: Estilos distinguibles
- **WHEN** se muestra la misma partida con cada uno de los 5 estilos
- **THEN** cada uno se reconoce a simple vista como un estilo distinto

#### Scenario: Familias distinguibles
- **WHEN** se muestra un estilo cualquiera
- **THEN** los colores de las 7 familias de piezas se distinguen entre sí y de las celdas vacías

### Requirement: Estilo solo visual
Cambiar de estilo no SHALL alterar el tablero, la bandeja, la puntuación, la racha ni ninguna regla.

#### Scenario: Cambio a mitad de partida
- **WHEN** el estilo cambia durante una partida
- **THEN** el tablero, la bandeja, la puntuación y la racha son los mismos que justo antes del cambio

### Requirement: Cambio de estilo al vaciar el tablero
Cuando una colocación deja el tablero completamente vacío, el estilo SHALL cambiar a uno elegido al azar entre los otros 4, con igual probabilidad e incluyendo los bloqueados. El cambio SHALL hacerse con una transición animada de como máximo 1 segundo, sin impedir seguir jugando.

#### Scenario: Vaciar el tablero
- **WHEN** el estilo actual es Neón y el jugador vacía el tablero
- **THEN** el estilo pasa a ser uno de Pastel, Pixel, Madera o Gominolas, con una transición animada

#### Scenario: Nunca repite
- **WHEN** se vacía el tablero muchas veces seguidas
- **THEN** el estilo nuevo nunca es igual al que había justo antes

### Requirement: Desbloqueo de estilos
Al principio SHALL estar desbloqueado únicamente Neón. Un estilo SHALL quedar desbloqueado la primera vez que aparece al vaciar el tablero. Esa primera vez SHALL mostrarse el aviso "¡Nuevo estilo: <nombre>!".

#### Scenario: Primer desbloqueo
- **WHEN** solo está desbloqueado Neón y al vaciar el tablero aparece Madera
- **THEN** Madera queda desbloqueado y se muestra "¡Nuevo estilo: Madera!"

#### Scenario: Estilo ya desbloqueado
- **WHEN** al vaciar el tablero aparece un estilo ya desbloqueado
- **THEN** cambia el estilo pero no se muestra el aviso de nuevo estilo

### Requirement: Estilo inicial de la partida
Cada partida nueva SHALL empezar con el estilo seleccionado en el menú principal, que siempre es uno desbloqueado.

#### Scenario: Empezar con Gominolas
- **WHEN** el jugador tiene Gominolas desbloqueado, lo selecciona en el menú y pulsa Jugar
- **THEN** la partida empieza con el estilo Gominolas

#### Scenario: Jugar otra vez conserva la elección
- **WHEN** termina una partida en la que el estilo cambió de Pastel a Madera y el jugador pulsa "Jugar otra vez"
- **THEN** la partida nueva empieza con el estilo seleccionado en el menú (Pastel)
