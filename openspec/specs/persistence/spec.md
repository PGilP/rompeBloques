# persistence Specification

## Purpose

Define qué datos del jugador sobreviven al cierre de la aplicación, cuándo se guardan, cómo se reanuda una partida interrumpida y cómo se comporta el juego ante datos guardados dañados.

## Requirements

### Requirement: Récord persistente
El récord SHALL conservarse entre ejecuciones de la aplicación.

#### Scenario: Reabrir tras un récord
- **WHEN** el jugador consigue un récord de 2400, cierra la app y la vuelve a abrir
- **THEN** el menú muestra 2400 como récord

### Requirement: Estilos persistentes
Los estilos desbloqueados y el estilo inicial seleccionado SHALL conservarse entre ejecuciones.

#### Scenario: Reabrir con estilos desbloqueados
- **WHEN** el jugador ha desbloqueado Madera, lo ha seleccionado, cierra la app y la vuelve a abrir
- **THEN** Madera sigue desbloqueado y seleccionado en el menú

### Requirement: Guardado automático de la partida
La partida en curso SHALL guardarse automáticamente tras cada colocación, al salir al menú y cuando la aplicación pasa a segundo plano o se cierra. Lo guardado SHALL incluir el tablero con el color de cada celda, las piezas de la bandeja y sus huecos vacíos, la puntuación, la racha, los fallos acumulados y el estilo actual.

#### Scenario: App en segundo plano
- **WHEN** el jugador está a mitad de partida y cambia a otra app
- **THEN** la partida queda guardada en ese estado

### Requirement: Continuar partida
Si hay una partida guardada, el menú principal SHALL mostrar un botón "Continuar" que la restaure exactamente como estaba. Si no la hay, el botón no SHALL mostrarse.

#### Scenario: Reanudar tras cerrar la app
- **WHEN** el jugador cierra la app a mitad de partida, la reabre y pulsa "Continuar"
- **THEN** el tablero, la bandeja, la puntuación, la racha y el estilo son los mismos que al cerrar

#### Scenario: Salir al menú y continuar
- **WHEN** el jugador sale al menú desde la pausa y pulsa "Continuar"
- **THEN** vuelve a la misma partida

#### Scenario: Sin partida guardada
- **WHEN** no hay ninguna partida guardada
- **THEN** el menú no muestra "Continuar"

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
Si los datos guardados no se pueden leer o no son válidos, la aplicación SHALL arrancar con normalidad ignorando la parte dañada. Una partida guardada dañada no SHALL afectar al récord ni a los estilos, y viceversa.

#### Scenario: Partida guardada corrupta
- **WHEN** el archivo de la partida guardada está dañado y el jugador abre la app
- **THEN** la app abre el menú sin "Continuar" y conserva el récord y los estilos

#### Scenario: Perfil corrupto
- **WHEN** el archivo de récord y estilos está dañado y el jugador abre la app
- **THEN** la app abre el menú con récord 0 y solo Neón desbloqueado
