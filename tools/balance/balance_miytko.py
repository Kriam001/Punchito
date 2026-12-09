"""Balance of Miytko. Keep in step with "miytko" in scripts/characters/characters.gd.
For now he uses Punchito's decks: give him his own here (and his own cards in
`cards=`) when he gets them in the game.

    python tools/balance/balance_miytko.py
"""
from balance_sim import Character, run, HEAD, STARTER, MID

MIYTKO = Character(
    "Miytko", hp=35,
    slots=[HEAD, HEAD, HEAD],
    passive={HEAD: 2},                  # head attacks +2
    starter=STARTER, mid=MID,
)

if __name__ == "__main__":
    run(MIYTKO)
