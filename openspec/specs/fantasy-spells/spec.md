# fantasy-spells Specification

## Purpose

Define los hechizos del modo fantasía (Bomba, Rayo, Escarcha y Purificar): el hueco mágico donde se guardan, cómo se consiguen, dónde se pueden usar y qué hace cada uno.

## Requirements

### Requirement: Hueco mágico
En el modo fantasía, la bandeja SHALL tener, además de sus 3 huecos, un hueco mágico que guarda como mucho un hechizo. El hechizo SHALL quedarse ahí hasta que el jugador lo use, aunque pasen tandas.

#### Scenario: Guardar un hechizo
- **WHEN** el jugador consigue una Bomba y no la usa
- **THEN** la Bomba sigue en el hueco mágico después de colocar las 3 piezas de la tanda

### Requirement: Hechizo sobrante
Si el jugador consigue un hechizo cuando el hueco mágico ya tiene uno, el hechizo nuevo no SHALL guardarse y SHALL sumar 100 puntos en su lugar.

#### Scenario: Hueco ocupado
- **WHEN** el hueco mágico tiene un Rayo y el jugador abre un Cofre
- **THEN** el Rayo sigue en el hueco y se suman 100 puntos además de los del Cofre

### Requirement: Hechizo al azar
Al llegar una tanda nueva con el hueco mágico vacío, SHALL haber una probabilidad de 1 entre 10 de que aparezca en él un hechizo, elegido al azar entre los 4.

#### Scenario: Hueco lleno
- **WHEN** llega una tanda nueva y el hueco mágico ya tiene un hechizo
- **THEN** no aparece ningún hechizo al azar

### Requirement: Usar un hechizo
Un hechizo SHALL usarse arrastrándolo desde el hueco mágico hasta una celda del tablero, como una pieza de una celda. Al soltarlo en una celda válida SHALL aplicarse su efecto y el hueco mágico SHALL quedar vacío. Si se suelta en una celda no válida o fuera del tablero, SHALL volver al hueco sin efecto.

#### Scenario: Soltar fuera
- **WHEN** el jugador suelta la Bomba fuera del tablero
- **THEN** la Bomba vuelve al hueco mágico y nada cambia

### Requirement: Celdas válidas para cada hechizo
Bomba, Rayo y Escarcha SHALL poder soltarse en cualquier celda del tablero, vacía u ocupada. Purificar solo SHALL poder soltarse sobre una celda con criatura. Mientras no haya ninguna criatura en el tablero, Purificar SHALL verse atenuado.

#### Scenario: Bomba sobre celdas ocupadas
- **WHEN** el jugador suelta la Bomba sobre una celda ocupada
- **THEN** la Bomba se aplica

#### Scenario: Purificar sin criatura
- **WHEN** el jugador suelta Purificar sobre una celda sin criatura
- **THEN** Purificar vuelve al hueco mágico sin efecto

#### Scenario: Purificar atenuado
- **WHEN** el hueco mágico tiene Purificar y no hay criaturas en el tablero
- **THEN** Purificar se ve atenuado

### Requirement: Bomba
La Bomba SHALL eliminar las celdas del cuadrado de 3x3 centrado en la celda donde se suelta, sin salirse del tablero. A las celdas con criatura o piedra SHALL darles un golpe en vez de vaciarlas, salvo que con ese golpe queden vencidas.

#### Scenario: Bomba en el centro
- **WHEN** el jugador suelta la Bomba en la celda (4,4)
- **THEN** se eliminan las 9 celdas de (3,3) a (5,5)

#### Scenario: Bomba en una esquina
- **WHEN** el jugador suelta la Bomba en la celda (0,0)
- **THEN** se eliminan las 4 celdas de (0,0) a (1,1)

#### Scenario: Bomba sobre un Golem
- **WHEN** la Bomba alcanza a un Golem intacto
- **THEN** el Golem queda agrietado

### Requirement: Rayo
El Rayo SHALL eliminar la fila o la columna entera de la celda donde se suelta, según su dirección. Tocar el Rayo en el hueco mágico SHALL alternar su dirección entre horizontal y vertical, y la dirección actual SHALL verse con una flecha. Esto SHALL funcionar aunque el modo con giro esté desactivado.

#### Scenario: Cambiar la dirección
- **WHEN** el Rayo está en horizontal y el jugador lo toca sin arrastrarlo
- **THEN** pasa a vertical y la flecha lo muestra

#### Scenario: Rayo vertical
- **WHEN** el jugador suelta un Rayo vertical en la celda (2,5)
- **THEN** se elimina toda la columna 2

### Requirement: Escarcha
La Escarcha SHALL congelar todas las criaturas durante las 3 colocaciones siguientes, sin importar dónde se suelte. Usar Escarcha con otra Escarcha activa SHALL volver a contar 3 colocaciones desde ese momento.

#### Scenario: Congelar
- **WHEN** el jugador usa Escarcha
- **THEN** durante las 3 colocaciones siguientes el Limo no crece, los Relojes no bajan y no aparecen criaturas

### Requirement: Purificar
Purificar SHALL convertir la criatura de la celda donde se suelta en un bloque normal de color neutro. Ese bloque SHALL comportarse como cualquier otro bloque colocado: cuenta como ocupado y se vacía al eliminar su línea. Purificar no SHALL dar los puntos de vencer a la criatura.

#### Scenario: Purificar un Reloj
- **WHEN** el jugador suelta Purificar sobre un Reloj
- **THEN** el Reloj desaparece, su celda queda como un bloque gris normal y no se suman los puntos del Reloj

### Requirement: Efectos de los hechizos y líneas
Las celdas eliminadas por un hechizo SHALL contar como celdas eliminadas a efectos de runas. Que un hechizo vacíe celdas no SHALL contar como eliminar líneas: no suma puntos de líneas ni sube la racha. Las líneas que queden completas SHALL eliminarse en esa misma jugada, después del efecto del hechizo.

#### Scenario: Rayo y racha
- **WHEN** el jugador usa un Rayo con la racha a 2
- **THEN** la fila del Rayo se vacía sin puntos de líneas y la racha no sube por ello
