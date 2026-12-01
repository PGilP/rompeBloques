# piece-tray Specification

## Purpose

Define la bandeja de 3 piezas y cómo el jugador arrastra y suelta las piezas sobre el tablero con el dedo.

## Requirements

### Requirement: Bandeja de tres huecos
La bandeja SHALL mostrar debajo del tablero tres huecos, cada uno con una pieza de la tanda actual o vacío si esa pieza ya se colocó. Las piezas SHALL mostrarse a menor tamaño que en el tablero, directamente sobre el fondo (sin panel) y con una sombra suave debajo. En el modo fantasía, la bandeja SHALL mostrar además el hueco mágico como un círculo, distinguible de los otros tres, con su hechizo o vacío; cuando guarda un hechizo, el círculo SHALL tener un aura que late.

#### Scenario: Inicio de tanda
- **WHEN** llega una tanda nueva
- **THEN** los tres huecos muestran una pieza cada uno

#### Scenario: Bandeja de fantasía
- **WHEN** empieza una partida de fantasía
- **THEN** la bandeja muestra los tres huecos de piezas y el hueco mágico vacío, como un círculo tenue

#### Scenario: Hechizo guardado
- **WHEN** el hueco mágico guarda un hechizo
- **THEN** el círculo muestra el hechizo y un aura que late

### Requirement: Arrastrar una pieza
Cuando el jugador toca una pieza de la bandeja y desplaza el dedo, la pieza SHALL ampliarse al tamaño de las celdas del tablero y seguir al dedo, desplazada hacia arriba para que el dedo no la tape. Mientras el dedo no se desplace, la pieza SHALL quedarse en su hueco sin moverse ni ampliarse. Esto se aplica en los dos modos.

#### Scenario: Empezar a arrastrar
- **WHEN** el jugador toca una pieza de la bandeja y mueve el dedo
- **THEN** la pieza se muestra a tamaño de tablero por encima del dedo y lo sigue

#### Scenario: Tocar sin mover
- **WHEN** el jugador toca una pieza de la bandeja y levanta el dedo sin moverlo
- **THEN** la pieza no sale de su hueco ni cambia de tamaño (en el modo con giro, solo gira)

### Requirement: Girar una pieza tocándola
En el modo con giro, tocar una pieza de la bandeja sin desplazar el dedo SHALL girarla 90° en sentido horario, con una animación de como máximo 0,2 segundos, y dejarla en su hueco, sin que llegue a levantarse. Si el dedo se desplaza, es un arrastre normal y la pieza no SHALL girar.

#### Scenario: Tocar para girar
- **WHEN** en el modo con giro el jugador toca la T que apunta hacia abajo y levanta el dedo sin moverlo
- **THEN** la pieza gira con una animación breve y queda en su hueco como la T que apunta hacia la izquierda

#### Scenario: Cuatro toques
- **WHEN** en el modo con giro el jugador toca 4 veces la misma pieza
- **THEN** la pieza vuelve a su orientación inicial

#### Scenario: Arrastrar no gira
- **WHEN** en el modo con giro el jugador toca una pieza y la arrastra hasta el tablero
- **THEN** la pieza se coloca con la orientación que tenía, sin girar

#### Scenario: Pieza girada que vuelve a caber
- **WHEN** en el modo con giro una línea de 4 vertical no cabe pero en horizontal sí, y el jugador la gira
- **THEN** la pieza queda en horizontal y puede colocarse en el hueco horizontal

### Requirement: Girar no es una jugada
Girar una pieza no SHALL contar como colocación: no cambia la puntuación, la racha ni el tablero. Con la partida terminada no SHALL poder girarse ninguna pieza.

#### Scenario: Girar no puntúa
- **WHEN** en el modo con giro el jugador gira una pieza
- **THEN** la puntuación, la racha y el tablero no cambian

#### Scenario: Partida terminada
- **WHEN** se muestra la pantalla de fin de partida y el jugador toca una pieza de la bandeja
- **THEN** la pieza no gira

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
Solo SHALL poder arrastrarse una pieza a la vez. Los toques de otros dedos mientras se arrastra SHALL ignorarse. En el modo fantasía, el hechizo del hueco mágico cuenta como una pieza más a estos efectos.

#### Scenario: Segundo dedo
- **WHEN** el jugador arrastra una pieza y toca otra con un segundo dedo
- **THEN** la segunda pieza no se mueve y la primera sigue al primer dedo

#### Scenario: Hechizo con un segundo dedo
- **WHEN** el jugador arrastra una pieza y toca el hechizo del hueco mágico con un segundo dedo
- **THEN** el hechizo no se mueve

### Requirement: Tamaño de las piezas en la bandeja
Las piezas de la bandeja SHALL mostrarse a unos dos tercios del tamaño de celda del tablero (entre el 60 % y el 70 %), siempre que quepan enteras en su hueco. Una pieza que a ese tamaño no quepa SHALL reducirse lo justo para caber. La bandeja SHALL caber en pantalla junto al tablero en proporciones 9:16 o más altas.

#### Scenario: Pieza pequeña en la bandeja
- **WHEN** la bandeja muestra un cuadrado de 2×2
- **THEN** cada celda de la pieza mide entre el 60 % y el 70 % de una celda del tablero

#### Scenario: Pieza que no cabe
- **WHEN** la bandeja muestra una línea de 5 en la partida de fantasía (con el hueco mágico)
- **THEN** la línea se ve entera dentro de su hueco, algo más pequeña que las demás piezas

#### Scenario: Pantalla 9:16
- **WHEN** se muestra la partida en una pantalla 9:16
- **THEN** la cabecera, la puntuación, el tablero y la bandeja caben sin solaparse
