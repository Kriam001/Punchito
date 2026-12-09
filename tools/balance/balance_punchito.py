"""Balance of Punchito (default character). Keep in step with "punchito" in
scripts/characters/characters.gd.

    python tools/balance/balance_punchito.py
"""
from balance_sim import Character, run, ARM, LEG, STARTER, MID

PUNCHITO = Character(
    "Punchito", hp=30,
    slots=[None, ARM, ARM],
    passive={ARM: 1, LEG: -1},          # punches +1, kicks -1
    starter=STARTER, mid=MID,
)

if __name__ == "__main__":
    run(PUNCHITO)
