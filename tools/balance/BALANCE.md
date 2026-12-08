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

## Enemigos

| Enemigo | Vida | Patrón (se repite) | Debilidad | Bonus del combo |
|---|---|---|---|---|
| Dummy Bot | 34 | Ataque 6 → Defensa 5 → Ataque 7 | ARM → ARM | +6 daño |
| Welder | 38 | Quemar 2 → Ataque 7 → Ataque 9 | HEAD → LEG → ARM | +10 daño y apaga las quemaduras |
| Drone Mk.I | 32 | Ataque 8 → Ataque 9 → Defensa 10 | ARM → LEG | +6 daño |
| **Hacker** (jefe) | 70 | Bloquear slot 2 turnos → Ataque 13 → Defensa 12 | HEAD → LEG | +10 daño y desbloquea los slots |

La debilidad se cumple con cartas **que hacen daño** jugadas seguidas en ese orden
(una carta de otro tipo en medio rompe la cadena, pero puede volver a empezarla).

### Vida perdida por combate (jugador perfecto, empezando con 30)

| Enemigo | Mazo inicial | Mazo de mitad de partida* | Turnos |
|---|---|---|---|
| Dummy Bot | 2.9 | 2.6 | ~3 |
| Welder | 6.1 | 5.1 | ~3 |
| Drone Mk.I | 7.6 | 5.9 | ~2.5 |
| Hacker | 17.9 | 15.9 | ~6 |

\* Mazo inicial + Multiple punch + Echo kick + Scrap shield.

Contra el Hacker llegando con 20 de vida, el jugador perfecto gana el 70 % de las veces (antes, 91 %).

## Reglas rápidas para escalar

- **Daño de un ataque enemigo:** un turno de defensa bloquea ~5–8. Un ataque de 6–7 pica; 9 duele;
  13 obliga a defenderse o a perder casi la mitad de la vida.
- **Vida del enemigo:** cada ~12 de vida es un turno más de combate (= una acción enemiga más).
- **Defensa enemiga:** una defensa de 10–12 se come casi un turno entero de daño del jugador.
- **Debilidad:** 2 tipos sale en ~50–70 % de las manos; 3 tipos en ~50 % y solo con los 3 slots libres.
  Premio típico: +6 en enemigos normales, +10 en los difíciles.
- **Presupuesto de una partida:** 3–4 combates + jefe, y la vida no se recupera. Con estos números un
  jugador perfecto gasta ~15–20 de vida antes del jefe y ~16 en el jefe: va justo a propósito, y las
  recompensas y chips son lo que da margen. Si se sube más la dificultad, conviene añadir antes alguna
  forma de curarse entre combates.
