# fantasy-creatures Specification

## Purpose

Define las criaturas del modo fantasía (Golem, Limo, Reloj maldito y Cofre/mímico) y la piedra: cómo aparecen, qué hacen en cada turno, cómo se vencen y qué puntos dan.

## Requirements

### Requirement: Aparición de criaturas
Cuando la rampa indica que toca aparecer una criatura, SHALL aparecer de golpe, sin aviso previo, en una celda vacía del tablero elegida al azar. Si no hay ninguna celda vacía, no SHALL aparecer.

#### Scenario: Aparece en una celda vacía
- **WHEN** toca aparecer una criatura y hay celdas vacías
- **THEN** la criatura aparece en una de ellas y no en una celda ocupada

#### Scenario: Tablero sin huecos
- **WHEN** toca aparecer una criatura y no queda ninguna celda vacía
- **THEN** no aparece ninguna criatura

### Requirement: Las criaturas ocupan su celda
Una criatura SHALL contar como celda ocupada: no se puede colocar una pieza encima y cuenta para completar su fila y su columna. Eliminar una línea que contiene una criatura SHALL darle un golpe en vez de vaciar su celda, salvo que con ese golpe quede vencida.

#### Scenario: Ayuda a completar una línea
- **WHEN** una fila tiene 7 celdas ocupadas, una de ellas con un Golem, y el jugador ocupa la octava
- **THEN** la fila se completa y se elimina

#### Scenario: No se puede colocar encima
- **WHEN** el jugador suelta una pieza con alguna celda sobre una criatura
- **THEN** la pieza no se coloca y vuelve a su hueco

### Requirement: Golem de piedra
Un Golem SHALL aguantar 2 golpes. El primer golpe SHALL agrietarlo y su celda sigue ocupada. El segundo golpe SHALL romperlo y vaciar su celda. Agrietarlo SHALL dar 50 puntos y romperlo 150.

#### Scenario: Primer golpe
- **WHEN** se elimina una línea que contiene un Golem intacto
- **THEN** el Golem queda agrietado en su celda, las demás celdas de la línea se vacían y se suman 50 puntos

#### Scenario: Segundo golpe
- **WHEN** se elimina una línea que contiene un Golem agrietado
- **THEN** el Golem se rompe, su celda queda vacía y se suman 150 puntos

#### Scenario: Dos líneas a la vez
- **WHEN** una colocación completa la fila y la columna de un Golem intacto
- **THEN** el Golem recibe un solo golpe y queda agrietado

### Requirement: Limo
El Limo SHALL ocupar una o varias celdas. Las celdas de limo pegadas por un lado forman una mancha. Cada 3 colocaciones, cada mancha SHALL ganar una celda vacía vecina elegida al azar. Una mancha sin celdas vacías vecinas no crece. Cada celda de limo SHALL vencerse con un solo golpe y dar 20 puntos.

#### Scenario: Crece una mancha
- **WHEN** hay una mancha de limo con huecos alrededor y pasan 3 colocaciones
- **THEN** la mancha tiene una celda más, pegada a ella

#### Scenario: Dos manchas
- **WHEN** hay dos manchas de limo separadas y pasan 3 colocaciones
- **THEN** cada una crece una celda

#### Scenario: Eliminar parte del limo
- **WHEN** se elimina una fila que contiene 2 de las 4 celdas de una mancha
- **THEN** esas 2 celdas se vacían, se suman 40 puntos y las otras 2 siguen siendo limo y siguen creciendo

### Requirement: Reloj maldito
Un Reloj SHALL mostrar una cuenta atrás que empieza en 5, o en 4 a partir del nivel de amenaza 5, y baja 1 con cada colocación. Si se vence antes de llegar a 0, SHALL dar 100 puntos más 20 por cada turno que le quedaba.

#### Scenario: Cuenta atrás visible
- **WHEN** aparece un Reloj en el nivel 3 y el jugador hace 2 colocaciones
- **THEN** el Reloj muestra 3

#### Scenario: Vencer un Reloj a tiempo
- **WHEN** se elimina la línea de un Reloj al que le quedaban 3 turnos
- **THEN** el Reloj desaparece y se suman 160 puntos

### Requirement: El Reloj petrifica su fila
Cuando la cuenta de un Reloj llega a 0, todas las celdas ocupadas de su fila, incluida la del propio Reloj, SHALL convertirse en piedra. Las celdas vacías de la fila SHALL seguir vacías.

#### Scenario: Petrificar
- **WHEN** la cuenta de un Reloj llega a 0 en una fila con 5 celdas ocupadas, contando la suya
- **THEN** esas 5 celdas pasan a ser piedra y las otras 3 siguen vacías

### Requirement: Piedra
La piedra SHALL ocupar su celda, contar para completar líneas y aguantar 2 golpes antes de vaciarse. Cada golpe SHALL dar 10 puntos. La piedra no SHALL contar como criatura: no crece, no da hechizos, no es objetivo de Purificar y no muestra tarjeta.

#### Scenario: Romper piedra
- **WHEN** una fila de piedra se elimina dos veces
- **THEN** la primera vez la piedra se agrieta y la segunda se vacía, y cada golpe suma 10 puntos por celda

### Requirement: Cofre
Un Cofre SHALL vencerse con un golpe. Al vencerlo SHALL dar 50 puntos y un hechizo para el hueco mágico, elegido al azar entre los 4.

#### Scenario: Abrir un cofre
- **WHEN** se elimina la línea de un Cofre normal
- **THEN** se suman 50 puntos y aparece un hechizo en el hueco mágico

### Requirement: Mímico
Uno de cada 5 Cofres, de media, SHALL ser un mímico. Un mímico SHALL distinguirse de un Cofre normal por un detalle sutil de su dibujo. Al vencerlo no SHALL dar puntos ni hechizo: SHALL vaciar uno de los huecos de la bandeja que tengan pieza, elegido al azar. Si la bandeja queda vacía, SHALL llegar una tanda nueva.

#### Scenario: Abrir un mímico
- **WHEN** se elimina la línea de un mímico y la bandeja tiene 2 piezas
- **THEN** una de las 2 piezas desaparece de la bandeja y no se gana ningún hechizo

#### Scenario: Mordisco a la última pieza
- **WHEN** se abre un mímico y en la bandeja solo quedaba una pieza
- **THEN** esa pieza desaparece y llega una tanda nueva

### Requirement: Escarcha detiene a las criaturas
Mientras dure el efecto de Escarcha, el Limo no SHALL crecer, los Relojes no SHALL bajar su cuenta y no SHALL aparecer criaturas nuevas. Las criaturas SHALL seguir pudiendo golpearse y vencerse.

#### Scenario: Reloj congelado
- **WHEN** hay Escarcha activa y el jugador hace una colocación
- **THEN** la cuenta de los Relojes no baja
