"""Monte Carlo of Punchito combats with the starter deck and a brute-force player.

The player picks, each turn, the cards and order (3 slots: NOTHING, ARM, ARM) that
maximise damage + blocked damage, so this is a *good* player: humans lose a bit more HP.
"start" uses the starter deck; "mid" adds three common rewards (see MID).

    python tools/balance/balance_sim.py        # current enemy numbers
    python tools/balance/balance_sim.py old    # numbers before the December 2026 rebalance

Keep the numbers in enemies() in step with scripts/enemies/*.gd when tuning.
"""
import itertools, random, sys, statistics as st

ARM, LEG, HEAD = "ARM", "LEG", "HEAD"
SLOTS = [None, ARM, ARM]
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
}
STARTER = ["defend"] * 3 + ["punch"] * 3 + ["kick"] * 2 + ["headbutt"] * 2
MID = STARTER + ["multi", "echo", "scrap"]


def card_value(name, slot_type, prev_type):
    t, d, s = CARDS[name]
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


def run_sequence(cards_in_slots, weakness, evade=False, thorns=0):
    """cards_in_slots: list (per slot) of card name or None.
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
        t, d, s = card_value(c, SLOTS[i], prev)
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
        prev = t
    return dmg, shield, combo, used, taken


class Enemy:
    def __init__(self, name, hp, pattern, weakness, combo_dmg, intro=(), thorns=0):
        self.name, self.max_hp, self.pattern = name, hp, pattern
        self.weakness, self.combo_dmg, self.intro = weakness, combo_dmg, list(intro)
        self.thorns = thorns


def simulate(enemy, player_hp=30, rng=random, max_turns=40, base=STARTER):
    deck = base[:]
    rng.shuffle(deck)
    discard = []
    hp, ehp, eshield = player_hp, enemy.max_hp, 0
    burns = [0, 0, 0]
    disabled = [0, 0, 0]          # player turns left
    evade = False                 # enemy: the next attack card misses
    short = False                 # player: cards can't go in a slot of their own type this turn
    actions = enemy.intro + enemy.pattern * 100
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
        incoming = nxt[1] if nxt[0] == "atk" else 0
        best = None
        free_slots = [i for i in range(3) if not disabled[i]]
        for k in range(0, len(free_slots) + 1):
            for slots_used in itertools.combinations(free_slots, k):
                for perm in set(itertools.permutations(hand, k)):
                    seq = [None] * 3
                    for s_i, c in zip(slots_used, perm):
                        seq[s_i] = c
                    if short and any(SLOTS[s_i] == CARDS[c][0] for s_i, c in zip(slots_used, perm)):
                        continue
                    dmg, sh, combo, used, th = run_sequence(seq, enemy.weakness, evade, enemy.thorns)
                    total = dmg + (enemy.combo_dmg if combo else 0)
                    eff = max(0, total - eshield)
                    kill = eff >= ehp
                    blocked = min(sh, incoming)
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
        if combo and enemy.name == "Welder":
            burns = [0, 0, 0]
        if combo and enemy.name == "Hacker":
            disabled = [0, 0, 0]
        if ehp <= 0:
            return True, turn, lost
        # player shield lasts until the enemy acts; disabled ticks at end of player turn
        disabled = [max(0, d - 1) for d in disabled]
        kind, val = actions[ai]
        ai += 1
        eshield = 0
        if kind == "atk":
            d = max(0, val - sh); hp -= d; lost += d
        elif kind == "def":
            eshield = val
        elif kind == "burn":
            burns[rng.randrange(3)] += val
        elif kind == "disable":
            disabled[rng.randrange(3)] = val
        elif kind == "heal":
            ehp = min(enemy.max_hp, ehp + val)
        elif kind == "evade":
            evade = True
        elif kind == "short":
            short = True
        if hp <= 0:
            return False, turn, lost
    return False, max_turns, lost


def report(enemy, n=3000, hp=30, seed=1, base=STARTER, tag=""):
    rng = random.Random(seed)
    res = [simulate(enemy, hp, rng, base=base) for _ in range(n)]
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
        Enemy("Glitch Bot", 30, [("atk", 8), ("evade", 0), ("atk", 8)], [LEG, HEAD], 6),
        Enemy("Hacker", 70, [("disable", 2), ("atk", 13), ("def", 12)], [HEAD, LEG], 10),
    ]


if __name__ == "__main__":
    for e in enemies(sys.argv[1] if len(sys.argv) > 1 else "new"):
        report(e, tag="start")
        report(e, base=MID, tag="mid")
