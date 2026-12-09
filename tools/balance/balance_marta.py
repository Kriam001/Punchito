"""Balance of Marta. Keep in step with "marta" in scripts/characters/characters.gd.
For now she uses Punchito's decks: give her her own here (and her own cards in
`cards=`) when she gets them in the game.

    python tools/balance/balance_marta.py
"""
from balance_sim import Character, run, ARM, LEG, STARTER, MID

MARTA = Character(
    "Marta", hp=25,
    slots=[LEG, LEG, None],
    passive={LEG: 1, ARM: -1},          # kicks +1, punches -1
    starter=STARTER, mid=MID,
)

if __name__ == "__main__":
    run(MARTA)
