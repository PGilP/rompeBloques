# Spec Delta

## ADDED Requirements

### Requirement: Previsualización de hechizos
Mientras se arrastra un hechizo sobre una celda donde se puede usar, SHALL resaltarse la zona a la que afectará: el 3x3 de la Bomba, la fila o columna del Rayo, todas las criaturas en el caso de la Escarcha, o la criatura de Purificar. Sobre una celda donde no se puede usar no SHALL resaltarse nada.

#### Scenario: Arrastrar la Bomba
- **WHEN** el jugador arrastra la Bomba sobre la celda (4,4)
- **THEN** se resaltan las celdas de (3,3) a (5,5)

#### Scenario: Purificar sobre una celda vacía
- **WHEN** el jugador arrastra Purificar sobre una celda sin criatura
- **THEN** no se resalta nada

### Requirement: Golpes visibles
En el modo fantasía, cada golpe a una criatura o a la piedra que no la vence SHALL verse con una animación breve, y su nuevo estado (por ejemplo, agrietado) SHALL quedar visible en su celda.

#### Scenario: Golem agrietado
- **WHEN** una línea golpea a un Golem intacto
- **THEN** el Golem se sacude brevemente y desde entonces se ve agrietado

## MODIFIED Requirements

### Requirement: Textos flotantes
Al eliminar líneas SHALL mostrarse brevemente sobre el tablero un texto con los puntos ganados. SHALL añadirse "¡Combo xN!" si la racha es 2 o más, y "¡Tablero limpio!" si el tablero quedó vacío. En el modo fantasía, los puntos de criaturas, de Cofres y de hechizos sobrantes SHALL mostrarse también como texto flotante, junto a la celda que los ha dado.

#### Scenario: Línea con racha
- **WHEN** una colocación elimina una línea y la racha pasa a 3
- **THEN** aparecen los puntos ganados y "¡Combo x3!", que se desvanecen solos

#### Scenario: Tablero limpio
- **WHEN** una colocación deja el tablero vacío
- **THEN** aparece "¡Tablero limpio!" junto a los puntos ganados

#### Scenario: Colocación sin líneas
- **WHEN** una colocación no elimina líneas ni da puntos de fantasía
- **THEN** no aparece ningún texto flotante

#### Scenario: Romper un Golem
- **WHEN** una colocación rompe un Golem agrietado
- **THEN** aparece "+150" junto a la celda donde estaba el Golem
