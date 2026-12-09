extends Node

enum CardSlotType {
	ARM,
	LEG,
	HEAD,
	ACCESORY,
	NOTHING
}

enum SlotUpgrade {
    POWERED,
    BURNED,
    DISABLED,
    REWIRED   # The slot temporarily takes another type (Slot.apply_rewire).
}
