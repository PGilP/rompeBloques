# Spec Delta

## ADDED Requirements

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

## MODIFIED Requirements

### Requirement: Contenido del menú principal
El menú principal SHALL mostrar el nombre del juego como un logo formado por bloques, el récord de la combinación de modos elegida en los interruptores, un botón "Jugar", los interruptores "Girar piezas" y "Modo fantasía", un botón "Leyenda" que abre la leyenda del modo fantasía, y el selector de estilo inicial. Cada letra del logo SHALL ir dentro de un bloque dibujado con el estilo seleccionado. Su fondo SHALL usar el estilo seleccionado.

#### Scenario: Abrir el menú
- **WHEN** se muestra el menú principal con el interruptor "Modo fantasía" activado
- **THEN** se ven el nombre "RompeBloques" formado por bloques con una letra cada uno, el récord, el botón "Jugar", los interruptores "Girar piezas" y "Modo fantasía", el botón "Leyenda" y el selector de estilo

#### Scenario: Logo con el estilo seleccionado
- **WHEN** el jugador selecciona otro estilo desbloqueado en el selector
- **THEN** los bloques del logo pasan a dibujarse con ese estilo y las letras siguen siendo legibles
