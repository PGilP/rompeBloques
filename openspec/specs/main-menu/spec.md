# main-menu Specification

## Purpose

Define el menú principal (empezar partida, ver el récord y elegir el estilo inicial) y la navegación entre el menú y la partida.

## Requirements

### Requirement: Contenido del menú principal
El menú principal SHALL mostrar el nombre del juego, el récord, un botón "Jugar" y el selector de estilo inicial. Su fondo SHALL usar el estilo seleccionado.

#### Scenario: Abrir el menú
- **WHEN** se muestra el menú principal
- **THEN** se ven el nombre "RompeBloques", el récord, el botón "Jugar" y el selector de estilo

### Requirement: Selector de estilo inicial
El selector SHALL mostrar los 5 estilos. Los desbloqueados SHALL poder seleccionarse y verse con una muestra de su aspecto. Los bloqueados SHALL verse con un candado, sin revelar su aspecto, y no SHALL poder seleccionarse.

#### Scenario: Seleccionar un estilo desbloqueado
- **WHEN** el jugador toca un estilo desbloqueado en el selector
- **THEN** ese estilo queda marcado como seleccionado y el fondo del menú cambia a ese estilo

#### Scenario: Tocar un estilo bloqueado
- **WHEN** el jugador toca un estilo con candado
- **THEN** la selección no cambia

### Requirement: Empezar partida desde el menú
Al pulsar "Jugar" SHALL empezar una partida nueva con el estilo seleccionado.

#### Scenario: Pulsar Jugar
- **WHEN** el jugador pulsa "Jugar"
- **THEN** se muestra la pantalla de juego con una partida nueva

### Requirement: Volver al menú
La pantalla de juego SHALL tener un botón de pausa que muestre las opciones "Seguir jugando" y "Salir al menú". La pantalla de fin de partida SHALL tener además un botón "Menú".

#### Scenario: Pausa y seguir
- **WHEN** el jugador pulsa pausa y después "Seguir jugando"
- **THEN** vuelve a la partida exactamente como estaba

#### Scenario: Salir al menú desde la pausa
- **WHEN** el jugador pulsa pausa y después "Salir al menú"
- **THEN** se muestra el menú principal

#### Scenario: Menú desde el fin de partida
- **WHEN** el jugador pulsa "Menú" en la pantalla de fin de partida
- **THEN** se muestra el menú principal con el récord actualizado
