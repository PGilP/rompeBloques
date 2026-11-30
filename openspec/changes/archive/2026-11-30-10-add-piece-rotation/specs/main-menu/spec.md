# Spec Delta

## ADDED Requirements

### Requirement: Interruptor de giro
El menú principal SHALL tener, junto al botón "Jugar", un interruptor "Girar piezas" que el jugador puede activar o desactivar. Activado significa modo con giro; desactivado, modo clásico. Al cambiarlo, el récord mostrado en el menú SHALL pasar a ser el del modo elegido. El interruptor no SHALL afectar a una partida guardada.

#### Scenario: Activar el giro
- **WHEN** el jugador activa "Girar piezas" en el menú
- **THEN** el interruptor se ve activado y el menú muestra el récord del modo con giro

#### Scenario: Desactivar el giro
- **WHEN** el jugador desactiva "Girar piezas"
- **THEN** el menú muestra el récord del modo clásico

## MODIFIED Requirements

### Requirement: Contenido del menú principal
El menú principal SHALL mostrar el nombre del juego como un logo formado por bloques, el récord del modo elegido en el interruptor, un botón "Jugar", el interruptor "Girar piezas" y el selector de estilo inicial. Cada letra del logo SHALL ir dentro de un bloque dibujado con el estilo seleccionado. Su fondo SHALL usar el estilo seleccionado.

#### Scenario: Abrir el menú
- **WHEN** se muestra el menú principal
- **THEN** se ven el nombre "RompeBloques" formado por bloques con una letra cada uno, el récord, el botón "Jugar", el interruptor "Girar piezas" y el selector de estilo

#### Scenario: Logo con el estilo seleccionado
- **WHEN** el jugador selecciona otro estilo desbloqueado en el selector
- **THEN** los bloques del logo pasan a dibujarse con ese estilo y las letras siguen siendo legibles

### Requirement: Empezar partida desde el menú
Al pulsar "Jugar" SHALL empezar una partida nueva con el estilo seleccionado y en el modo marcado en el interruptor "Girar piezas".

#### Scenario: Pulsar Jugar
- **WHEN** el jugador pulsa "Jugar"
- **THEN** se muestra la pantalla de juego con una partida nueva

#### Scenario: Jugar con giro
- **WHEN** el interruptor "Girar piezas" está activado y el jugador pulsa "Jugar"
- **THEN** empieza una partida nueva en la que tocar una pieza la gira

#### Scenario: Jugar sin giro
- **WHEN** el interruptor "Girar piezas" está desactivado y el jugador pulsa "Jugar"
- **THEN** empieza una partida nueva en el modo clásico, en la que tocar una pieza no la gira
