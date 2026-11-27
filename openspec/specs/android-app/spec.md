# android-app Specification

## Purpose

Define el comportamiento de RompeBloques instalado en un móvil Android: instalación, identidad, orientación, pantalla completa, botón atrás y zona segura.

## Requirements

### Requirement: Instalación en Android
El juego SHALL poder instalarse en un móvil Android como APK y abrirse desde el cajón de aplicaciones.

#### Scenario: Instalar el APK
- **WHEN** se instala el APK de depuración en un móvil Android con depuración USB
- **THEN** aparece "RompeBloques" entre las aplicaciones y al abrirlo se muestra el menú principal

### Requirement: Nombre e icono
La aplicación SHALL llamarse "RompeBloques" y tener un icono propio (no el de Godot), también como icono adaptativo.

#### Scenario: Icono en el lanzador
- **WHEN** el jugador busca la app en el lanzador del móvil
- **THEN** ve el nombre "RompeBloques" con el icono del juego

### Requirement: Orientación bloqueada y pantalla completa
La aplicación SHALL mantenerse en vertical aunque se gire el móvil y SHALL ocupar toda la pantalla ocultando las barras del sistema.

#### Scenario: Girar el móvil
- **WHEN** el jugador gira el móvil a horizontal durante una partida
- **THEN** el juego sigue en vertical

#### Scenario: Pantalla completa
- **WHEN** se abre la aplicación
- **THEN** no se ven ni la barra de estado ni la de navegación

### Requirement: Botón atrás
El botón o gesto atrás de Android SHALL abrir la pausa durante la partida, cerrar la pausa si está abierta y cerrar la aplicación desde el menú principal. En la pantalla de fin de partida SHALL llevar al menú.

#### Scenario: Atrás en partida
- **WHEN** el jugador pulsa atrás durante una partida
- **THEN** se abre la pausa y la app no se cierra

#### Scenario: Atrás en pausa
- **WHEN** la pausa está abierta y el jugador pulsa atrás
- **THEN** la pausa se cierra y la partida sigue

#### Scenario: Atrás en el menú
- **WHEN** el jugador pulsa atrás en el menú principal
- **THEN** la aplicación se cierra

#### Scenario: Atrás en fin de partida
- **WHEN** el jugador pulsa atrás en la pantalla de fin de partida
- **THEN** se muestra el menú principal

### Requirement: Zona segura
Ningún elemento interactivo ni texto del marcador SHALL quedar tapado por el notch, la cámara frontal o las esquinas redondeadas.

#### Scenario: Móvil con notch
- **WHEN** el juego se ejecuta en un móvil con notch o cámara en la pantalla
- **THEN** el marcador, el botón de pausa, el tablero y la bandeja quedan enteros a la vista
