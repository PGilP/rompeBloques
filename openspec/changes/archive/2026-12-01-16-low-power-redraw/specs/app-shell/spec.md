# Spec Delta

## ADDED Requirements

### Requirement: Redibujar solo cuando algo cambia
Para ahorrar batería, el juego SHALL redibujar la pantalla solo cuando algo cambia: un toque, una animación en marcha o un cambio en lo que se muestra. Mientras la pantalla está quieta y no hay ninguna animación en marcha, no SHALL redibujarla. Las animaciones SHALL verse igual de fluidas que sin este ahorro.

#### Scenario: Partida quieta
- **WHEN** en una partida sin hechizo guardado el jugador no toca la pantalla durante unos segundos y no hay ninguna animación en marcha
- **THEN** el juego no redibuja la pantalla durante ese tiempo (como mucho, algún fotograma suelto)

#### Scenario: Volver a tocar
- **WHEN** tras un rato con la partida quieta el jugador arrastra una pieza
- **THEN** la pieza sigue al dedo con fluidez desde el primer momento

#### Scenario: Animaciones fluidas
- **WHEN** el jugador coloca una pieza que completa una línea
- **THEN** la colocación, el borrado de la línea y la puntuación contando se ven igual de fluidos que antes
