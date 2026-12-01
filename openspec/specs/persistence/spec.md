# persistence Specification

## Purpose

Define qué datos del jugador sobreviven al cierre de la aplicación, cuándo se guardan, cómo se reanuda una partida interrumpida y cómo se comporta el juego ante datos guardados dañados.

## Requirements

### Requirement: Récord persistente
El récord de cada combinación de modos SHALL conservarse entre ejecuciones de la aplicación. Un perfil guardado antes de existir el modo con giro SHALL leerse con su récord como récord del modo clásico, el récord del modo con giro a 0 y el interruptor desactivado. Un perfil guardado antes de existir el modo fantasía SHALL leerse con sus récords del modo clásico y con giro, los dos récords de fantasía a 0 y el interruptor de fantasía desactivado.

#### Scenario: Reabrir tras un récord
- **WHEN** el jugador consigue un récord de 2400, cierra la app y la vuelve a abrir
- **THEN** el menú muestra 2400 como récord

#### Scenario: Récord con giro tras reabrir
- **WHEN** el jugador consigue 1200 puntos en el modo con giro, cierra la app, la vuelve a abrir y activa "Girar piezas"
- **THEN** el menú muestra 1200 como récord

#### Scenario: Perfil anterior al modo con giro
- **WHEN** el perfil guardado solo tiene un récord de 959 y ningún dato del modo con giro
- **THEN** el menú muestra 959 como récord del modo clásico, 0 en el modo con giro y el interruptor desactivado

#### Scenario: Perfil anterior al modo fantasía
- **WHEN** el perfil guardado tiene un récord clásico de 46343, uno con giro de 41393 y ningún dato de fantasía
- **THEN** el menú muestra esos dos récords en sus modos, 0 en los dos modos de fantasía y el interruptor de fantasía desactivado

### Requirement: Estilos persistentes
Los estilos desbloqueados y el estilo inicial seleccionado SHALL conservarse entre ejecuciones.

#### Scenario: Reabrir con estilos desbloqueados
- **WHEN** el jugador ha desbloqueado Madera, lo ha seleccionado, cierra la app y la vuelve a abrir
- **THEN** Madera sigue desbloqueado y seleccionado en el menú

### Requirement: Preferencia de giro persistente
La posición del interruptor "Girar piezas" SHALL conservarse entre ejecuciones de la aplicación.

#### Scenario: Reabrir con el giro activado
- **WHEN** el jugador activa "Girar piezas", cierra la app y la vuelve a abrir
- **THEN** el interruptor sigue activado

### Requirement: Guardado automático de la partida
La partida en curso SHALL guardarse automáticamente tras cada colocación, tras cada giro de una pieza o del Rayo, al salir al menú y cuando la aplicación pasa a segundo plano o se cierra. Lo guardado SHALL incluir la combinación de modos de la partida, el tablero con el color de cada celda, las piezas de la bandeja con su orientación actual y sus huecos vacíos, la puntuación, la racha, los fallos acumulados y el estilo actual.

#### Scenario: App en segundo plano
- **WHEN** el jugador está a mitad de partida y cambia a otra app
- **THEN** la partida queda guardada en ese estado

#### Scenario: Pieza girada
- **WHEN** en el modo con giro el jugador gira una pieza y cierra la app sin colocarla
- **THEN** al continuar la partida la pieza conserva la orientación girada

### Requirement: Continuar partida
Si hay una partida guardada, el menú principal SHALL mostrar un botón "Continuar" que la restaure exactamente como estaba, en la combinación de modos en que se empezó, sea cual sea la posición de los interruptores "Girar piezas" y "Modo fantasía". Una partida guardada antes de existir el modo con giro SHALL continuarse en el modo clásico, y una guardada antes de existir el modo fantasía, sin fantasía. Si no hay partida guardada, el botón no SHALL mostrarse.

#### Scenario: Reanudar tras cerrar la app
- **WHEN** el jugador cierra la app a mitad de partida, la reabre y pulsa "Continuar"
- **THEN** el tablero, la bandeja, la puntuación, la racha y el estilo son los mismos que al cerrar

#### Scenario: Salir al menú y continuar
- **WHEN** el jugador sale al menú desde la pausa y pulsa "Continuar"
- **THEN** vuelve a la misma partida

#### Scenario: Sin partida guardada
- **WHEN** no hay ninguna partida guardada
- **THEN** el menú no muestra "Continuar"

#### Scenario: Continuar en otro modo
- **WHEN** el jugador sale al menú de una partida con giro, desactiva "Girar piezas" y pulsa "Continuar"
- **THEN** la partida sigue en el modo con giro y tocar una pieza la gira

#### Scenario: Continuar una partida de fantasía
- **WHEN** el jugador sale al menú de una partida de fantasía, desactiva "Modo fantasía" y pulsa "Continuar"
- **THEN** la partida sigue siendo de fantasía, con sus criaturas y su hueco mágico

### Requirement: Nueva partida descarta la guardada
Pulsar "Jugar" con una partida guardada SHALL empezar una partida nueva y descartar la guardada.

#### Scenario: Jugar con partida guardada
- **WHEN** hay una partida guardada y el jugador pulsa "Jugar"
- **THEN** empieza una partida nueva y la anterior ya no se puede continuar

### Requirement: Fin de partida borra la guardada
Al terminar una partida, la partida guardada SHALL borrarse.

#### Scenario: Perder y reabrir
- **WHEN** termina una partida y el jugador cierra y reabre la app
- **THEN** el menú no muestra "Continuar"

### Requirement: Datos dañados
Si los datos guardados no se pueden leer o no son válidos, la aplicación SHALL arrancar con normalidad ignorando la parte dañada. Una partida guardada dañada no SHALL afectar a los récords, a los estilos, a los interruptores ni a las tarjetas vistas, y viceversa.

#### Scenario: Partida guardada corrupta
- **WHEN** el archivo de la partida guardada está dañado y el jugador abre la app
- **THEN** la app abre el menú sin "Continuar" y conserva los récords, los estilos y los interruptores

#### Scenario: Perfil corrupto
- **WHEN** el archivo de récord y estilos está dañado y el jugador abre la app
- **THEN** la app abre el menú con los cuatro récords a 0, solo Neón desbloqueado, los dos interruptores desactivados y ninguna tarjeta vista

### Requirement: Preferencia de fantasía persistente
La posición del interruptor "Modo fantasía" SHALL conservarse entre ejecuciones de la aplicación.

#### Scenario: Reabrir con la fantasía activada
- **WHEN** el jugador activa "Modo fantasía", cierra la app y la vuelve a abrir
- **THEN** el interruptor sigue activado

### Requirement: Tarjetas vistas persistentes
Las tarjetas de la primera vez que el jugador ya ha visto SHALL recordarse entre ejecuciones de la aplicación, para no volver a mostrarlas.

#### Scenario: Reabrir tras ver una tarjeta
- **WHEN** el jugador ve la tarjeta del Golem, cierra la app, la vuelve a abrir y le aparece un Golem
- **THEN** no se muestra la tarjeta del Golem

### Requirement: Guardado del estado de fantasía
En el modo fantasía, la partida guardada SHALL incluir también las criaturas y su estado, la piedra, las runas del tablero y de la bandeja, el hueco mágico con su hechizo y la dirección del Rayo, la Escarcha restante y el avance de la rampa, de modo que al continuar todo siga exactamente igual.

#### Scenario: Partida de fantasía
- **WHEN** el jugador cierra la app con un Golem agrietado, un Reloj en 2 y una Bomba en el hueco mágico
- **THEN** al continuar, el Golem sigue agrietado, el Reloj marca 2 y la Bomba sigue en el hueco mágico
