# fantasy-runes Specification

## Purpose

Define las runas del modo fantasía (Oro, Cruz, Fuego y Tiempo): cómo llegan en las piezas, cuándo se activan, qué hace cada una y cómo provocan reacciones en cadena.

## Requirements

### Requirement: Runas en las piezas
En el modo fantasía, cada pieza nueva de la bandeja SHALL tener una probabilidad de 1 entre 6 de llevar una runa en una de sus celdas, elegida al azar. Una pieza SHALL llevar como mucho una runa. Los tipos de runa SHALL ser igual de probables, salvo Tiempo, que solo SHALL salir si hay algún Reloj en el tablero.

#### Scenario: Sin Relojes no hay Tiempo
- **WHEN** llega una tanda nueva y no hay ningún Reloj en el tablero
- **THEN** ninguna de sus piezas lleva una runa de Tiempo

#### Scenario: Una runa como mucho
- **WHEN** una pieza de la bandeja lleva runa
- **THEN** solo una de sus celdas muestra una runa

### Requirement: La runa se queda en su celda
Al colocar una pieza con runa, la runa SHALL quedarse en la celda del tablero donde cae esa celda de la pieza, hasta que la celda se elimine. Al girar una pieza con runa en la bandeja, la runa SHALL girar con ella y quedarse en la misma celda de la pieza.

#### Scenario: Colocar una pieza con runa
- **WHEN** el jugador coloca una T con runa en su celda central
- **THEN** la runa queda en la celda del tablero donde ha caído esa celda central

#### Scenario: Girar una pieza con runa
- **WHEN** en fantasía con giro el jugador gira una línea de 3 horizontal con la runa en su celda izquierda
- **THEN** la línea queda vertical con la runa en su celda de arriba

### Requirement: Activación de las runas
Una runa SHALL activarse cuando su celda se elimina, sea por una línea completada, por el efecto de otra runa o por un hechizo. Cada runa SHALL activarse una sola vez y desaparecer con su celda.

#### Scenario: Runa en una línea
- **WHEN** se completa una fila que contiene una runa
- **THEN** la runa se activa

#### Scenario: Runa alcanzada por una Bomba
- **WHEN** una Bomba elimina una celda con runa
- **THEN** la runa se activa

### Requirement: Runa de Oro
La runa de Oro SHALL multiplicar por 2 los puntos de líneas de la colocación en la que se activa. Si se activan varias runas de Oro en la misma colocación, sus multiplicadores SHALL acumularse. No SHALL multiplicar los puntos de criaturas ni el premio por tablero vacío.

#### Scenario: Una runa de Oro
- **WHEN** una colocación que daría 83 puntos de líneas activa una runa de Oro
- **THEN** suma 166 puntos de líneas

#### Scenario: Dos runas de Oro
- **WHEN** una colocación que daría 100 puntos de líneas activa dos runas de Oro
- **THEN** suma 400 puntos de líneas

### Requirement: Runa Cruz
La runa Cruz SHALL eliminar también la línea perpendicular que pasa por su celda: la columna si se activó por su fila, y la fila si se activó por su columna. Si se activó por otro efecto, SHALL eliminar su fila y su columna. Esa línea extra no SHALL contar como línea completada para los puntos de líneas ni para la racha.

#### Scenario: Cruz en una fila
- **WHEN** se completa la fila 3 y tiene una runa Cruz en la columna 5
- **THEN** también se elimina la columna 5

### Requirement: Runa de Fuego
La runa de Fuego SHALL eliminar las 4 celdas vecinas de la suya (arriba, abajo, izquierda y derecha) que estén dentro del tablero. A las celdas con criatura o piedra SHALL darles un golpe en vez de vaciarlas, salvo que con ese golpe queden vencidas.

#### Scenario: Fuego junto a un Golem
- **WHEN** se activa una runa de Fuego con un Golem intacto en la celda de al lado
- **THEN** el Golem queda agrietado y las demás celdas vecinas se vacían

### Requirement: Runa de Tiempo
La runa de Tiempo SHALL sumar 2 a la cuenta atrás de todos los Relojes del tablero.

#### Scenario: Ganar tiempo
- **WHEN** hay dos Relojes con cuentas de 1 y 3, y se activa una runa de Tiempo
- **THEN** sus cuentas pasan a 3 y 5

### Requirement: Reacciones en cadena
Si el efecto de una runa elimina otra celda con runa, esa runa SHALL activarse también, y así sucesivamente. En una misma colocación, cada celda SHALL eliminarse o golpearse una sola vez, de modo que una cadena siempre termina.

#### Scenario: Cruz que activa un Fuego
- **WHEN** se completa una fila con una runa Cruz y en su columna hay una runa de Fuego
- **THEN** se elimina la columna, se activa el Fuego y se eliminan sus celdas vecinas

#### Scenario: Celda alcanzada dos veces
- **WHEN** una fila completada y la columna de una Cruz pasan las dos por un Golem intacto
- **THEN** el Golem recibe un solo golpe
