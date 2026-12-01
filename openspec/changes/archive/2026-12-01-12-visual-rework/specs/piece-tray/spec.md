# Spec Delta

## MODIFIED Requirements

### Requirement: Bandeja de tres huecos
La bandeja SHALL mostrar debajo del tablero tres huecos, cada uno con una pieza de la tanda actual o vacío si esa pieza ya se colocó. Las piezas SHALL mostrarse a menor tamaño que en el tablero, directamente sobre el fondo (sin panel) y con una sombra suave debajo. En el modo fantasía, la bandeja SHALL mostrar además el hueco mágico como un círculo, distinguible de los otros tres, con su hechizo o vacío; cuando guarda un hechizo, el círculo SHALL tener un aura que late.

#### Scenario: Inicio de tanda
- **WHEN** llega una tanda nueva
- **THEN** los tres huecos muestran una pieza cada uno

#### Scenario: Bandeja de fantasía
- **WHEN** empieza una partida de fantasía
- **THEN** la bandeja muestra los tres huecos de piezas y el hueco mágico vacío, como un círculo tenue

#### Scenario: Hechizo guardado
- **WHEN** el hueco mágico guarda un hechizo
- **THEN** el círculo muestra el hechizo y un aura que late
