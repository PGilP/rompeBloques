# Spec Delta

## MODIFIED Requirements

### Requirement: Zonas de la pantalla de juego
La pantalla de juego SHALL tener cuatro zonas de arriba abajo: cabecera (récord a la izquierda y pausa a la derecha), puntuación actual, cuadrícula y bandeja de piezas. Ni la cabecera ni la bandeja SHALL ir dentro de un panel: se dibujan directamente sobre el fondo. La cabecera SHALL respetar la zona segura de la pantalla.

#### Scenario: Distribución vertical
- **WHEN** se muestra la pantalla de juego
- **THEN** la cabecera está arriba, la puntuación justo encima de la cuadrícula y la bandeja de piezas debajo, sin solaparse

#### Scenario: Pantalla con notch
- **WHEN** el móvil tiene un notch en la parte de arriba
- **THEN** la corona del récord y el botón de pausa quedan por debajo del notch y se pueden tocar
