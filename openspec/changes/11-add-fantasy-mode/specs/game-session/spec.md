# Spec Delta

## MODIFIED Requirements

### Requirement: Fin de partida
La partida SHALL terminar cuando ninguna de las piezas que quedan en la bandeja pueda colocarse en ninguna posición del tablero. En el modo con giro, una pieza cuenta como colocable si cabe en alguna posición en cualquiera de sus orientaciones. En el modo fantasía, la partida no SHALL terminar mientras el hueco mágico tenga un hechizo que se pueda usar. Se comprueba tras cada colocación, después de eliminar líneas y de reponer la bandeja si toca.

#### Scenario: Ninguna pieza cabe
- **WHEN** tras una colocación ninguna de las piezas restantes de la bandeja cabe en el tablero
- **THEN** la partida termina

#### Scenario: Al menos una cabe
- **WHEN** tras una colocación al menos una pieza de la bandeja cabe en algún sitio
- **THEN** la partida continúa

#### Scenario: Tanda nueva que no cabe
- **WHEN** se repone la bandeja y ninguna de las 3 piezas nuevas cabe
- **THEN** la partida termina

#### Scenario: Cabe girada
- **WHEN** en el modo con giro la única pieza de la bandeja es una línea de 4 vertical que no cabe, pero sí cabría en horizontal
- **THEN** la partida continúa

#### Scenario: Cabe girada en el modo clásico
- **WHEN** en el modo clásico la única pieza de la bandeja es una línea de 4 vertical que no cabe, aunque cabría en horizontal
- **THEN** la partida termina

#### Scenario: Salvado por un hechizo
- **WHEN** en el modo fantasía ninguna pieza de la bandeja cabe, pero el hueco mágico tiene una Bomba
- **THEN** la partida continúa

#### Scenario: Purificar sin criaturas no salva
- **WHEN** en el modo fantasía ninguna pieza de la bandeja cabe, el hueco mágico tiene Purificar y no hay criaturas en el tablero
- **THEN** la partida termina
