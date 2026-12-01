# Spec Delta

## ADDED Requirements

### Requirement: Brillo de los bloques de Neón
En el estilo Neón, cada bloque SHALL tener alrededor un halo de luz del color de su familia, claramente visible sobre el fondo y que se difumina hacia fuera, como un tubo de neón. El halo SHALL verse en el tablero, en la bandeja, en la pieza que se arrastra, en el logo y en la muestra del selector, y no SHALL tapar las celdas vecinas hasta el punto de confundir qué celdas están ocupadas.

#### Scenario: Bloque con halo
- **WHEN** hay un bloque en el tablero con el estilo Neón
- **THEN** se ve un resplandor de su color alrededor, que se desvanece hacia fuera

#### Scenario: Celdas vecinas legibles
- **WHEN** en Neón hay un bloque con celdas vacías a su lado
- **THEN** las celdas vacías se siguen viendo vacías

### Requirement: Fondo de Neón con profundidad
El fondo del estilo Neón SHALL mostrar una rejilla en perspectiva que se aleja hacia un horizonte y al menos dos resplandores suaves de color, sin nada que se mueva. SHALL verse tanto en el menú como en la partida, y SHALL ser lo bastante tenue para que el tablero y las piezas destaquen sobre él.

#### Scenario: Fondo en la partida
- **WHEN** se juega una partida con el estilo Neón
- **THEN** detrás del tablero se ven la rejilla en perspectiva y los resplandores, y el tablero destaca sobre ellos

#### Scenario: Otros estilos
- **WHEN** se juega con cualquier estilo que no sea Neón
- **THEN** su fondo se ve igual que antes

### Requirement: Letra pixel en Pixel art
En el estilo Pixel art, todos los textos del juego SHALL mostrarse con una letra de píxeles dibujada por código, sin recursos externos: etiquetas, botones, textos flotantes, letras del logo y números de las casillas de fantasía. La letra SHALL incluir mayúsculas, números, las vocales con tilde, la Ñ y los signos que usa el juego (¡ ! ¿ ? : . , - + × %). Los demás estilos SHALL seguir con la letra actual.

#### Scenario: Menú en Pixel art
- **WHEN** se muestra el menú con el estilo Pixel art
- **THEN** los botones, los interruptores, el título del selector y el logo usan la letra de píxeles

#### Scenario: Cambio a Pixel art en la partida
- **WHEN** el tablero se vacía y el juego pasa a Pixel art
- **THEN** la puntuación, el récord y el aviso "¡NUEVO ESTILO: PIXEL ART RETRO!" se ven con la letra de píxeles

#### Scenario: Salir de Pixel art
- **WHEN** el juego pasa de Pixel art a otro estilo
- **THEN** los textos vuelven a la letra normal

#### Scenario: Tildes y signos
- **WHEN** en Pixel art se muestra "¡TABLERO LIMPIO!" o "MODO FANTASÍA"
- **THEN** los signos ¡ ! y la Í se ven con la letra de píxeles
