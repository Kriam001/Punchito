# Punchito — guía para Claude

Roguelike de cartas en Godot 4.5 (GDScript). Punchito es un robot que lucha poniendo cartas de partes del cuerpo (brazo, pierna, cabeza, accesorio) en slots.
Versión web: https://kriam001.github.io/Punchito/ (se despliega sola con cada push a `main`).

## Reglas de trabajo
- Responder siempre en **español**.
- **Commit y push solo cuando el usuario lo pida explícitamente.** "Haz el commit" no incluye el push.
- Los mensajes de commit se escriben en **español** y terminan con `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- **No subir nunca `.claude/launch.json`**: es una configuración local para previsualizar la versión web.
- Los archivos temporales (scripts de prueba, capturas) van al scratchpad, nunca al repo. `rm` está bloqueado: si algo se cuela en el repo, se mueve fuera con `mv`.
- Al terminar un cambio, dar un resumen de lo hecho y de cómo se ha verificado.
- Si se trabaja sin supervisión (de noche o en la nube), hacerlo en una rama propia, nunca en `main`.

## Probar el juego
- Godot: `C:/Users/panch/OneDrive/Escritorio/Godot.exe`.
- Scripts de prueba sin interfaz: `Godot.exe --path . -s script.gd -- args`, donde el script `extends SceneTree`.
  - No usar las clases globales (`class_name`) al compilar el script: cargarlas con `load("res://...")`.
  - Los autoloads se obtienen con `root.get_node("GameState")`.
  - Declarar el tipo en los arrays (`var picks: Array = ...`) para evitar errores de inferencia.
  - Para leer la mano, esperar a que termine de robar (unos 2,5 s).
  - Capturas: `root.get_texture().get_image().save_png(ruta)` tras unos cuantos frames.
- Simulador de balance: `python tools/balance/balance_sim.py [old]`. Las cifras de referencia y las reglas para escalar la dificultad están en `tools/balance/BALANCE.md`.
- Deploy: GitHub Actions (`.github/workflows/deploy-web.yml`). `gh` no está instalado; el estado de un run se consulta con curl a la API de GitHub.

## Estructura
- Escena principal: `scenes/map.tscn`.
- Autoloads: `Types` (enums compartidos como `CardSlotType` y `SlotUpgrade`), `GameState` (vida, tornillos, mazo, chips, entre combates), `AudioManager`, `OptionsMenu`.
- Gestores (`scripts/managers/`):
  - `combat_manager`: bucle de turnos.
  - `card_manager`: `ALL_CARD_SCENES` y `STARTER_CARD_SCENES`.
  - `slot_manager`, `score_manager`: ejecuciones por turno.
  - `rarity_table`: rarezas, probabilidades y precios.
- Cartas: un script en `scripts/cards/<parte>/` y una escena en `scenes/cards/<parte>/`. Hay que registrar cada carta en `CardManager.ALL_CARD_SCENES`.
- Chips:
  - `scripts/chips/slot_chips/` (se equipan en un slot) y `scripts/chips/player_chips/` (pasivos).
  - Hay que registrar cada chip en `ShopManager.ALL_CHIP_SCRIPTS`.
- Enemigos: `scripts/enemies/*.gd`, con `intro_pattern` y `loop_pattern` de `EnemyAction` (`scripts/enemies/enemy_actions/`).
- Estilo de los archivos: algunos scripts de carta usan espacios y otros tabuladores. Respetar siempre la indentación del archivo que se edita.

## Reglas del combate
- Slots de izquierda a derecha: NOTHING, ARM, ARM. Mano de 5 cartas y 1 GO por turno.
- Vida del jugador: 30. Se mantiene entre combates y la única cura es el chip Repair Kit.
- Debilidad combo: el enemigo tiene una lista de tipos de parte. Hay que jugar cartas de daño de esos tipos en ese orden; el progreso se reinicia en el turno del enemigo y la carta que rompe la cadena puede volver a empezarla. Preferir combos de 2 tipos: los de 3 son muy difíciles con el mazo inicial.
- Los slots deshabilitados se descuentan al final del turno del jugador. El Hacker los bloquea 2 turnos y luego deja 1 libre.

## Diseño de la carta (`scripts/cards/card.gd`, ver el comentario de cabecera)
- Nodos: CardFrame, CardNameBox, CardTypeBadge, CardArtBox (con CardArtIcon), CardTypeBox, CardEffectBox, CardSlotBonusBox.
- **La parte** (ARM, LEG, HEAD, ACCESORY) solo colorea la ilustración: `CardStyle.part_color`.
- **El subtipo** (`CardSubtype`: ATTACK, DEFENSE, POWER) se muestra con el símbolo bajo el nombre (`scripts/art/card_type_badge.gd`).
- **La rareza** (`Card.Rarity`: COMMON, UNCOMMON, RARE, MYTHIC) colorea la carta entera (bordes, cajas, marco y fondo) con `CardStyle.RARITY_PALETTES`:
  - común: gris/blanco
  - infrecuente: plata
  - rara: oro
  - mítica: rojo
- Los chips usan el mismo enum `Card.Rarity` (`var rarity`, asignada en `_init`).

## Rareza y economía (`RarityTable`)
- Probabilidad de aparición: común 80 %, infrecuente 15 %, rara 4 %, mítica 1 %. Si una rareza no tiene objetos en el pool, el resto de probabilidades se reajusta.
- Precio de las cartas: 10 / 18 / 30 / 45. Precio de los chips: 15 / 25 / 40 / 60.
- Cada combate ganado da entre 10 y 30 tornillos.
- Las cartas iniciales nunca salen en recompensas ni en la tienda.
