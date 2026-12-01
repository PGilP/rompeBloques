# Spec Delta

## ADDED Requirements

### Requirement: Interruptor de fantasía
El menú principal SHALL tener, junto al interruptor "Girar piezas", un interruptor "Modo fantasía" que el jugador puede activar o desactivar. Los dos interruptores SHALL ser independientes. Al cambiar cualquiera de ellos, el récord mostrado en el menú SHALL pasar a ser el de la combinación de modos elegida. El interruptor no SHALL afectar a una partida guardada.

#### Scenario: Activar la fantasía
- **WHEN** el jugador activa "Modo fantasía" con "Girar piezas" desactivado
- **THEN** el interruptor se ve activado y el menú muestra el récord del modo fantasía sin giro

#### Scenario: Combinar los dos
- **WHEN** el jugador tiene activados "Modo fantasía" y "Girar piezas"
- **THEN** el menú muestra el récord del modo fantasía con giro

## MODIFIED Requirements

### Requirement: Contenido del menú principal
El menú principal SHALL mostrar el nombre del juego como un logo formado por bloques, el récord de la combinación de modos elegida en los interruptores, un botón "Jugar", los interruptores "Girar piezas" y "Modo fantasía", un botón "Leyenda" que abre la leyenda del modo fantasía, y el selector de estilo inicial. Cada letra del logo SHALL ir dentro de un bloque dibujado con el estilo seleccionado. Su fondo SHALL usar el estilo seleccionado.

#### Scenario: Abrir el menú
- **WHEN** se muestra el menú principal
- **THEN** se ven el nombre "RompeBloques" formado por bloques con una letra cada uno, el récord, el botón "Jugar", los interruptores "Girar piezas" y "Modo fantasía", el botón "Leyenda" y el selector de estilo

#### Scenario: Logo con el estilo seleccionado
- **WHEN** el jugador selecciona otro estilo desbloqueado en el selector
- **THEN** los bloques del logo pasan a dibujarse con ese estilo y las letras siguen siendo legibles

### Requirement: Empezar partida desde el menú
Al pulsar "Jugar" SHALL empezar una partida nueva con el estilo seleccionado y en la combinación de modos marcada en los interruptores "Girar piezas" y "Modo fantasía".

#### Scenario: Pulsar Jugar
- **WHEN** el jugador pulsa "Jugar"
- **THEN** se muestra la pantalla de juego con una partida nueva

#### Scenario: Jugar con giro
- **WHEN** el interruptor "Girar piezas" está activado y el jugador pulsa "Jugar"
- **THEN** empieza una partida nueva en la que tocar una pieza la gira

#### Scenario: Jugar sin giro
- **WHEN** el interruptor "Girar piezas" está desactivado y el jugador pulsa "Jugar"
- **THEN** empieza una partida nueva en el modo clásico, en la que tocar una pieza no la gira

#### Scenario: Jugar en fantasía
- **WHEN** el interruptor "Modo fantasía" está activado y el jugador pulsa "Jugar"
- **THEN** empieza una partida nueva de fantasía, con el hueco mágico en la bandeja

### Requirement: Interruptor de giro
El menú principal SHALL tener, junto al botón "Jugar", un interruptor "Girar piezas" que el jugador puede activar o desactivar. Activado significa modo con giro; desactivado, modo clásico. Al cambiarlo, el récord mostrado en el menú SHALL pasar a ser el de la combinación de modos elegida. El interruptor no SHALL afectar a una partida guardada.

#### Scenario: Activar el giro
- **WHEN** el jugador activa "Girar piezas" en el menú con "Modo fantasía" desactivado
- **THEN** el interruptor se ve activado y el menú muestra el récord del modo con giro

#### Scenario: Desactivar el giro
- **WHEN** el jugador desactiva "Girar piezas" con "Modo fantasía" desactivado
- **THEN** el menú muestra el récord del modo clásico
