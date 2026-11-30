# Spec Delta

## MODIFIED Requirements

### Requirement: Sin rotación
En el modo clásico, las piezas SHALL colocarse siempre con la orientación con la que aparecen y el jugador no SHALL tener ninguna forma de rotarlas. Solo en el modo con giro el jugador SHALL poder girarlas (ver la capacidad `piece-tray`). Girar una pieza SHALL dar siempre otra pieza del catálogo de la misma familia y el mismo número de celdas, y girarla 4 veces SHALL devolver la pieza original.

#### Scenario: Tocar una pieza
- **WHEN** en el modo clásico el jugador toca una pieza de la bandeja sin arrastrarla
- **THEN** la pieza mantiene su orientación

#### Scenario: Giro dentro del catálogo
- **WHEN** se gira 90° en sentido horario cualquier pieza del catálogo
- **THEN** el resultado es otra pieza del catálogo con la misma familia y el mismo número de celdas, y tras 4 giros vuelve a ser la original
