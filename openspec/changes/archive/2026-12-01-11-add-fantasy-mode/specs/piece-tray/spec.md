# Spec Delta

## MODIFIED Requirements

### Requirement: Bandeja de tres huecos
La bandeja SHALL mostrar debajo del tablero tres huecos, cada uno con una pieza de la tanda actual o vacío si esa pieza ya se colocó. Las piezas SHALL mostrarse a menor tamaño que en el tablero. En el modo fantasía, la bandeja SHALL mostrar además el hueco mágico, distinguible de los otros tres, con su hechizo o vacío.

#### Scenario: Inicio de tanda
- **WHEN** llega una tanda nueva
- **THEN** los tres huecos muestran una pieza cada uno

#### Scenario: Bandeja de fantasía
- **WHEN** empieza una partida de fantasía
- **THEN** la bandeja muestra los tres huecos de piezas y el hueco mágico vacío

### Requirement: Una pieza a la vez
Solo SHALL poder arrastrarse una pieza a la vez. Los toques de otros dedos mientras se arrastra SHALL ignorarse. En el modo fantasía, el hechizo del hueco mágico cuenta como una pieza más a estos efectos.

#### Scenario: Segundo dedo
- **WHEN** el jugador arrastra una pieza y toca otra con un segundo dedo
- **THEN** la segunda pieza no se mueve y la primera sigue al primer dedo

#### Scenario: Hechizo con un segundo dedo
- **WHEN** el jugador arrastra una pieza y toca el hechizo del hueco mágico con un segundo dedo
- **THEN** el hechizo no se mueve
