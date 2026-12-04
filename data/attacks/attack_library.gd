class_name AttackLibrary
extends Resource

@export var attacks: Array[AttackData] = []


func get_attack(attack_id: StringName) -> AttackData:
	for attack in attacks:
		if attack.id == attack_id:
			return attack
	return null
