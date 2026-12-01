# Spec Delta

## ADDED Requirements

### Requirement: El menú cabe en la pantalla
Todo el contenido del menú principal SHALL caber dentro de la zona segura de la pantalla, sin recortes ni solapes, en pantallas con proporción 9:16 o más altas. Esto SHALL cumplirse también cuando se ven a la vez "Continuar" y "Leyenda".

#### Scenario: Menú completo en 9:16
- **WHEN** se muestra el menú en una pantalla 9:16 con partida guardada y el modo fantasía activado
- **THEN** se ven enteros el logo, el récord, "Continuar", "Jugar", los dos interruptores, "Leyenda" y las 5 muestras del selector

#### Scenario: Pantalla más alta
- **WHEN** se muestra el menú en una pantalla 9:20
- **THEN** el contenido se ve entero y centrado en vertical

### Requirement: Botón principal y botones secundarios
En el menú principal, "Jugar" SHALL ser el botón principal, con el fondo relleno del color de botón del estilo. "Continuar" y "Leyenda" SHALL ser botones secundarios: sin relleno, con un contorno y el texto del color de botón del estilo, para que "Jugar" destaque sobre ellos.

#### Scenario: Jugar destaca
- **WHEN** se muestra el menú con partida guardada
- **THEN** "Jugar" se ve relleno y "Continuar" solo con contorno

#### Scenario: Leyenda secundaria
- **WHEN** se muestra el menú con el modo fantasía activado
- **THEN** "Leyenda" se ve solo con contorno

## MODIFIED Requirements

### Requirement: Selector de estilo inicial
El selector SHALL mostrar los 5 estilos en una sola fila. Los desbloqueados SHALL poder seleccionarse y verse con una muestra de su aspecto. Los bloqueados SHALL verse con un candado, sin revelar su aspecto, y no SHALL poder seleccionarse. El título del selector SHALL mostrar el nombre del estilo seleccionado.

#### Scenario: Seleccionar un estilo desbloqueado
- **WHEN** el jugador toca un estilo desbloqueado en el selector
- **THEN** ese estilo queda marcado como seleccionado y el fondo del menú cambia a ese estilo

#### Scenario: Tocar un estilo bloqueado
- **WHEN** el jugador toca un estilo con candado
- **THEN** la selección no cambia

#### Scenario: Cinco estilos en una fila
- **WHEN** se muestra el selector
- **THEN** las 5 muestras están en la misma fila

#### Scenario: Nombre del estilo seleccionado
- **WHEN** el jugador selecciona Madera
- **THEN** el título del selector pasa a ser "Estilo inicial: Madera"
