# piece-tray Specification

## Purpose

Define la bandeja de 3 piezas y cómo el jugador arrastra y suelta las piezas sobre el tablero con el dedo.

## Requirements

### Requirement: Bandeja de tres huecos
La bandeja SHALL mostrar debajo del tablero tres huecos, cada uno con una pieza de la tanda actual o vacío si esa pieza ya se colocó. Las piezas SHALL mostrarse a menor tamaño que en el tablero.

#### Scenario: Inicio de tanda
- **WHEN** llega una tanda nueva
- **THEN** los tres huecos muestran una pieza cada uno

### Requirement: Arrastrar una pieza
Al tocar una pieza de la bandeja, la pieza SHALL ampliarse al tamaño de las celdas del tablero y seguir al dedo, desplazada hacia arriba para que el dedo no la tape.

#### Scenario: Empezar a arrastrar
- **WHEN** el jugador toca una pieza de la bandeja y mueve el dedo
- **THEN** la pieza se muestra a tamaño de tablero por encima del dedo y lo sigue

### Requirement: Soltar sobre el tablero
Al soltar, la pieza SHALL colocarse en las celdas más cercanas a su posición si la colocación es válida. Si no lo es, SHALL volver a su hueco de la bandeja.

#### Scenario: Soltar en sitio válido
- **WHEN** el jugador suelta la pieza con sus celdas sobre celdas libres
- **THEN** la pieza queda colocada en esas celdas y su hueco de la bandeja queda vacío

#### Scenario: Soltar en sitio inválido
- **WHEN** el jugador suelta la pieza sobre celdas ocupadas o fuera del tablero
- **THEN** la pieza vuelve a su hueco y el tablero no cambia

### Requirement: Orden libre
El jugador SHALL poder colocar las piezas de la tanda en cualquier orden.

#### Scenario: Empezar por la tercera
- **WHEN** el jugador arrastra primero la pieza del tercer hueco
- **THEN** puede colocarla igual que las demás

### Requirement: Reposición de la bandeja
Cuando se hayan colocado las 3 piezas de la tanda, la bandeja SHALL llenarse con una tanda nueva.

#### Scenario: Última pieza colocada
- **WHEN** el jugador coloca la última pieza de la bandeja
- **THEN** aparecen 3 piezas nuevas en los tres huecos

### Requirement: Una pieza a la vez
Solo SHALL poder arrastrarse una pieza a la vez. Los toques de otros dedos mientras se arrastra SHALL ignorarse.

#### Scenario: Segundo dedo
- **WHEN** el jugador arrastra una pieza y toca otra con un segundo dedo
- **THEN** la segunda pieza no se mueve y la primera sigue al primer dedo
