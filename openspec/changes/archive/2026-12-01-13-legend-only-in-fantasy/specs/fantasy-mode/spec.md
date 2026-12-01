# Spec Delta

## MODIFIED Requirements

### Requirement: Leyenda del modo fantasía
El juego SHALL tener una leyenda que muestre, con su dibujo, su nombre y lo que hace, todas las casillas especiales del modo fantasía: las 4 criaturas, el mímico, la piedra, los 4 hechizos y las 4 runas. La leyenda SHALL mostrarlas todas, aunque el jugador aún no haya visto alguna. SHALL poder abrirse desde el menú principal con el modo fantasía activado y desde el menú de pausa de las partidas de fantasía, y SHALL cerrarse con un botón que devuelve a donde estaba el jugador.

#### Scenario: Abrir la leyenda desde el menú
- **WHEN** con el interruptor "Modo fantasía" activado, el jugador pulsa "Leyenda" en el menú principal
- **THEN** se ven las 14 casillas especiales con su dibujo, su nombre y lo que hacen

#### Scenario: Menú sin fantasía
- **WHEN** el interruptor "Modo fantasía" está apagado
- **THEN** el menú principal no muestra el botón "Leyenda"

#### Scenario: Abrir la leyenda en una partida
- **WHEN** en una partida de fantasía el jugador abre la pausa y pulsa "Leyenda"
- **THEN** se ve la leyenda y, al cerrarla, vuelve a la pausa con la partida intacta

#### Scenario: Partida sin fantasía
- **WHEN** el jugador abre la pausa en una partida sin fantasía
- **THEN** la pausa no muestra el botón "Leyenda"
