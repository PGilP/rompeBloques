# Spec Delta

## MODIFIED Requirements

### Requirement: Contenido del menú principal
El menú principal SHALL mostrar el nombre del juego como un logo formado por bloques, el récord, un botón "Jugar" y el selector de estilo inicial. Cada letra del logo SHALL ir dentro de un bloque dibujado con el estilo seleccionado. Su fondo SHALL usar el estilo seleccionado.

#### Scenario: Abrir el menú
- **WHEN** se muestra el menú principal
- **THEN** se ven el nombre "RompeBloques" formado por bloques con una letra cada uno, el récord, el botón "Jugar" y el selector de estilo

#### Scenario: Logo con el estilo seleccionado
- **WHEN** el jugador selecciona otro estilo desbloqueado en el selector
- **THEN** los bloques del logo pasan a dibujarse con ese estilo y las letras siguen siendo legibles

## ADDED Requirements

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
