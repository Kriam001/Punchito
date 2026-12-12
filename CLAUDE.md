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
  - **Personajes:** `scripts/characters/characters.gd` y la pantalla de selección (`scripts/character_select_screen.gd`, `scenes/character_select.tscn`).
  - Si una carta, un chip o un enemigo necesita un estado o un gancho nuevo, no se crea en su sesión: se pide a la sesión de mecánicas.
- **Cada sesión se queda en su tema.** No edites archivos de otro tema (por ejemplo, la sesión del mapa no toca `scripts/chips/` ni `scripts/enemies/`) salvo que el usuario lo pida expresamente.
- **Una funcionalidad que cruza temas la hace entera una sola sesión.** Ejemplo: "mejorar chips en una forja" lleva la mejora del chip y el nodo del mapa en la misma rama. Si no está claro qué sesión la hace, pregunta al usuario antes de empezar.
- **Nunca uses código que todavía no esté en tu rama.** Si necesitas algo que hará otra sesión (una función, un campo, una escena), no lo inventes ni lo llames por adelantado. Para, avisa al usuario de la dependencia y sigue con otra parte del trabajo.
- **Primero lo que se necesita, después lo que lo usa.** Lo que se necesita se fusiona en `main` primero. Después, la rama que lo usa trae `main` (`git merge main`) y entonces lo utiliza.
- **Ramas cortas y fusiones frecuentes.** Terminar en trozos pequeños y probados, y fusionarlos en `main` (siempre con permiso del usuario). Después de cada fusión en `main`, las demás ramas deben traer `main` antes de seguir.
- **Probar después de fusionar, no solo antes.** Git no detecta los conflictos de lógica: una llamada a una función que no existe se fusiona "limpia" y falla al jugar. Después de juntar ramas, arrancar el juego en Godot y comprobar que no hay errores.
- **Fusionar en `main` solo con permiso del usuario.** Ninguna sesión fusiona ramas en `main`, ni la rama de otra sesión en la suya, sin que el usuario lo pida.
  - Excepción: traer `main` a la propia rama (`git merge main`) sí se puede hacer cuando lo pida la sesión coordinadora, sin esperar al usuario. Es lo que toca después de cada fusión en `main`.
- **Cambios en `CLAUDE.md`:** si una sesión lo modifica en su rama, el cambio solo llega a las demás cuando se fusiona en `main`. Las reglas que afectan a todas se cambian mejor desde la sesión coordinadora, directamente en `main`.

## Probar el juego
- Godot: `C:/Users/panch/OneDrive/Escritorio/Godot.exe`.
- Scripts de prueba sin interfaz: `Godot.exe --path . -s script.gd -- args`, donde el script `extends SceneTree`.
  - No usar las clases globales (`class_name`) al compilar el script: cargarlas con `load("res://...")`.
  - Los autoloads se obtienen con `root.get_node("GameState")`.
  - Declarar el tipo en los arrays (`var picks: Array = ...`) para evitar errores de inferencia.
  - Para leer la mano, esperar a que termine de robar (unos 2,5 s).
  - Capturas: `root.get_texture().get_image().save_png(ruta)` tras unos cuantos frames.
- Simulador de balance: un script por personaje, porque cada uno se equilibra por separado: `python tools/balance/balance_punchito.py` (también `balance_marta.py` y `balance_miytko.py`). El motor común es `balance_sim.py` (`balance_sim.py old` = Punchito sin pasiva contra los enemigos antiguos). Al cambiar un personaje en `characters.gd`, cambiar también su script. Las cifras de referencia y las reglas para escalar la dificultad están en `tools/balance/BALANCE.md`.
- Después de fusionar ramas que añaden clases nuevas (`class_name`), ejecutar `Godot.exe --headless --path . --import` antes de las pruebas. Si no, salen errores falsos de "Could not find type".
- Versión web instalable: guarda el juego en caché. El `head_include` de `export_presets.cfg` (generado con un script de Python) hace que se actualice y se recargue sola cuando hay un deploy nuevo. Si el usuario no ve un cambio en el móvil, lo primero es sospechar de la caché.
- **Herramientas de debug del combate** (botones a la izquierda de `combat_ui`):
  - "Add card to hand" y "Add chip": elegir cualquier carta o chip.
  - "Edit slots", "Statuses" y "Slot statuses" abren `DebugCombatPanel` (`scripts/debug_combat_panel.gd`), un panel a la izquierda que deja ver el combate y se queda abierto hasta cerrarlo.
    - **Statuses:** dar o quitar cualquier estado al jugador o al enemigo, con X, turnos y "Next turn". También escudo, Break, Strength, daño, curar, stagger y robar más.
    - **Slot statuses:** quemar, potenciar, bloquear o recablear (a la parte elegida) cualquier slot, quitar cada estado, y añadir o quitar puertos y el chip.
    - **Edit slots:** cambiar el tipo de cada slot, reordenarlos, quitarlos (su carta vuelve a la mano) y añadir slots de cualquier tipo, hasta `player_max_slots`.
  - Lo que se cambia con el panel solo dura el combate: no toca `GameState`.
  - Al añadir un estado, una mecánica o un tipo de slot nuevo, añadirlo también al panel.
- Deploy: GitHub Actions (`.github/workflows/deploy-web.yml`). `gh` no está instalado; el estado de un run se consulta con curl a la API de GitHub.

## Estructura
- **Fuente:** Open Sans SemiBold (`fonts/OpenSans-SemiBold.woff2`, la misma que trae Godot), importada en modo **MSDF** y puesta como `default_font` del tema. MSDF redibuja las letras nítidas a cualquier escala; sin ella, el texto escalado se rompe por el filtro de pixel art del proyecto. El rango MSDF es 16 para que quepa el contorno del brillo de las líneas activas (con 8 desaparecía). La fuente MemoryPro (`memory-pro-v1/`) no se usa.
- **Combate al 80 %** (`scenes/combat_ui.tscn`): la mano (`HandZone`), la zona de comandos (`CommandZone`), las pilas y el GO tienen `scale` 0,8, anclados abajo; el jugador y el enemigo no se escalan. Así caben 5 slots sin solaparse y el combate tiene más sitio. La zona de comandos ocupa el mismo ancho en pantalla (su rectángulo mide 1280 en su propio espacio). Normas:
  - Para mezclar el tamaño de una carta con posiciones globales se usa `card.get_card_screen_size()`, nunca `get_card_size()` (que es el tamaño sin escalar).
  - Para colocar algo en un slot se trabaja en su espacio: `slot.to_global(...)` (ver `_card_pos_in_slot` en `card_interaction_manager.gd`). En la mano, `hand_zone.to_local(...)`.
  - `Deck.DRAW_PILE_CENTER` y `DISCARD_PILE_CENTER` deben coincidir con las pilas de la escena.
- Escena principal: `scenes/map.tscn`. Si `GameState.selected_character` está vacío (partida nueva), el mapa manda a la pantalla de selección de personaje.
- Autoloads: `Types` (enums compartidos como `CardSlotType` y `SlotUpgrade`), `GameState` (vida, tornillos, mazo, chips, entre combates), `AudioManager`, `OptionsMenu`.
- Gestores (`scripts/managers/`):
  - `combat_manager`: bucle de turnos.
  - `card_manager`: `ALL_CARD_SCENES` y `STARTER_CARD_SCENES`.
  - `slot_manager`, `score_manager`: ejecuciones por turno.
  - `rarity_table`: rarezas, probabilidades y precios.
- Cartas: un script en `scripts/cards/<parte>/` y una escena en `scenes/cards/<parte>/`. Hay que registrar cada carta en `CardManager.ALL_CARD_SCENES`.
- Chips:
  - `scripts/chips/slot_chips/` (se equipan en un slot) y `scripts/chips/player_chips/` (pasivos).
  - `scripts/chips/card_chips/` (chips de carta): se enchufan en una carta del mazo. Heredan de `CardChip` (`can_apply_to`, `apply_to_card` y `card_text`, la línea que se añade al texto de la carta).
  - Hay que registrar cada chip en `ShopManager.ALL_CHIP_SCRIPTS` y en la lista de `debug_chip_picker_screen.gd`.
- **Forma de los chips** (`scripts/art/chip_icon.gd`, `ChipIcon.make`, elegida por la clase del chip): cada tipo es una pieza de ordenador con su símbolo encima, para que se distingan y peguen con el robot al que se le ponen componentes.
  - Chips de jugador: **CPU**, con patillas en los cuatro lados (también en la barra de chips del combate, ya sin recuadro).
  - Chips de slot: **memoria RAM**, con chips negros y contactos dorados. Es más corta que una real (`RAM_ASPECT` 1,75) para que quepan 3 bajo cada slot con holgura (lo pidió el usuario). Los puertos del slot son zócalos de RAM (`scripts/art/ram_socket.gd`, `RamSocket`, 52×28) donde se ve el módulo enchufado; la tira crece con el número de puertos.
  - Chips de carta: **memoria USB**. Enchufada en un puerto del lateral de la carta (`CardChipPorts`) no se ve su conector metálico, que está dentro del puerto (`ChipIcon.plugged`). El puerto es pequeño (10×14, del tamaño del conector; un puerto cada 25 px) y el cuerpo del USB (40×19) tapa su lado izquierdo, como si estuviera metido. En el hueco que queda a la derecha asoma un filo del conector plateado (así lo eligió el usuario).
  - En la tienda los chips se ven sin recuadro de fondo, solo con su forma; al pasar el ratón se iluminan y crecen un poco, y al comprarlos se oscurecen.
  - `ChipIcon.aspect_of(chip)` da la proporción (la RAM y el USB son alargados) para reservar el hueco. `make(chip, tamaño, false)` dibuja solo el símbolo.
- Chips de carta:
  - Cada carta tiene `chip_ports` huecos, 1 por defecto, dibujados como puertos USB en el lateral izquierdo (`CardChipPorts`).
  - Los chips de cada carta se guardan en `GameState.deck_card_chips`, una lista paralela a `deck_card_scenes` con las rutas de los chips de cada carta. API: `add_chip_to_card`, `remove_chip_from_card`, `replace_card_chip` y `get_card_chips`.
  - Las cartas del mazo se crean siempre con `GameState.instantiate_deck_card(i)`, que les pone sus chips y fija `card.deck_index`. Lo usan el mazo del combate y el visor del mazo.
  - Los chips son parte de la carta y se ven en todos los visores. Las pilas de robo y descarte se abren con `OptionsMenu.open_card_list`, pasando por cada carta `{"path": ruta, "chips": card.get_chip_paths()}`; el visor la rehace con `Card.make_with_chips(ruta, chips)`. Así se ven también los chips de cartas que no son del mazo.
  - Al conseguir uno se elige la carta en `CardChipTargetScreen`. Salen en gris las cartas que no pueden llevarlo: sin hueco libre, Scrap, o que ya tienen esa palabra clave.
  - En la tienda solo se cobra al elegir la carta; si se cancela, no se compra. En la recompensa, si se cancela, el chip queda sin recoger. Los chips de carta salen siempre, aunque ninguna carta pueda llevarlos: en ese caso la pantalla lo dice y solo deja salir.
  - Primeros chips: Formatting (común, Purge), RAM (infrecuente, Buffer) y Booster (mítico, Empowered).
- Enemigos: `scripts/enemies/*.gd`, con `intro_pattern` y `loop_pattern` de `EnemyAction` (`scripts/enemies/enemy_actions/`).
  - Categorías: normales, veteranos y campeones (el jefe). Las listas son `NORMAL_ENEMIES`, `NORMAL_ENEMIES_FIRST` (primera columna), `VETERAN_ENEMIES` y `CHAMPION_ENEMIES`, en `game_state.gd`. Hay que añadir cada enemigo nuevo a su lista y a `ENEMY_NAMES`.
  - `EnemyApplyStatusAction.new(func(): return XStatus.new(...), en_jugador)` da un estado al propio enemigo o al jugador. Para que el enemigo empiece el combate con un estado, se añade en su `_ready()`, después de `super._ready()` (Spiky Bot).
  - Otras acciones: `EnemyChargedAction.new(accion)` (cargada), `EnemyAddCardAction.new(ruta, n)` (mete cartas, como Rusted scrap, en el descarte), `EnemyRewireAction.new(turnos)` (recablea un slot) y `EnemyMultiAction.new([a, b])` (varias acciones en el mismo turno, como Defensa + Fortified).
  - Momentum en un enemigo: se da con duración 2 en el turno anterior al ataque, así la intención ya muestra el daño aumentado (Overclocker).
  - Sprites: `sprites/Punchito_<enemigo>.png` (235×287), dibujados con trazo de rotulador sobre fondo blanco.
- Estilo de los archivos: algunos scripts de carta usan espacios y otros tabuladores. Respetar siempre la indentación del archivo que se edita.

## Reglas del combate
- Mano de 5 cartas y 1 GO por turno. Para cambiar los GO por turno se usa `ScoreManager.change_executions_per_turn(n)`, que cambia también los que quedan en el turno actual (así el Parallel Processor sirve en cuanto se consigue). La vida se mantiene entre combates; curan el chip Repair Kit y la zona de descanso.
- **Personajes** (`scripts/characters/characters.gd`, primera iteración): cada uno tiene vida, slots, pasiva, mazo inicial y pool de cartas. Mazo y pool vacíos = los de Punchito. La pasiva suma o resta golpes a las cartas ATTACK de una parte, dentro de `Card.get_strength_bonus()`. Para leer la vida máxima, los slots o el pool se usan `GameState.get_player_max_hp()`, `get_slot_layout()` y `get_card_pool()`, nunca un número fijo.
  - **Punchito** (por defecto): 30 de vida; slots NOTHING, ARM, ARM; puñetazos +1 y patadas -1.
  - **Marta:** 25 de vida; slots LEG, LEG, NOTHING; patadas +1 y puñetazos -1.
  - **Miytko:** 35 de vida; slots HEAD, HEAD, HEAD; ataques de cabeza +2.
- Debilidad combo: el enemigo tiene una lista de tipos de parte. Hay que jugar cartas de daño de esos tipos en ese orden; el progreso se reinicia en el turno del enemigo y la carta que rompe la cadena puede volver a empezarla. Preferir combos de 2 tipos: los de 3 son muy difíciles con el mazo inicial.
  - **Completar el combo le baja la guardia al enemigo** (en prueba desde el 11-12-2026; antes aturdía siempre y era demasiado fuerte):
    - Le pone **Exposed** 2 turnos: lo que queda del turno del jugador y el siguiente.
    - Le llena la **barra de stagger** `stagger_per_combo` % (50 por defecto, así que hacen falta 2 combos; un enemigo puede bajarlo).
    - Cuando la barra llega al 100 %, el enemigo queda **aturdido** (Stunned): pierde su siguiente turno y la acción de ese turno (el patrón avanza). Si estaba cargando, también pierde la carga ("INTERRUPTED").
    - La barra se vacía al acabar el turno aturdido y no baja sola entre combos.
    - API: `Enemy.add_stagger(n)`, `stagger` y `STAGGER_MAX` (100).
    - El gancho `on_weakness_combo_triggered()` sigue existiendo; quien lo sobrescriba debe llamar a `super()` para mantener Exposed y el stagger.
  - **Barra de debilidad** (`enemy.gd`, `_build_weakness_badges`): muestra los iconos de `PartIcons`, apagados (35 % del color) hasta que se acierta cada paso. Debajo, en el mismo recuadro (ahora de 34 px de alto), va la barra de stagger (`scripts/ui/stagger_bar.gd`, `StaggerBar`): naranja, con una raya por cada combo que hace falta, y amarilla cuando está llena. El fondo (`StyleBoxFlat_weak` en `scenes/enemy.tscn`) es gris medio, `Color(0.5, 0.5, 0.52, 0.95)`, elegido entre 6 pruebas para que se vean los iconos apagados (sobre todo la bota y la cabeza) y el texto blanco "WEAKNESS". Si cambia el color de las letras o de los iconos, revisar el contraste del fondo.
- Los slots deshabilitados se descuentan al final del turno del jugador. El Hacker los bloquea 2 turnos y su patrón tiene 4 pasos, así que deja respiro antes del siguiente bloqueo.
- **Recableado** (`SlotUpgrade.REWIRED`, `slot.apply_rewire(turnos)`): el slot cambia temporalmente a ARM, LEG o HEAD, al azar y distinto del suyo, así que el bonus de slot lo activa otra parte. El slot NOTHING no se recablea (`can_rewire()`). Dura 2 turnos del jugador por defecto y se descuenta al final de su turno, como DISABLED; después vuelve a `original_slot_type`. No se acumula: si se reaplica, solo renueva los turnos. El slot muestra su tipo nuevo y una insignia ⟳ con los turnos que le quedan. `is_rewired()` y `end_rewire()` completan la API. El Firewall y la elección del slot los gestiona la acción del enemigo (Magnet Bot, sesión de enemigos).

## Estados (`scripts/statuses/`, ver el comentario de `status.gd`)
- Todos heredan de `Status`. El jugador y el enemigo tienen la misma API: `add_status(estado, next_turn)`, `remove_status`, `has_status`, `get_status`, `get_status_stacks`, `gain_shield`, `break_shield` y `take_status_damage`.
- **Cómo se ven** (`StatusList.render(caja, fila)`, `scripts/ui/status_icon.gd`): cada estado es un icono redondo con su símbolo y su color, en una fila debajo de la barra de vida (`status_icons`), de izquierda a derecha según se consiguen. En la esquina lleva la X o, si no tiene, los turnos que quedan; los que esperan al turno siguiente se ven medio transparentes. Solo al pasar el ratón por un icono sale su panel de siempre, al lado del personaje (a la izquierda del jugador y a la derecha del enemigo, en `status_container`). Un estado nuevo necesita su símbolo en `StatusIcon._draw_glyph` (si no, sale su inicial).
- `targets` dice quién puede llevar el estado. `PlayerStatus` es solo para el jugador (Strength, Short-circuit) y `EnemyStatus` solo para el enemigo. Los comunes heredan de `Status`.
- **Duración:** se descuenta al final del turno de quien lleva el estado; -1 = hasta que se quite o se gaste. `add_status(estado, true)` lo deja en espera hasta el siguiente turno de quien lo lleva. Así funciona Short-circuit "el turno siguiente", y también un enemigo que se da un bufo, porque solo actúa una vez por turno.
- **Stacks:** la X del estado. Si se aplica dos veces el mismo estado, se suman y se queda la duración más larga.
- Estados comunes (para el jugador y para el enemigo):
  - **Momentum X:** +X de Strength este turno. La `strength` del jugador y la del enemigo ya lo suman, así que las cartas y `enemy_attack_action` no cambian.
  - **Fortified:** no se pierde el escudo al empezar el siguiente turno; después se gasta.
  - **Evade:** el próximo ataque hace 0. En el enemigo, todos los golpes de una ejecución de carta fallan y no avanza la debilidad combo.
  - **Plating X:** X de escudo al empezar cada turno.
  - **Thorns X:** el atacante recibe X de daño, una vez por ataque (en el enemigo, una vez por ejecución de carta). No cuenta para combos, pero el escudo sí lo para.
  - **Fury X:** al empezar cada turno de quien lo lleva, +X de Strength permanente para el resto del combate; se va sumando turno a turno. Dura todo el combate (-1) y no toca `GameState.permanent_strength`. Usa `gain_strength(n)`, que tienen el jugador y el enemigo; el enemigo también muestra ahora una caja de Strength. Es para la carta Reactor core.
  - **Exposed:** quien lo lleva recibe un 50 % más de daño de los ataques, redondeado hacia arriba (5 → 8, 4 → 6). No tiene X: si se reaplica, se queda la duración más larga. No afecta al daño de estados (Thorns, quemado).
    - En el enemigo se aplica al total de golpes de cada ejecución de carta: `player.modify_attack_damage` consulta también los estados del enemigo, así que el texto de las cartas muestra el número subido en verde.
    - En el jugador se aplica a cada ataque del enemigo (`enemy.get_attack_damage`, también en la intención).
    - El gancho genérico es `Status.modify_incoming_attack_damage(holder, cantidad)`, que va después del `modify_attack_damage` del atacante. `ExposedStatus.new(turnos)`, por defecto 2. Lo da el combo débil al enemigo; aún no hay nada que se lo dé al jugador.
  - **Weakened:** los ataques de quien lo lleva hacen un 25 % menos, redondeado hacia abajo, durante sus turnos (10 → 7, 4 → 3). No tiene X: si se reaplica, se queda la duración más larga. En el jugador se aplica al total de golpes de cada ejecución de carta de ataque (`Card.get_value` llama a `player.modify_attack_damage`); en el enemigo, a cada ataque, después de sumar la Strength (`enemy.get_attack_damage(base)`, que usa `EnemyAttackAction` y muestra la intención). No reduce el daño del combo débil ni el de Thorns. `WeakenedStatus.new(turnos)`, por defecto 2; la llamada antigua `new(x, turnos)` sigue funcionando e ignora la x. El gancho genérico es `Status.modify_attack_damage(holder, cantidad)`.
- **Interfaz del jugador y del enemigo** (`_build_hud()` en `player.gd` y `enemy.gd`): todo lo que no es el cuerpo va en un nodo `hud` con `top_level`, fijo en el sitio del personaje. Las animaciones (atacar, recibir daño, potenciarse…) mueven el nodo raíz, así que solo se mueven el sprite y su sombra; los efectos pegados al cuerpo (estrellitas, aura de carga) también. Lo que se añada a la interfaz debe ir en `hud`, nunca directamente en el personaje.
  - Debajo de los pies: la barra de vida y, debajo, los iconos de estado. El enemigo lleva encima la debilidad con el stagger, la intención y el nombre.
  - Al morir el enemigo se desvanece el `hud` entero.
- **Escudo** (`scripts/ui/shield_badge.gd`, `ShieldBadge`): un escudo con la cantidad dentro, pegado a la derecha de la barra de vida; no se ve con 0. **No tiene tope** (antes no podía pasar de la vida máxima). Mientras hay escudo, la barra de vida se vuelve azul (`UIHelper.set_bar_shielded`). Ya no hay barra de escudo.
- **Break:** `break_shield()` quita todo el escudo. Es un efecto directo, no un estado.
- **Ganchos para las cartas** (`card.gd`): `empower_next_card()` (marca `temp_empowered`, que se borra al acabar la secuencia), `get_sequence_cards()`, `count_sequence_cards()`, `get_next_card_in_sequence()` y `get_following_slots()`.
- Para robar más el turno siguiente: `player.add_draw_next_turn(n)`.
- **Meter cartas en el mazo durante el combate:** `deck.add_card_to_combat(ruta_escena, Deck.Pile.DRAW o Deck.Pile.DISCARD, cantidad)`. En DRAW va a sitios al azar del mazo; en DISCARD, al descarte. Una copia vuela desde el enemigo hasta la pila. Solo dura el combate: no toca `GameState.deck_card_scenes`.
- **Acciones cargadas del enemigo:** `EnemyChargedAction.new(accion)` envuelve cualquier `EnemyAction` (ataque, defensa, bufo o debufo). Antes de empezar a cargar, la intención pone "CHARGE …" (el siguiente turno carga). En el primer turno del enemigo solo carga; desde entonces la intención muestra la acción normal ("ATTACK 22", con su color), porque es lo que hará en su siguiente turno, y una animación de partículas de energía va hacia él (`ChargeAura`, `Enemy.set_charge_fx`). En el turno siguiente ejecuta la acción. Si mientras carga el jugador completa el combo débil, el enemigo queda aturdido y pierde la carga. Lo gestiona `Enemy.perform_action()` con `is_charging()`; `interrupt_charge()` sigue disponible para cortar una carga sin aturdir. Ejemplo: `loop_pattern = [EnemyAttackAction.new(), EnemyChargedAction.new(golpe_fuerte)]`.
- **Stunned** (`StunnedStatus`, común, sin X): quien lo lleva se salta su siguiente turno entero y el turno pasa al contrincante. Dura 1 turno de quien lo lleva y se descuenta al final del turno saltado, así que se da durante el turno del rival (`add_status(StunnedStatus.new())`); para aturdir a alguien en su propio turno, `add_status(..., true)`. Mientras dura, giran estrellitas alrededor de su cabeza (`scripts/animations/stun_stars.gd`). Enemigo: la intención pone "STUNNED" y la acción de ese turno se pierde. Jugador: no roba y su turno termina solo (`combat_manager.gd`); no hay aún nada que aturda al jugador.
- Staggered se descartó: al usuario no le convencía cómo funcionaba. Exposed volvió con otra forma (+50 % de daño recibido), junto con la barra de stagger del combo débil.

## Diseño de la carta (`scripts/cards/card.gd`, ver el comentario de cabecera)
- Nodos: CardFrame, CardNameBox, CardTypeBadge, CardArtBox (con CardArtIcon), CardTypeBox, CardEffectBox, CardSlotBonusBox.
- **La parte** (ARM, LEG, HEAD, ACCESORY) solo colorea la ilustración: `CardStyle.part_color`.
- **El subtipo** (`CardSubtype`: ATTACK, ABILITY, POWER, SCRAP) tiene un símbolo (`scripts/art/card_type_badge.gd`): espada, bombilla, flecha hacia arriba y tornillo doblado.
- **Cápsula de tipos** (`scripts/cards/card_type_tab.gd`, `CardTypeTab`): sobresale por encima del borde superior de la carta, empezando en la esquina superior derecha. Lleva sin texto los iconos de las partes (`PartIcons`) y después los de los subtipos (`CardTypeBadge` con `plain = true`). `setup(partes, subtipos, …)` admite varias de cada, y la cápsula crece hacia la izquierda (como los chips en el lateral). Las Scrap, sin parte, solo llevan el subtipo. Va detrás del marco, sigue el color del borde al resaltar y no tiene colisión. Ya no hay franja de tipo: la caja de efecto ocupa ese hueco (78 px). Norma: esos símbolos siempre significan la parte y el subtipo, en lugar de escribirlos.
  - Las pantallas que ponen cartas en filas dejan `CardTypeTab.HEIGHT` de hueco encima: visor del mazo, tienda, elección de carta para un chip y selector de debug.
- **Slots:** muestran el icono grande de su parte como marca de agua (`slot.gd`, `_update_type_icon`, 116 px, 45 % de opacidad). El slot NOTHING va vacío. El recableado cambia el icono. **Orden vertical del slot:** el slot; pegada a su borde inferior, la tira de huecos para chips de slot; y debajo, la fila de insignias de estado (quemado, potenciado, recableado, bloqueado con sus turnos y los que vengan, en `_badges`). Así los chips no chocan con la cápsula de tipos de la carta. El candado grande sigue en el centro del slot bloqueado. Al pasar el ratón por una insignia sale un tooltip con lo que hace ese estado (`_make_badge(…, título, descripción)`), encima de la fila de insignias; un estado de slot nuevo debe llevar el suyo. Los efectos del slot (llamas, rayos, rayas y candado de bloqueo) rodean por fuera el slot y su tira de puertos, y van por debajo de la carta colocada (z 90-91 frente al 100 de la carta): la carta está encima del slot. La tira de puertos (z 92-93) y las insignias (z 112) van por encima de los efectos. El tooltip del chip sale encima del slot (debajo se salía de la pantalla). Los slots están 32 px más arriba que antes (`command_zone_y_offset = -12`).
  - **ABILITY** (antes DEFENSE): efectos temporales (escudo, Momentum, Evade, robar, potenciar…).
  - **POWER:** solo efectos permanentes durante el combate, y llevan Purge.
- **Cartas Scrap:** chatarra que fastidia al jugador; la meten los enemigos con `deck.add_card_to_combat`. Van en `scripts/cards/scrap/` y `scenes/cards/scrap/`, y se registran en `CardManager.SCRAP_CARD_SCENES`, nunca en `ALL_CARD_SCENES`. Así no salen en recompensas ni en la tienda, pero sí en la lista de debug. Con `is_unplayable = true` ningún slot acepta la carta (palabra clave Unplayable). De momento solo existe **Rusted scrap**: no se puede jugar y solo ocupa hueco.
- **La rareza** (`Card.Rarity`: COMMON, UNCOMMON, RARE, MYTHIC) colorea la carta entera (bordes, cajas, marco y fondo) con `CardStyle.RARITY_PALETTES`:
  - común: gris oscuro y mate
  - infrecuente: plata brillante y fría, con un toque azul (el 11-12-2026 se separaron más las dos, porque se confundían)
  - rara: oro
  - mítica: rojo
- Los chips usan el mismo enum `Card.Rarity` (`var rarity`, asignada en `_init`).
- **Papel de cada parte:**
  - ARM: el daño principal. Golpea o protege, con como mucho una palabra clave.
  - LEG: menos daño. Rompe el escudo del enemigo, da ventajas temporales y ayuda con los combos.
  - HEAD: el "cerebro". Potencia cartas o slots, planifica y lee al enemigo. Pocas y fuertes.
  - ACCESORY: ventajas permanentes durante el combate. Pocas y fuertes.
- Los poderes permanentes llevan **Purge** para que no se acumulen sin límite.
- Las cartas ABILITY de LEG van en `scripts/cards/leg/ability/` y `scenes/cards/leg/ability/`.
- Weakened al enemigo: Low kick se lo da durante 2 turnos (sus ataques hacen un 25 % menos).
- **Valores de las cartas y números vivos** (`card.gd`, ver el comentario "Card values"):
  - Todo número de una carta (golpes, escudo, Strength, turnos, cartas…) es un **valor**. El texto lo escribe como `{hits}`, `{shield}` o `{nombre}` (en minúsculas; `{momentum:3}` = otra base, como el Opener de Springboard), y el efecto usa `get_value("nombre")`. Así lo que dice la carta y lo que hace son siempre el mismo número. Toda carta nueva debe hacerlo así, sin números fijos en el texto ni cálculos propios en `card_special_effect`.
  - **Orden del cálculo** (`get_value`):
    1. La base: `damage`, `shield` o `base_values`; se puede sobrescribir `get_base` para los efectos "instead".
    2. Los extras planos activos: el bonus de slot (`slot_bonus_values`), los de `get_condition_extras()` (Chain, Opener, Finisher, Node, Riposte…, hechos con `extra(valor, cantidad, activo, línea)`), el chip del slot (`SlotChip.get_card_value_bonus`, como el Offensive Chip) y, en los golpes, la pasiva del personaje, Strength y Momentum.
    3. Los porcentajes, solo en los golpes y solo con la carta en un slot: Weakened (hacia abajo) y Exposed (hacia arriba), con `player.modify_attack_damage`. Las animaciones ya no los aplican.
  - Es el valor de **una** ejecución: un slot potenciado, Empowered u Overload la repiten.
  - **En la mano** solo cuentan los extras planos que suman a la base (pasiva, Strength, Momentum). Los porcentajes no, porque actúan sobre el daño final y aún no se sabe qué bonus tendrá (lo decidió el usuario). **Dentro de un slot**, el bonus, las condiciones que se cumplen, el chip y los porcentajes se aplican al número de arriba.
  - **Qué se enciende** (con la carta en un slot): el texto "Slot bonus" y la línea del efecto que empieza por la palabra de una condición ("Chain", "Opener"…).
    - Activo: las letras brillan (un contorno claro, sin cambiar su color), aunque el bonus no sea un número (Analyze, Head protection). Al encenderse, las letras hacen un pulso (crecen y vuelven, `[pop]`, `scripts/ui/text_fx_pulse.gd`) y suena `bonus_on`.
    - Inactivo: las letras se ven apagadas (`[dim]`, `scripts/ui/text_fx_dim.gd`), como los iconos de la barra de debilidad aún no acertados. Si estaba activo y se apaga, suena `bonus_off`. Si cambian varias cartas a la vez, suena como mucho uno de cada: los dos iguales se juntan en uno, y uno de encender y otro de apagar suenan a la vez.
    - En la mano, en el visor del mazo o mientras se arrastra, el texto se ve normal. La caja del bonus ya no cambia de color.
    - Un número que cambia (al colocar la carta, al mover otras, con Momentum…) también hace el pulso.
    - "pulse" es una etiqueta propia de RichTextLabel: por eso el efecto se llama `pop`. Los iconos `[img]` no son letras: `_dim_images` les baja el color a mano.
    - Sonidos generados con `python tools/audio/synth.py audio/sfx bonus_on bonus_off` (con nombres, solo escribe esos; hay sonidos grabados que una ejecución completa sobrescribiría).
  - **Carta arrastrada:** cuenta como fuera del slot (`is_placed()`), así que muestra los valores de la mano y deja de contar para la secuencia de las demás (su Chain, Opener… se recalculan).
  - El contexto de la secuencia (`in_opener`, `in_finisher`, `in_node`, `previous_in_sequence`, `chained_after`) sale de las cartas que hay ahora en los slots, igual al colocar que al ejecutar.
  - El texto se redibuja solo (`_get_live_key`) cuando cambia algún valor, el bonus o una condición, también durante las animaciones de la secuencia.
  - El número sale en verde si supera la base impresa y en rojo si es menor. "1 times" pasa a "1 time" (también turns y cards).
  - Fuera del combate (tienda, mazo) no hay Player: solo cuenta la pasiva.
- **Las partes se nombran con iconos, nunca con letras** (`scripts/ui/part_icons.gd`, `PartIcons`): en los textos se escribe `{ARM}`, `{LEG}`, `{HEAD}` o `{ACCESSORY}`, y `Keywords.apply_to_text` lo cambia por el icono de `sprites/ui/parts/`, teñido del color de la parte. Para cambiar los iconos de todos los sitios a la vez se tocan los PNG o `ICON_PATHS`, `ICON_SIZE` e `icon_color()`. En código: `PartIcons.token(parte)` y `PartIcons.bbcode(parte)`. Chain es ahora una sola palabra clave: `Chain {ARM}: +3 punches.`
- **Texto de los chips de carta:** `attach_chip()` no toca `effect_text`. `get_effect_bbcode()` pinta el texto de la carta y debajo una línea por chip, con el icono `sprites/ui/card_chip_icon.png` teñido del color del chip. Para leer el texto completo (palabras clave, visor del mazo) se usa `get_effect_bbcode()` o `get_effect_plain_text()`, nunca `effect_text` directamente.

## Mapa y nodos (`game_state.gd`, `scripts/map/`)
- El mapa tiene 6 columnas: la de inicio, 4 intermedias y la del jefe (`MAP_COLUMNS`).
- Tipos de nodo:
  - `combat`
  - `veteran`: combate más difícil con mejor recompensa. No se llama "elite".
  - `shop`
  - `rest`: zona de descanso.
  - `boss`
- `GameState.current_node_type` guarda el tipo del nodo que se está jugando.
- Tienda y descanso: un 15 % de probabilidad cada uno en las columnas intermedias (nunca en la primera), y al menos uno de cada por mapa.
- Veteranos: entre 1 y 2 por mapa, solo en las 2 últimas columnas intermedias y nunca 2 en la misma columna.
  - No importa que todos los caminos pasen por un veterano: lo decidió el usuario.
  - Los veteranos salen de `VETERAN_ENEMIES` y los normales de `NORMAL_ENEMIES` (`NORMAL_ENEMIES_FIRST` en la primera columna).
- Jefe: se elige al azar de `CHAMPION_ENEMIES` una sola vez, al generar el mapa, y se guarda en el `enemy` del nodo boss. El título ("Road to the <jefe>", con `GameState.get_boss_name()`), el tooltip y el combate final usan ese mismo jefe.
- Zona de descanso (`scenes/rest.tscn`): cura el 50 % de la vida máxima (`REST_HEAL_PERCENT`), sin pasar del máximo.
  - `GameState.PLAYER_MAX_HP` (30) debe coincidir con `player_initial_hp` de `player.gd`.
- Pantalla de recompensas (`reward_screen.gd`): las recompensas se recogen una a una y, si quedan sin recoger, pide confirmación antes de continuar.
  - "Choose a card" abre `CardRewardPicker`, con las 3 cartas de siempre y un botón Back.
  - Los chips de slot abren `SlotSelectionScreen` con la opción de cancelar. Esa pantalla (también en la tienda y en el debug) muestra los slots reales del personaje en pequeño, con su icono, sus puertos y el chip que ya tienen ("Replaces …" o "Free port"); se elige haciendo clic en el slot.
  - No se ofrecen chips de jugador que ya se tengan.
  - Por tipo de combate:

| Combate | Tornillos | Carta | Chip |
|---|---|---|---|
| Normal | 10–20 | normal | — |
| Veterano | 25–40 | normal | uno al azar |
| Jefe | 60–90 | rara o mejor | raro o mejor |

  - Las cifras de tornillos son una propuesta de la sesión de Enemigos.
- `RarityTable.pick_cards/pick_chips(pool, n, min_rarity)`: si no hay nada de esa rareza, usa la mejor que haya.

## Rareza y economía (`RarityTable`)
- Probabilidad de aparición: común 80 %, infrecuente 15 %, rara 4 %, mítica 1 %. Si una rareza no tiene objetos en el pool, el resto de probabilidades se reajusta.
- Precio de las cartas: 10 / 18 / 30 / 45. Precio de los chips: 15 / 25 / 40 / 60.
- Las recompensas de cada combate están en la sección "Mapa y nodos".
- Las cartas iniciales nunca salen en recompensas ni en la tienda.

## Pendientes e ideas
- **Quitar o cambiar chips de carta:** la API de `GameState` ya existe. Falta el servicio en la tienda o en una forja.
- **Plan de enemigos: hecho y en `main`** (bab1a18): mecánicas (Weakened, Scrap/Rusted scrap, acciones cargadas, recableado), enemigos normales, veteranos y campeones, y el mapa (descanso, veteran, 4 columnas, recompensas, jefe al azar). El usuario lo ha probado en una partida y funciona. Descartado: fases de campeón y Adaptación, Frágil, Furia, robar tornillos, cuenta atrás, resistencia a un tipo y óxido.
- **Plan de cartas: hecho.** El plan está en `C:/Users/panch/.claude/plans/punchito-plan-cartas.md`. Descartadas: las 7 cartas con Staggered o Exposed, Predict y Jet thrusters (quizá más adelante, potenciar solo ciertas partes).
- **Bonus de slot de ACCESSORY inalcanzable:** Dumbell lift tiene un bonus de slot que no se puede activar, porque ningún personaje tiene slot ACCESSORY. Solo funciona con el Rainbow Chip. (Head shield sí se activa con Miytko.)
- **Personajes, siguientes pasos:** mazos iniciales y cartas propias para Marta y Miytko (ahora usan los de Punchito, así que a Marta, con un mazo de puñetazos, le cuesta más), un dibujo propio para cada uno (ahora es el de Punchito teñido) y equilibrarlos con su script de balance (Marta sale floja y Miytko fuerte; la pasiva de Punchito le resta contra los campeones).
- **Partes con letras en otros sitios:** la pantalla de personajes y la línea de detalle del visor del mazo ("Arm · Attack · Common") aún escriben las partes con letras. Se pueden pasar a iconos si el usuario lo quiere. La carta, los slots y la barra de debilidad ya usan los iconos.
- **Chain de cabeza sin usar:** ninguna carta usa `Chain {HEAD}`.
- **Sprite del Hacker:** usa el dibujo genérico de enemigo. Se le podría hacer uno propio.
- **Exposed y stagger, en prueba:** sustituyen al aturdimiento en cada combo, que facilitaba demasiado el juego. Con el simulador (`balance_punchito.py`, que ya los modela), la vida perdida media sube:
  - normales: de 1–6 a 3–10;
  - veteranos: de 3–8 a 9–15;
  - campeones: de 7–13 a 17–26, con un 51–84 % de victorias (Foundry Titan es el peor).
  - Es más difícil que antes de añadir el aturdimiento. Si cuesta demasiado, se puede bajar la vida de los campeones o subir el stagger por combo. Falta probarlo jugando.
- **Vida justa:** la vida se mantiene entre combates. Ahora cura el Repair Kit y la zona de descanso (50 %). Comprobar con partidas si basta (ver `tools/balance/BALANCE.md`).
- **Predecir el resultado del GO** (idea del usuario: que el jugador no tenga que calcular a mano lo que pasará). Todo debe salir de `Card.get_value`, para que coincida con la ejecución. Ideas, de menos a más trabajo:
  - Total previsto junto al GO: daño de la secuencia y escudo ganado, frente a la vida y el escudo del enemigo ("40 de daño: le quedan 18" o "¡KO!").
  - Desglose al pasar el ratón por un número ("4 base + 4 bonus de slot = 8, × 1,5 Exposed = 12").
  - Previsualización en las barras: la vida que se le va a quitar al enemigo parpadea, y en la del jugador se ve el escudo con el que llegará a su ataque.
  - Avisos de la secuencia: progreso del combo débil, si se llenará la barra de stagger, si un slot se va a quemar.
- **Golpes, daño y maniobras** (idea para más adelante; de momento se queda como está). Cada punto de daño se ve como un golpe (aluvión), y eso le gusta al usuario, pero choca con nombres de un solo golpe (Jab, Haymaker) y con los combos, que cuentan cartas y no golpes. Sugerencias:
  - El número es potencia, no golpes contados: "Punch: 4 damage" o icono de puño con el número, en lugar de "Punches 4 times". El aluvión es solo cómo reparte esa potencia un robot.
  - Una carta es una maniobra ("move"): "Weakness: an {ARM} move, then a {LEG} move"; en el tutorial, "Each card is one move, however many hits it lands". Thorns y Evade, "once per move".
  - Narrativa: Punchito ejecuta rutinas de golpe a velocidad de pistón; el aluvión es el motor a tope.
  - El último golpe del aluvión lleva el nombre de la carta: más grande, más sacudida, otro sonido y el nombre en pantalla ("HAYMAKER!"). El paso del combo se enciende en ese golpe.
  - Detalles: un contador que sube durante el aluvión y se queda con el total; iconos de la barra de debilidad que se encienden al acabar la carta.
  - Recomendación: daño en lugar de "times", la carta como maniobra y el golpe final con nombre.
- **Móvil:** quedan bandas negras a los lados en algunas pantallas. Se ofreció quitarlas, aún sin decidir.
- **Ideas para hacerlo más divertido y rejugable** (propuestas del 12-12-2026, sin decidir). Orden sugerido para empezar: cartas propias de Marta y Miytko, chips que rompen reglas, mejorar cartas en la forja y niveles de dificultad. En paralelo, el golpe final con nombre y la predicción del GO.
  - **Más divertido (cada turno, un pequeño puzle):**
    - Sinergias de secuencia más fuertes: cartas que reaccionan a la de al lado o cambian la secuencia ("la siguiente se ejecuta dos veces", "copia el bonus de slot de la anterior", "si las 3 anteriores son de partes distintas…").
    - Predecir el GO (ver arriba): con el total previsto, el jugador se atreve a experimentar.
    - Golpe final con nombre (ver "Golpes, daño y maniobras"): impacto, sacudida y el combo débil encendiéndose en ese golpe.
    - Enemigos que obligan a cambiar de plan: uno que cambia de debilidad a mitad del combate, otro que castiga el slot central, un jefe con un slot propio que mete sus cartas en la secuencia del jugador.
    - Riesgo opcional: Sobrecarga (un GO extra a cambio de quemar un slot o recibir daño) o apostar (jugar a ciegas la carta de encima del mazo en un slot vacío).
  - **Rejugable (cada partida, distinta):**
    - Arquetipos por personaje, con mazo y cartas propias: Marta, patadas que encadenan y rompen escudo; Miytko, cabezazos que potencian slots; Punchito, ráfagas de puñetazos.
    - Chips que rompen reglas, para tener builds: "los slots quemados hacen doble daño", "las Scrap se pueden jugar y hacen 3 de daño", "el primer slot siempre está potenciado, pero tienes un slot menos".
    - Slots como parte del build: en la forja o en eventos, cambiar para siempre el tipo de un slot, ganar un sexto slot o slots con un efecto fijo (siempre potenciado…). Que el robot crezca es el tema del juego.
    - Eventos en el mapa con pequeñas decisiones (un chatarrero que cambia una carta por dos Scrap y un chip, una máquina que mejora una carta a cambio de vida).
    - Mejorar cartas: versión "+" en la forja o el descanso, como alternativa a curarse.
    - Niveles de dificultad tras ganar (tipo Ascension): cada victoria desbloquea uno con una regla más dura (enemigos con escudo inicial, stagger de 3 combos…).
    - Desbloqueos: cartas y chips que entran en el pool al cumplir retos ("gana con 5 slots quemados"); las primeras partidas son más sencillas.
    - Más actos: 2 o 3 mapas seguidos, cada uno con su fondo, sus enemigos y su jefe, para que la partida tenga un arco y el build tiempo de despegar.
