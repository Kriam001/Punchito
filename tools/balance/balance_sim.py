"""Combat simulator (engine) shared by the per-character balance scripts.

Monte Carlo of combats with a brute-force player: each turn it picks the cards and
order in the character's slots that maximise damage + blocked damage, so this is a
*good* player: humans lose a bit more HP. "start" uses the character's starter deck;
"mid" adds three common rewards.

Every character is balanced on its own, with its own script (they have different
HP, slots, passive and cards):

    python tools/balance/balance_punchito.py
    python tools/balance/balance_marta.py
    python tools/balance/balance_miytko.py

    python tools/balance/balance_sim.py        # same as balance_punchito.py
    python tools/balance/balance_sim.py old    # Punchito without passive, enemies before the December 2026 rebalance

Keep the numbers in enemies() in step with scripts/enemies/*.gd and the characters in
step with scripts/characters/characters.gd when tuning.
"""
import itertools, random, sys, statistics as st

ARM, LEG, HEAD = "ARM", "LEG", "HEAD"
SLOTS = [None, ARM, ARM]   # Punchito's slots (default for run_sequence)
# name: (type, damage, shield)
CARDS = {
    "punch":    (ARM, 3, 0),
    "defend":   (ARM, 0, 3),
    "kick":     (LEG, 2, 0),
    "headbutt": (HEAD, 4, 0),
    # common rewards, for a "mid-run" deck
    "multi":    (ARM, 6, 0),     # Punches 3 times twice (+1 per burst in ARM)
    "echo":     (LEG, 6, 0),     # Kicks 3, Echo repeats it
    "scrap":    (HEAD, 0, 5),    # Grants 5 shield
    # Rusted scrap (Scrap card from enemies): can't be played, only fills the hand.
    "junk":     ("JUNK", 0, 0),
}
# How many times a card applies its base damage (the passive counts once per time).
TIMES = {"multi": 2, "echo": 2}
STAGGER_PER_COMBO = 50     # % of the stagger bar filled by each weakness combo (Enemy.stagger_per_combo)
STARTER = ["defend"] * 3 + ["punch"] * 3 + ["kick"] * 2 + ["headbutt"] * 2
MID = STARTER + ["multi", "echo", "scrap"]


class Character:
    """A playable character, as in scripts/characters/characters.gd.
    passive: {part: extra damage per hit burst} for attack cards of that part (can be negative).
    starter / mid: decks for the "start" and "mid" runs. cards: extra card definitions."""
    def __init__(self, name, hp, slots, passive=None, starter=STARTER, mid=MID, cards=None):
        self.name, self.hp, self.slots = name, hp, list(slots)
        self.passive = passive or {}
        self.starter, self.mid = list(starter), list(mid)
        if cards:
            CARDS.update(cards)


# Punchito without passive: the player the numbers in BALANCE.md were tuned for before characters.
LEGACY = Character("Punchito (no passive)", 30, SLOTS)


def card_value(name, slot_type, prev_type, passive=None):
    t, d, s = CARDS[name]
    if d > 0 and passive:
        d = max(0, d + passive.get(t, 0) * TIMES.get(name, 1))
    bonus = slot_type == t
    if name == "punch" and bonus: d += 2
    if name == "defend" and bonus: s += 2
    if name == "kick":
        if bonus: d += 2
        if prev_type == ARM: d += 2
    if name == "headbutt" and bonus: d += 4
    if name == "multi" and bonus: d += 2
    if name == "scrap" and bonus: s += 3
    return t, d, s


def run_sequence(cards_in_slots, weakness, evade=False, thorns=0, slots=SLOTS, weak=0, passive=None,
                 exposed=False):
    """cards_in_slots: list (per slot) of card name or None.
    exposed: the enemy is Exposed (+50 % per attack card, rounded up). Completing the
    weakness combo exposes it for the cards that come after it too.
    evade: the first attack card misses (0 damage, no combo step).
    thorns: damage the player takes per attack card (shield gained so far stops it).
    Returns dmg, shield, combo, used_slots, thorns_taken."""
    dmg = shield = 0
    prog = 0
    combo = False
    prev = None
    used = []
    taken = 0
    for i, c in enumerate(cards_in_slots):
        if c is None:
            continue
        used.append(i)
        t, d, s = card_value(c, slots[i], prev, passive)
        if d > 0 and weak:
            d = (d * 3) // 4          # Weakened: each attack deals 25 % less, rounded down
        if d > 0 and exposed:
            d = -(-d * 3 // 2)        # Exposed: +50 %, rounded up
        shield += s
        if d > 0 and evade:
            evade = False
            prev = t
            continue
        if d > 0 and thorns:
            blocked = min(shield, thorns)
            shield -= blocked
            taken += thorns - blocked
        dmg += d
        if d > 0 and weakness and not combo:
            if t == weakness[prog]:
                prog += 1
            else:
                prog = 1 if t == weakness[0] else 0   # (fixed) re-check the first step
            if prog == len(weakness):
                combo = True
                exposed = True        # the guard drops: the next cards hit harder
        prev = t
    return dmg, shield, combo, used, taken


class Enemy:
    # combo_dmg: old extra damage of the weakness combo, no longer used (the combo now stuns).
    def __init__(self, name, hp, pattern, weakness, combo_dmg, intro=(), thorns=0, plating=0):
        self.name, self.max_hp, self.pattern = name, hp, pattern
        self.weakness, self.combo_dmg, self.intro = weakness, combo_dmg, list(intro)
        self.thorns, self.plating = thorns, plating


def simulate(enemy, player_hp=30, rng=random, max_turns=40, base=STARTER, char=LEGACY):
    SLOTS = char.slots            # this character's slots (shadows the module default)
    deck = base[:]
    rng.shuffle(deck)
    discard = []
    hp, ehp, eshield = player_hp, enemy.max_hp, 0
    burns = [0, 0, 0]
    disabled = [0, 0, 0]          # player turns left
    evade = False                 # enemy: the next attack card misses
    short = False                 # player: cards can't go in a slot of their own type this turn
    weak = [0, 0]                 # player Weakened: (active, turns left)
    rewired = [0, 0, 0]           # player turns left
    slot_types = SLOTS[:]
    momentum = 0                  # enemy: + damage on its next attack
    fortified = False             # enemy keeps its shield at its next action
    plating = enemy.plating
    exposed = 0                   # enemy Exposed: player turns left
    stagger = 0                   # enemy stagger bar (%); each combo adds STAGGER_PER_COMBO
    actions = []
    for a in enemy.intro + enemy.pattern * 100:
        if a[0] == "charge":      # one turn charging, the hit on the next
            actions += [("charging", a[1]), ("chargehit", a[1])]
        else:
            actions.append(a)
    ai = 0
    lost = 0
    for turn in range(1, max_turns + 1):
        # turn start: burn
        for i in range(3):
            if burns[i]:
                hp -= burns[i]; lost += burns[i]
        if hp <= 0:
            return False, turn, lost
        # draw 5
        hand = []
        for _ in range(5):
            if not deck:
                deck, discard = discard, []
                rng.shuffle(deck)
            if deck:
                hand.append(deck.pop())
        nxt = actions[ai]
        incoming = nxt[1] + momentum if nxt[0] in ("atk", "chargehit") else 0
        best = None
        free_slots = [i for i in range(3) if not disabled[i]]
        playable = [c for c in hand if c != "junk"]
        for k in range(0, min(len(free_slots), len(playable)) + 1):
            for slots_used in itertools.combinations(free_slots, k):
                for perm in set(itertools.permutations(playable, k)):
                    seq = [None] * 3
                    for s_i, c in zip(slots_used, perm):
                        seq[s_i] = c
                    if short and any(slot_types[s_i] == CARDS[c][0] for s_i, c in zip(slots_used, perm)):
                        continue
                    dmg, sh, combo, used, th = run_sequence(seq, enemy.weakness, evade, enemy.thorns,
                                                            slot_types, weak[0] if weak[1] else 0,
                                                            char.passive, exposed > 0)
                    total = dmg
                    eff = max(0, total - eshield)
                    kill = eff >= ehp
                    # A combo fills the stagger bar; a full bar stuns: the next action is lost.
                    # A combo is also worth something by itself (Exposed next turn).
                    stun = combo and stagger + STAGGER_PER_COMBO >= 100
                    blocked = incoming + 4 if stun else min(sh, incoming) + (3 if combo else 0)
                    # burn left on a used slot keeps hurting next turn
                    burn_cost = sum(burns[i] for i in used)
                    score = (1000 if kill else 0) + eff + 1.1 * blocked - 0.9 * burn_cost - th
                    if best is None or score > best[0]:
                        best = (score, seq, total, sh, combo, used, th)
        _, seq, total, sh, combo, used, th = best
        hp -= th; lost += th
        if hp <= 0:
            return False, turn, lost
        if any(CARDS[c][1] > 0 for c in seq if c):
            evade = False
        short = False
        if weak[1]:
            weak[1] -= 1
        for i in range(3):
            if rewired[i]:
                rewired[i] -= 1
                if not rewired[i]:
                    slot_types[i] = SLOTS[i]
        played = [c for c in seq if c]
        for c in played:
            hand.remove(c)
        discard += played + hand
        absorbed = min(eshield, total)
        eshield -= absorbed
        ehp -= total - absorbed
        for i in range(3):
            if burns[i] and i not in used:
                burns[i] = 0
        if ehp <= 0:
            return True, turn, lost
        # Exposed lasts the rest of this player turn (run_sequence) and the next one.
        exposed = 1 if combo else max(0, exposed - 1)
        stun = False
        if combo:
            stagger += STAGGER_PER_COMBO
            if stagger >= 100:
                stun = True
                stagger = 0
        # player shield lasts until the enemy acts; disabled ticks at end of player turn
        disabled = [max(0, d - 1) for d in disabled]
        kind, val = actions[ai]
        ai += 1
        if not fortified:
            eshield = 0
        fortified = False
        eshield += plating
        if stun:
            # Stunned: this turn's action is lost. Stunned before charging = the whole charge is lost.
            if kind == "charging":
                ai += 1
            continue
        if kind in ("atk", "chargehit"):
            d = max(0, val + momentum - sh); hp -= d; lost += d
            momentum = 0
        elif kind == "def":
            eshield += val
        elif kind == "burn":
            burns[rng.randrange(3)] += val
        elif kind == "disable":
            disabled[rng.randrange(3)] = val
        elif kind == "heal":
            ehp = min(enemy.max_hp, ehp + val)
        elif kind == "evade":
            evade = True
        elif kind == "deffort":
            eshield += val; fortified = True
        elif kind == "momentum":
            momentum = val
        elif kind == "evmom":         # Evade + Momentum in the same turn
            evade = True; momentum = val
        elif kind == "weaken":
            weak = [1, max(weak[1], val)]   # val = turns; reapplying keeps the longest
        elif kind == "junk":
            discard += ["junk"] * val
        elif kind == "rewire":
            cands = [i for i in range(3) if SLOTS[i] and not rewired[i]] or [i for i in range(3) if SLOTS[i]]
            i = rng.choice(cands)
            if not rewired[i]:
                slot_types[i] = rng.choice([t for t in (ARM, LEG, HEAD) if t != SLOTS[i]])
            rewired[i] = 2
        elif kind == "short":
            short = True
        if hp <= 0:
            return False, turn, lost
    return False, max_turns, lost


def report(enemy, n=3000, hp=30, seed=1, base=STARTER, tag="", char=LEGACY):
    rng = random.Random(seed)
    res = [simulate(enemy, hp, rng, base=base, char=char) for _ in range(n)]
    wins = [r for r in res if r[0]]
    lost = [r[2] for r in res]
    turns = [r[1] for r in res]
    q = sorted(lost)
    print(f"{tag:7s}{enemy.name:10s} HP{enemy.max_hp:3d} | win {100*len(wins)/n:5.1f}% | turns {st.mean(turns):4.1f} "
          f"| HP lost avg {st.mean(lost):4.1f}  p25 {q[n//4]:2d}  p75 {q[3*n//4]:2d}  p90 {q[9*n//10]:2d}")


def enemies(which):
    if which == "old":
        return [
            Enemy("Dummy Bot", 30, [("atk", 5), ("def", 5)], [ARM, ARM, ARM], 10),
            Enemy("Welder", 34, [("burn", 2), ("atk", 6), ("atk", 8)], [HEAD, LEG, ARM], 8),
            Enemy("Drone Mk.I", 30, [("atk", 8), ("atk", 8), ("def", 10)], [ARM, ARM, LEG], 5),
            Enemy("Hacker", 40, [("atk", 12), ("def", 15)], [ARM, LEG, LEG], 10, intro=[("disable", 99)]),
        ]
    return [
        Enemy("Dummy Bot", 34, [("atk", 6), ("def", 5), ("atk", 7)], [ARM, ARM], 6),
        Enemy("Welder", 38, [("burn", 2), ("atk", 7), ("atk", 9)], [LEG, ARM], 6),
        Enemy("Drone Mk.I", 32, [("atk", 8), ("atk", 9), ("def", 10)], [ARM, LEG], 6),
        Enemy("Spiky Bot", 28, [("atk", 4), ("atk", 5), ("def", 5)], [HEAD, ARM], 6, thorns=1),
        Enemy("Spark Plug", 32, [("atk", 7), ("short", 0), ("atk", 8)], [ARM, HEAD], 6),
        Enemy("Rust Crawler", 30, [("atk", 6), ("junk", 1), ("atk", 7)], [ARM, LEG], 6),
        Enemy("Glitch Bot", 30, [("atk", 8), ("evade", 0), ("atk", 8)], [LEG, HEAD], 6),
        # Veterans
        Enemy("Hyd. Press", 55, [("atk", 9), ("charge", 22), ("def", 8)], [ARM, LEG], 10, plating=3),
        Enemy("Overclock", 56, [("atk", 10), ("momentum", 4), ("atk", 12), ("weaken", 2)], [HEAD, ARM], 10),
        Enemy("Junk Golem", 58, [("atk", 11), ("junk", 2), ("atk", 12), ("deffort", 10), ("heal", 6)], [LEG, HEAD], 10),
        Enemy("Magnet Bot", 50, [("rewire", 0), ("atk", 11), ("atk", 11), ("def", 8)], [ARM, ARM], 10),
        # Champions
        Enemy("Hacker", 75, [("disable", 2), ("atk", 13), ("charge", 20), ("def", 12)], [HEAD, LEG], 12),
        Enemy("Foundry Titan", 85, [("burn", 2), ("atk", 11), ("charge", 22), ("def", 10)], [LEG, ARM], 12, plating=3),
        Enemy("Overseer", 85, [("atk", 12), ("weaken", 2), ("charge", 24), ("evmom", 3), ("atk", 12)], [HEAD, ARM], 12),
    ]


def run(char, which="new", n=3000):
    """Prints start / mid figures of this character against every enemy."""
    print(f"== {char.name}: HP {char.hp}, slots {[s or 'NOTHING' for s in char.slots]}, passive {char.passive or 'none'}")
    for e in enemies(which):
        report(e, n=n, hp=char.hp, base=char.starter, tag="start", char=char)
        report(e, n=n, hp=char.hp, base=char.mid, tag="mid", char=char)


if __name__ == "__main__":
    if len(sys.argv) > 1 and sys.argv[1] == "old":
        run(LEGACY, "old")
    else:
        from balance_punchito import PUNCHITO
        run(PUNCHITO)
