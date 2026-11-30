# persistence Specification

## Purpose

Define qué datos del jugador sobreviven al cierre de la aplicación, cuándo se guardan, cómo se reanuda una partida interrumpida y cómo se comporta el juego ante datos guardados dañados.

## Requirements

### Requirement: Récord persistente
El récord de cada modo SHALL conservarse entre ejecuciones de la aplicación. Un perfil guardado antes de existir el modo con giro SHALL leerse con su récord como récord del modo clásico, el récord del modo con giro a 0 y el interruptor desactivado.

#### Scenario: Reabrir tras un récord
- **WHEN** el jugador consigue un récord de 2400, cierra la app y la vuelve a abrir
- **THEN** el menú muestra 2400 como récord

#### Scenario: Récord con giro tras reabrir
- **WHEN** el jugador consigue 1200 puntos en el modo con giro, cierra la app, la vuelve a abrir y activa "Girar piezas"
- **THEN** el menú muestra 1200 como récord

#### Scenario: Perfil anterior al modo con giro
- **WHEN** el perfil guardado solo tiene un récord de 959 y ningún dato del modo con giro
- **THEN** el menú muestra 959 como récord del modo clásico, 0 en el modo con giro y el interruptor desactivado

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
La partida en curso SHALL guardarse automáticamente tras cada colocación, tras cada giro de una pieza, al salir al menú y cuando la aplicación pasa a segundo plano o se cierra. Lo guardado SHALL incluir el modo de la partida (clásico o con giro), el tablero con el color de cada celda, las piezas de la bandeja con su orientación actual y sus huecos vacíos, la puntuación, la racha, los fallos acumulados y el estilo actual.

#### Scenario: App en segundo plano
- **WHEN** el jugador está a mitad de partida y cambia a otra app
- **THEN** la partida queda guardada en ese estado

#### Scenario: Pieza girada
- **WHEN** en el modo con giro el jugador gira una pieza y cierra la app sin colocarla
- **THEN** al continuar la partida la pieza conserva la orientación girada

### Requirement: Continuar partida
Si hay una partida guardada, el menú principal SHALL mostrar un botón "Continuar" que la restaure exactamente como estaba, en el modo en que se empezó, sea cual sea la posición del interruptor "Girar piezas". Una partida guardada antes de existir el modo con giro SHALL continuarse en el modo clásico. Si no hay partida guardada, el botón no SHALL mostrarse.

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
Si los datos guardados no se pueden leer o no son válidos, la aplicación SHALL arrancar con normalidad ignorando la parte dañada. Una partida guardada dañada no SHALL afectar al récord, a los estilos ni al interruptor de giro, y viceversa.

#### Scenario: Partida guardada corrupta
- **WHEN** el archivo de la partida guardada está dañado y el jugador abre la app
- **THEN** la app abre el menú sin "Continuar" y conserva los récords, los estilos y el interruptor de giro

#### Scenario: Perfil corrupto
- **WHEN** el archivo de récord y estilos está dañado y el jugador abre la app
- **THEN** la app abre el menú con los dos récords a 0, solo Neón desbloqueado y el interruptor de giro desactivado
