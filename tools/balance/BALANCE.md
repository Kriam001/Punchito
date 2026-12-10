# Equilibrio de combates

Referencia de los números con los que se juega, para poder escalar la dificultad.
Las cifras de "vida perdida" salen de `balance_sim.py`: miles de combates simulados con un
jugador que elige siempre la mejor jugada. Una persona suele perder algo más.

## El jugador

| Cosa | Valor |
|---|---|
| Vida | 30, **se arrastra entre combates** (solo cura el chip Repair Kit, +6 al ganar) |
| Mano | 5 cartas por turno, 1 ejecución (GO) por turno |
| Slots | `NOTHING`, `ARM`, `ARM`; se ejecutan de izquierda a derecha |
| Mazo inicial | 3 Strong punch, 3 Protecting shield, 2 Powered kick, 2 Headbutt |

Valor de las cartas iniciales (entre paréntesis, en un slot de su tipo):

| Carta | Tipo | Efecto |
|---|---|---|
| Strong punch | ARM | 3 daño (5) |
| Protecting shield | ARM | 3 escudo (5) |
| Powered kick | LEG | 2 daño, +2 si va justo después de una ARM |
| Headbutt | HEAD | 4 daño |

**Un turno normal hace unos 10–14 de daño, o unos 8 de daño + 5 de escudo.**
El escudo del jugador dura hasta el siguiente ataque enemigo; el del enemigo, hasta su siguiente acción.

## Personajes

Cada personaje se equilibra por separado, con su propio script (vida, slots, pasiva y mazos),
porque cambian toda la base sobre la que se juega. El motor común es `balance_sim.py`.

    python tools/balance/balance_punchito.py
    python tools/balance/balance_marta.py
    python tools/balance/balance_miytko.py

Al cambiar un personaje en `scripts/characters/characters.gd`, cambiar también su script.
Cuando tenga cartas propias, se definen en su script (`cards=`) y su mazo en `starter=` y `mid=`.
La pasiva se modela como daño extra por cada ráfaga de golpes de las cartas de ataque de esa parte.

Primera medición (diciembre de 2026), todos con el mazo inicial de Punchito. Vida perdida media
y victorias con la vida inicial completa, contra veteranos y campeones:

| Enemigo | Punchito sin pasiva (antes) | Punchito | Marta | Miytko |
|---|---|---|---|---|
| Hydraulic Press | 10,9 (99 %) | 11,6 (95 %) | 13,5 (77 %) | 9,8 (100 %) |
| Overclocker | 10,2 (100 %) | 9,5 (100 %) | 17,4 (87 %) | 10,0 (100 %) |
| Junk Golem | 11,7 (100 %) | 15,8 (100 %) | 16,1 (93 %) | 11,2 (100 %) |
| Magnet Bot | 9,3 (100 %) | 10,0 (100 %) | 13,7 (100 %) | 8,8 (100 %) |
| Hacker | 16,0 (98 %) | 18,8 (88 %) | 18,7 (69 %) | 15,2 (100 %) |
| Foundry Titan | 15,0 (95 %) | 17,8 (81 %) | 18,7 (68 %) | 16,6 (98 %) |
| Overseer | 14,4 (96 %) | 14,6 (95 %) | 21,3 (62 %) | 14,5 (100 %) |

Lectura: la pasiva de Punchito le perjudica (las patadas a -1 le cuestan los combos con LEG),
Marta es la más débil (25 de vida y un mazo de puñetazos) y Miytko la más fuerte (35 de vida,
3 slots HEAD y Headbutt a +2). Es lo esperable mientras compartan mazo.

## Enemigos

Categorías (listas en `GameState`): **normales** (salas normales), **veteranos** (salas "veteran")
y **campeones** (el jefe del final del mapa).

> **Aviso (diciembre de 2026):** el combo débil ya no hace daño extra: aturde al enemigo (pierde su siguiente turno). La columna "Bonus del combo" y las cifras de esta tabla son de antes del cambio; `balance_sim.py` ya simula el aturdimiento.

| Enemigo | Categoría | Vida | Patrón (se repite) | Debilidad | Bonus del combo |
|---|---|---|---|---|---|
| Dummy Bot | Normal | 34 | Ataque 6 → Defensa 5 → Ataque 7 | ARM → ARM | +6 daño |
| Welder | Normal | 38 | Quemar 2 → Ataque 7 → Ataque 9 | LEG → ARM | +6 daño y apaga las quemaduras |
| Drone Mk.I | Normal | 32 | Ataque 8 → Ataque 9 → Defensa 10 | ARM → LEG | +6 daño |
| Spiky Bot | Normal | 28 | Thorns 1 todo el combate; Ataque 4 → Ataque 5 → Defensa 5 | HEAD → ARM | +6 daño |
| Spark Plug | Normal | 32 | Ataque 7 → Short-circuit al jugador → Ataque 8 | ARM → HEAD | +6 daño |
| Glitch Bot | Normal | 30 | Ataque 8 → Evade → Ataque 8 | LEG → HEAD | +6 daño |
| Rust Crawler | Normal | 30 | Ataque 6 → 1 Rusted scrap al descarte → Ataque 7 | ARM → LEG | +6 daño |
| Hydraulic Press | Veterano | 55 | Plating 3 todo el combate; Ataque 9 → **Cargado** 22 → Defensa 8 | ARM → LEG | +10 daño |
| Overclocker | Veterano | 56 | Ataque 10 → Momentum 4 (2 turnos) → Ataque 12 (+4) → Weakened al jugador (2 turnos, −25 % de daño) | HEAD → ARM | +10 daño |
| Junk Golem | Veterano | 58 | Ataque 11 → 2 Rusted scrap al descarte → Ataque 12 → Defensa 10 + Fortified → Curar 6 | LEG → HEAD | +10 daño |
| Magnet Bot | Veterano | 50 | Recablear un slot 2 turnos → Ataque 11 → Ataque 11 → Defensa 8 | ARM → ARM | +10 daño |
| **Hacker** | Campeón | 75 | Bloquear slot 2 turnos → Ataque 13 → **Cargado** 20 → Defensa 12 | HEAD → LEG | +12 daño y desbloquea los slots |
| **Foundry Titan** | Campeón | 85 | Plating 3 todo el combate; Quemar 2 → Ataque 11 → **Cargado** 22 → Defensa 10 | LEG → ARM | +12 daño y apaga las quemaduras |
| **Overseer** | Campeón | 85 | Ataque 12 → Weakened al jugador (2 turnos, −25 % de daño) → **Cargado** 24 → Momentum 3 + Evade → Ataque 12 (+3) | HEAD → ARM | +12 daño |

El jefe del final del mapa es un campeón elegido al azar.

En la primera columna del mapa solo salen Dummy Bot, Spiky Bot y Glitch Bot.

La debilidad se cumple con cartas **que hacen daño** jugadas seguidas en ese orden
(una carta de otro tipo en medio rompe la cadena, pero puede volver a empezarla).

### Vida perdida por combate (jugador perfecto, empezando con 30)

| Enemigo | Mazo inicial | Mazo de mitad de partida* | Turnos |
|---|---|---|---|
| Dummy Bot | 2.9 | 2.6 | ~3 |
| Welder | 5.4 | 3.7 | ~3 |
| Drone Mk.I | 7.6 | 5.9 | ~2.5 |
| Spiky Bot | 4.7 | 4.2 | ~2.5 |
| Spark Plug | 3.3 | 3.3 | ~3 |
| Glitch Bot | 3.1 | 3.8 | ~3 |
| Rust Crawler | 3.6 | 2.8 | ~2.5 |
| Hydraulic Press | 10.8 | 8.1 | ~4 |
| Overclocker | 10.2 | 8.4 | ~3.5 |
| Junk Golem | 11.7 | 10.6 | ~5 |
| Magnet Bot | 9.3 | 7.2 | ~3.5 |
| Hacker | 16.0 | 15.6 | ~5.5 |
| Foundry Titan | 14.8 | 12.6 | ~6.5 |
| Overseer | 14.3 | 15.3 | ~5 |

\* Mazo inicial + Multiple punch + Echo kick + Scrap shield.

Llegando con 20 de vida, el jugador perfecto gana el 70 % de las veces contra el Hacker, el 72 % contra el Foundry
Titan y el 69 % contra el Overseer. Los tres campeones están igualados a propósito, porque el jefe sale al azar.

## Reglas rápidas para escalar

- **Daño de un ataque enemigo:** un turno de defensa bloquea ~5–8. Un ataque de 6–7 pica; 9 duele;
  13 obliga a defenderse o a perder casi la mitad de la vida.
- **Vida del enemigo:** cada ~12 de vida es un turno más de combate (= una acción enemiga más).
- **Defensa enemiga:** una defensa de 10–12 se come casi un turno entero de daño del jugador.
- **Normales:** 3–6 de vida perdida. Si el enemigo gasta un turno en un estado (Evade, Short-circuit…), conviene que ataque primero:
  empezar por el estado le regala al jugador un turno gratis y el combate sale demasiado fácil.
- **Veteranos:** 8–12 de vida perdida, 50–60 de vida y ataques de 9–12. Un ataque cargado tarda 2 turnos del
  enemigo (cargar y golpear) y el combo débil lo interrumpe: 22 es un golpe que obliga a defenderse o a cortarlo.
- **Debilidad:** 2 tipos sale en ~50–70 % de las manos; 3 tipos en ~50 % y solo con los 3 slots libres.
  Premio típico: +6 en enemigos normales, +10 en los difíciles.
- **Presupuesto de una partida:** 3–4 combates + jefe, y la vida no se recupera. Con estos números un
  jugador perfecto gasta ~15–20 de vida antes del jefe y ~16 en el jefe: va justo a propósito, y las
  recompensas y chips son lo que da margen. Si se sube más la dificultad, conviene añadir antes alguna
  forma de curarse entre combates.
