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
- **No perder información entre sesiones:** cuando la conversación se vaya a compactar, al terminar una tarea y al cerrar una sesión, añadir a este archivo lo importante que se haya decidido. Eso incluye reglas nuevas, cambios de mecánicas o números, convenciones e ideas pendientes. Si no hay nada nuevo, no se toca. Mantener al día la sección "Pendientes e ideas" y quitar lo que ya esté hecho.

## Trabajo en paralelo (varias sesiones y ramas)
El usuario trabaja con una sesión por tema (enemigos, chips, mapa…), cada una en su propia rama `claude/<tema>-<sufijo>` sacada de `main`. Hay una sesión coordinadora que crea las demás, vigila el orden y fusiona.
- **Quién es dueño de qué:**
  - **Mecánicas base:** estados (bufos y debufos), palabras clave y ganchos del combate. Toca `scripts/statuses/`, `scripts/keywords.gd`, `scripts/Types.gd`, los helpers genéricos de `card.gd` y `chip.gd`, y las partes de estados y ganchos de `player.gd`, `enemy.gd`, `combat_manager.gd` y `score_manager.gd`. Va primero: las demás sesiones esperan a que se fusione en `main` para usar lo nuevo.
  - **Cartas:** `scripts/cards/`, `scenes/cards/`, `card_art_icon.gd` y `CardManager.ALL_CARD_SCENES`.
  - **Chips:** `scripts/chips/` y `ShopManager.ALL_CHIP_SCRIPTS`.
  - **Enemigos:** `scripts/enemies/` y `scenes/enemies/`.
  - **Mapa:** `scripts/map/`, `scenes/map.tscn` y los nodos del mapa (tienda, descanso, forja, eventos).
  - Si una carta, un chip o un enemigo necesita un estado o un gancho nuevo, no se crea en su sesión: se pide a la sesión de mecánicas.
- **Cada sesión se queda en su tema.** No edites archivos de otro tema (por ejemplo, la sesión del mapa no toca `scripts/chips/` ni `scripts/enemies/`) salvo que el usuario lo pida expresamente.
- **Una funcionalidad que cruza temas la hace entera una sola sesión.** Ejemplo: "mejorar chips en una forja" lleva la mejora del chip y el nodo del mapa en la misma rama. Si no está claro qué sesión la hace, pregunta al usuario antes de empezar.
- **Nunca uses código que todavía no esté en tu rama.** Si necesitas algo que hará otra sesión (una función, un campo, una escena), no lo inventes ni lo llames por adelantado. Para, avisa al usuario de la dependencia y sigue con otra parte del trabajo.
- **Primero lo que se necesita, después lo que lo usa.** Lo que se necesita se fusiona en `main` primero. Después, la rama que lo usa trae `main` (`git merge main`) y entonces lo utiliza.
- **Ramas cortas y fusiones frecuentes.** Terminar en trozos pequeños y probados, y fusionarlos en `main` (siempre con permiso del usuario). Después de cada fusión en `main`, las demás ramas deben traer `main` antes de seguir.
- **Probar después de fusionar, no solo antes.** Git no detecta los conflictos de lógica: una llamada a una función que no existe se fusiona "limpia" y falla al jugar. Después de juntar ramas, arrancar el juego en Godot y comprobar que no hay errores.
- **Fusionar solo con permiso del usuario.** Ninguna sesión fusiona otras ramas en `main` ni en la suya sin que el usuario lo pida.
- **Cambios en `CLAUDE.md`:** si una sesión lo modifica en su rama, el cambio solo llega a las demás cuando se fusiona en `main`. Las reglas que afectan a todas se cambian mejor desde la sesión coordinadora, directamente en `main`.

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
- **Papel de cada parte:**
  - ARM: el daño principal. Golpea o protege, con como mucho una palabra clave.
  - LEG: menos daño. Rompe el escudo del enemigo, da ventajas temporales y ayuda con los combos.
  - HEAD: el "cerebro". Potencia cartas o slots, planifica y lee al enemigo. Pocas y fuertes.
  - ACCESORY: ventajas permanentes durante el combate. Pocas y fuertes.
- Los poderes permanentes llevan **Purge** para que no se acumulen sin límite.
- Las defensas de LEG van en `scripts/cards/leg/ability/` y `scenes/cards/leg/ability/`.

## Rareza y economía (`RarityTable`)
- Probabilidad de aparición: común 80 %, infrecuente 15 %, rara 4 %, mítica 1 %. Si una rareza no tiene objetos en el pool, el resto de probabilidades se reajusta.
- Precio de las cartas: 10 / 18 / 30 / 45. Precio de los chips: 15 / 25 / 40 / 60.
- Cada combate ganado da entre 10 y 30 tornillos.
- Las cartas iniciales nunca salen en recompensas ni en la tienda.

## Pendientes e ideas
- **Cartas pendientes (bloque B del plan de cartas):** 17 cartas esperan a la base de mecánicas: Steel wall, Titan fist, Sweep, Sidestep, Springboard, Tornado kick, Phantom step, Battle plan, Analyze, Reboot, Predict, Overclock, Mastermind, Steel plating, Jet thrusters, Spiked knuckles y Reactor core. El plan está en `C:/Users/panch/.claude/plans/punchito-plan-cartas.md`. Se descartaron las cartas que usaban Staggered o Exposed.
- **Bonus de slot inalcanzables:** Head shield y Dumbell lift tienen bonus de slot que no se pueden activar, porque no hay slot HEAD ni ACCESSORY. Solo funcionan con el Rainbow Chip.
- **Palabras clave sin usar:** Chain (HEAD) y Short-circuit existen en el código, pero ninguna carta ni enemigo los usa.
- **Cartas míticas:** de momento no hay ninguna. El único objeto mítico es el chip Parallel Processor.
- **Vida justa:** la vida se mantiene entre combates y solo cura el Repair Kit. Valorar alguna cura entre combates (ver `tools/balance/BALANCE.md`).
- **Móvil:** quedan bandas negras a los lados en algunas pantallas. Se ofreció quitarlas, aún sin decidir.
