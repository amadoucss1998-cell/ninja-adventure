extends Node
## Global signal bus. Decouples systems — nothing holds a direct reference
## to another system's node tree; everything talks through these signals.

signal speed_changed(value: float)
signal altitude_changed(value: float)
signal bank_changed(value: float)

signal player_damaged(amount: float)
signal player_healed(amount: float)
signal player_died()

signal entity_damaged(target: Node, amount: float)
signal entity_destroyed(target: Node)

signal pickup_collected(type: String)

signal objective_progress(objective_id: String, current: int, required: int)
signal objective_completed(objective_id: String)

signal mission_started(mission_id: String)
signal mission_complete(mission_id: String, stats: Dictionary)
signal mission_failed(mission_id: String, reason: String)

signal game_paused()
signal game_resumed()
