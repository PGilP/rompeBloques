# art-styles Specification

## Purpose

Define los estilos artísticos del juego, cómo cambian al vaciar el tablero, cómo se desbloquean y con qué estilo empieza cada partida.

## Requirements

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

### Requirement: Iconos de cada estilo
Cada uno de los 5 estilos SHALL dibujar a su manera, por código, los iconos de la interfaz: corona, pausa, seguir (play), leyenda (libro), casa y jugar otra vez (flecha circular). En cada estilo los iconos SHALL leerse con claridad sobre su fondo y SHALL cambiar al cambiar el estilo.

#### Scenario: Corona en cada estilo
- **WHEN** se muestra la cabecera con cada uno de los 5 estilos
- **THEN** la corona se dibuja con el aspecto de ese estilo y se reconoce como una corona

#### Scenario: Cambio de estilo en la partida
- **WHEN** el tablero se vacía y el juego pasa a otro estilo
- **THEN** la corona y el icono de pausa pasan a dibujarse con el nuevo estilo

### Requirement: Color de botón de cada estilo
Cada uno de los 5 estilos SHALL definir su propio color de botón, que usan todos los botones del juego (menú, pausa y fin de partida). Ese color SHALL encajar con el estilo, SHALL contrastar con su fondo y con el texto del botón, y en Neón, Pixel art y Madera SHALL ser distinto entre los tres.

#### Scenario: Botones de Neón
- **WHEN** se muestra el menú con el estilo Neón
- **THEN** "Jugar" se ve con un color de neón (magenta), no amarillo

#### Scenario: Colores distintos
- **WHEN** se muestra el menú con Neón, con Pixel art y con Madera
- **THEN** los botones de los tres estilos tienen colores distintos entre sí

#### Scenario: Texto legible
- **WHEN** se muestra cualquier botón con cualquiera de los 5 estilos
- **THEN** su texto y su icono se leen con claridad sobre el color del botón

#### Scenario: Cambio de estilo en la partida
- **WHEN** el tablero se vacía y el juego pasa a otro estilo
- **THEN** el botón de pausa pasa a usar el color de botón del nuevo estilo
