# main-menu Specification

## Purpose

Define el menú principal (empezar partida, ver el récord y elegir el estilo inicial) y la navegación entre el menú y la partida.

## Requirements

### Requirement: Contenido del menú principal
El menú principal SHALL mostrar el nombre del juego como un logo formado por bloques, el récord de la combinación de modos elegida en los interruptores, un botón "Jugar", los interruptores "Girar piezas" y "Modo fantasía", un botón "Leyenda" que abre la leyenda del modo fantasía, y el selector de estilo inicial. Cada letra del logo SHALL ir dentro de un bloque dibujado con el estilo seleccionado. Su fondo SHALL usar el estilo seleccionado.

#### Scenario: Abrir el menú
- **WHEN** se muestra el menú principal con el interruptor "Modo fantasía" activado
- **THEN** se ven el nombre "RompeBloques" formado por bloques con una letra cada uno, el récord, el botón "Jugar", los interruptores "Girar piezas" y "Modo fantasía", el botón "Leyenda" y el selector de estilo

#### Scenario: Logo con el estilo seleccionado
- **WHEN** el jugador selecciona otro estilo desbloqueado en el selector
- **THEN** los bloques del logo pasan a dibujarse con ese estilo y las letras siguen siendo legibles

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

### Requirement: Volver al menú
La pantalla de juego SHALL tener un botón de pausa, dibujado como un icono de dos barras, que muestre una tarjeta de pausa con la puntuación actual y las opciones "Seguir jugando" y "Salir al menú" (y "Leyenda" en las partidas de fantasía), cada una con su icono (play, casa y libro) y su texto. La tarjeta SHALL aparecer con un fundido y un pequeño zoom. La pantalla de fin de partida SHALL tener además un botón "Menú".

#### Scenario: Pausa y seguir
- **WHEN** el jugador pulsa pausa y después "Seguir jugando"
- **THEN** vuelve a la partida exactamente como estaba

#### Scenario: Salir al menú desde la pausa
- **WHEN** el jugador pulsa pausa y después "Salir al menú"
- **THEN** se muestra el menú principal

#### Scenario: Menú desde el fin de partida
- **WHEN** el jugador pulsa "Menú" en la pantalla de fin de partida
- **THEN** se muestra el menú principal con el récord actualizado

#### Scenario: Tarjeta de pausa
- **WHEN** el jugador pulsa pausa con 5678 puntos
- **THEN** se muestra una tarjeta con "Pausa", la puntuación 5678 y los botones con su icono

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

### Requirement: Interruptor de fantasía
El menú principal SHALL tener, junto al interruptor "Girar piezas", un interruptor "Modo fantasía" que el jugador puede activar o desactivar. Los dos interruptores SHALL ser independientes. Al cambiar cualquiera de ellos, el récord mostrado en el menú SHALL pasar a ser el de la combinación de modos elegida. El interruptor no SHALL afectar a una partida guardada.

#### Scenario: Activar la fantasía
- **WHEN** el jugador activa "Modo fantasía" con "Girar piezas" desactivado
- **THEN** el interruptor se ve activado y el menú muestra el récord del modo fantasía sin giro

#### Scenario: Combinar los dos
- **WHEN** el jugador tiene activados "Modo fantasía" y "Girar piezas"
- **THEN** el menú muestra el récord del modo fantasía con giro

### Requirement: Récord del menú con corona
El récord del menú principal SHALL mostrarse con el icono de la corona seguido del número, en lugar del texto "Récord: N". La corona SHALL dibujarse con el estilo seleccionado.

#### Scenario: Récord con corona
- **WHEN** se muestra el menú con un récord de 1234
- **THEN** se ve la corona y "1234", sin la palabra "Récord"

#### Scenario: Cambiar de combinación
- **WHEN** el jugador activa "Girar piezas" y el récord con giro es 700
- **THEN** junto a la corona pasa a verse "700"

### Requirement: Botón "Leyenda" solo con el modo fantasía
El botón "Leyenda" del menú principal SHALL mostrarse solo mientras el interruptor "Modo fantasía" esté activado, y SHALL aparecer o desaparecer en cuanto el jugador mueva el interruptor. Cuando está oculto, no SHALL dejar hueco en el menú.

#### Scenario: Menú sin fantasía
- **WHEN** se muestra el menú principal con el interruptor "Modo fantasía" apagado
- **THEN** no se ve el botón "Leyenda" y el resto del menú no deja ningún hueco en su lugar

#### Scenario: Menú con fantasía guardada
- **WHEN** se abre el juego y el interruptor "Modo fantasía" quedó activado la última vez
- **THEN** el menú muestra el botón "Leyenda"

#### Scenario: Activar el modo fantasía
- **WHEN** el jugador activa el interruptor "Modo fantasía" en el menú
- **THEN** aparece el botón "Leyenda" al momento

#### Scenario: Apagar el modo fantasía
- **WHEN** el jugador apaga el interruptor "Modo fantasía" en el menú
- **THEN** el botón "Leyenda" desaparece al momento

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
