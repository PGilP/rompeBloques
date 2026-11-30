# main-menu Specification

## Purpose

Define el menú principal (empezar partida, ver el récord y elegir el estilo inicial) y la navegación entre el menú y la partida.

## Requirements

### Requirement: Contenido del menú principal
El menú principal SHALL mostrar el nombre del juego como un logo formado por bloques, el récord del modo elegido en el interruptor, un botón "Jugar", el interruptor "Girar piezas" y el selector de estilo inicial. Cada letra del logo SHALL ir dentro de un bloque dibujado con el estilo seleccionado. Su fondo SHALL usar el estilo seleccionado.

#### Scenario: Abrir el menú
- **WHEN** se muestra el menú principal
- **THEN** se ven el nombre "RompeBloques" formado por bloques con una letra cada uno, el récord, el botón "Jugar", el interruptor "Girar piezas" y el selector de estilo

#### Scenario: Logo con el estilo seleccionado
- **WHEN** el jugador selecciona otro estilo desbloqueado en el selector
- **THEN** los bloques del logo pasan a dibujarse con ese estilo y las letras siguen siendo legibles

### Requirement: Selector de estilo inicial
El selector SHALL mostrar los 5 estilos. Los desbloqueados SHALL poder seleccionarse y verse con una muestra de su aspecto. Los bloqueados SHALL verse con un candado, sin revelar su aspecto, y no SHALL poder seleccionarse.

#### Scenario: Seleccionar un estilo desbloqueado
- **WHEN** el jugador toca un estilo desbloqueado en el selector
- **THEN** ese estilo queda marcado como seleccionado y el fondo del menú cambia a ese estilo

#### Scenario: Tocar un estilo bloqueado
- **WHEN** el jugador toca un estilo con candado
- **THEN** la selección no cambia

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

### Requirement: Interruptor de giro
El menú principal SHALL tener, junto al botón "Jugar", un interruptor "Girar piezas" que el jugador puede activar o desactivar. Activado significa modo con giro; desactivado, modo clásico. Al cambiarlo, el récord mostrado en el menú SHALL pasar a ser el del modo elegido. El interruptor no SHALL afectar a una partida guardada.

#### Scenario: Activar el giro
- **WHEN** el jugador activa "Girar piezas" en el menú
- **THEN** el interruptor se ve activado y el menú muestra el récord del modo con giro

#### Scenario: Desactivar el giro
- **WHEN** el jugador desactiva "Girar piezas"
- **THEN** el menú muestra el récord del modo clásico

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

### Requirement: Fondo animado del menú
Detrás del contenido del menú SHALL caer despacio y de forma continua un pequeño número de bloques sueltos, tenues y dibujados con el estilo seleccionado. No SHALL dificultar la lectura de los textos ni tapar los botones. Al cambiar de estilo, los bloques SHALL pasar a dibujarse con el nuevo. Cuando el menú no está en pantalla, la animación no SHALL seguir ejecutándose.

#### Scenario: Menú en reposo
- **WHEN** el menú lleva varios segundos en pantalla sin que el jugador toque nada
- **THEN** siguen cayendo bloques tenues por detrás del logo, el récord, los botones y el selector

#### Scenario: Cambio de estilo
- **WHEN** el jugador selecciona otro estilo desbloqueado
- **THEN** los bloques que caen pasan a dibujarse con ese estilo

#### Scenario: Durante la partida
- **WHEN** el jugador está en la pantalla de juego
- **THEN** la animación del fondo del menú no se está ejecutando

### Requirement: Animación de entrada del menú
Al abrir la aplicación, los bloques del logo SHALL aparecer cayendo uno tras otro con un pequeño rebote y el resto del menú con un fundido, en menos de 1 segundo en total. Al volver al menú desde una partida, el menú SHALL aparecer solo con un fundido breve, sin repetir la caída del logo. Ninguna animación del menú SHALL impedir tocar los botones o el selector.

#### Scenario: Abrir la aplicación
- **WHEN** el jugador abre la aplicación
- **THEN** las letras del logo caen una tras otra con rebote y en menos de 1 segundo el menú queda completo

#### Scenario: Volver desde una partida
- **WHEN** el jugador sale al menú desde la pausa o el fin de partida
- **THEN** el menú aparece con un fundido breve y el logo no vuelve a caer

#### Scenario: Pulsar durante la entrada
- **WHEN** el jugador pulsa "Jugar" mientras la animación de entrada aún no ha terminado
- **THEN** empieza la partida igual que si la animación hubiera terminado

### Requirement: Botón Jugar y selección destacados
El botón "Jugar" SHALL crecer y decrecer muy suavemente en bucle mientras el menú está en pantalla. El estilo seleccionado en el selector SHALL mostrar un borde con un brillo que late. Ninguno de los dos efectos SHALL cambiar la posición del resto de elementos del menú.

#### Scenario: Botón que respira
- **WHEN** el menú está en pantalla
- **THEN** el botón "Jugar" aumenta y reduce su tamaño ligeramente en bucle sin desplazar el resto del menú

#### Scenario: Brillo de la selección
- **WHEN** el jugador selecciona un estilo
- **THEN** el brillo pasa al nuevo estilo seleccionado y el anterior deja de brillar
