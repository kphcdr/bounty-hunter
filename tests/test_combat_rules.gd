extends SceneTree

const Weapons := preload("res://scripts/combat_weapon_rules.gd")
const Session := preload("res://scripts/combat_session.gd")
var failures := 0

func _initialize() -> void:
	test_inventory()
	test_probability()
	test_session()
	test_area_damage()
	if failures == 0:
		print("PASS: combat probabilities, individual weapon quotas, side ownership, damage and outcomes")
	quit(1 if failures > 0 else 0)

func check(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func member(id: String, health: int, weapons: Array, maximum := 100) -> Dictionary:
	return {"id": id, "health": health, "max_health": maximum, "weapons": weapons}

func test_inventory() -> void:
	var items: Array[Dictionary] = [{"kind": &"dagger"}, {"kind": &"dagger"}, {"kind": &"bread"}, {"kind": &"gun"}, {"kind": &"claw"}]
	check(Weapons.inventory_weapons(items) == [&"dagger", &"dagger", &"gun"], "Each actual weapon must count; food and claws must not")

func test_probability() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 72017
	var dagger_hits := 0
	var machine_multiple := 0
	var gatling_multiple := 0
	for index in 20000:
		var dagger := Weapons.roll(&"dagger", rng)
		dagger_hits += int(dagger.hits)
		check(int(dagger.damage) in [0, 5], "Dagger damage must be 0 or 5")
		var gun := Weapons.roll(&"gun", rng)
		check(int(gun.damage) == 2, "Gun must always deal 2 damage")
		var machine := Weapons.roll(&"machine_gun", rng)
		check(int(machine.hits) >= 1 and int(machine.hits) <= 6, "Machine gun must guarantee one hit, with at most six")
		check(int(machine.damage) == int(machine.hits) * 2, "Each machine gun hit must deal 2")
		check(machine.hit_sequence.size() == 6 and machine.hit_sequence.count(true) == machine.hits,
			"Machine gun burst feedback must match the independently rolled hits")
		machine_multiple += 1 if int(machine.hits) > 1 else 0
		var gatling := Weapons.roll(&"gatling", rng)
		check(int(gatling.hits) >= 1 and int(gatling.hits) <= 12, "Gatling must guarantee one hit, with at most twelve")
		check(gatling.hit_sequence.size() == 12 and gatling.hit_sequence.count(true) == gatling.hits,
			"Gatling burst feedback must match the independently rolled hits")
		gatling_multiple += 1 if int(gatling.hits) > 1 else 0
	check(dagger_hits > 9700 and dagger_hits < 10300, "Dagger chance must be approximately 50 percent")
	check(machine_multiple > 4600 and machine_multiple < 6000, "Six independent 1/6 trials must allow multiple hits")
	check(gatling_multiple > 4600 and gatling_multiple < 6000, "Twelve independent 1/12 trials must allow multiple hits")

func test_session() -> void:
	var session := Session.new()
	session.rng.seed = 61
	var own: Array[Dictionary] = [member("player", 8, [&"dagger", &"gun", &"dagger"], 10)]
	var opponents: Array[Dictionary] = [member("enemy", 100, [&"claw"])]
	check(session.setup(own, opponents), "Valid teams must initialize")
	check(int(session.allies[0].health) == 8, "Entering combat must preserve existing health")
	var player_rounds := 0
	var enemy_rounds := 0
	for _round in 500:
		# Large health values keep the distribution check independent of combat termination.
		session.allies[0].health = 10000
		session.enemies[0].health = 10000
		var actor_id := "player" if session.acting_side == Session.Side.PLAYER else "enemy"
		var target_id := "enemy" if actor_id == "player" else "player"
		player_rounds += 1 if actor_id == "player" else 0
		enemy_rounds += 1 if actor_id == "enemy" else 0
		check(session.attack(target_id, actor_id).is_empty(), "Inactive side must not attack")
		check(not session.begin_round(), "Active quotas must not refresh early")
		var seen := {}
		while not session.round_complete():
			var instance_index := int(session.selected_instances[actor_id])
			check(not seen.has(instance_index), "Each individual weapon must appear only once per round")
			seen[instance_index] = true
			check(session.attack(actor_id, "invalid").is_empty(), "Invalid target must not consume quota")
			check(not session.attack(actor_id, target_id).is_empty(), "Selected weapon must be usable")
		check(seen.size() == (3 if actor_id == "player" else 1), "Two daggers and one gun must give three attacks")
		check(session.attack(actor_id, target_id).is_empty(), "Completed round must reject additional attacks")
		check(session.begin_round(), "Completed round must permit exactly one new side draw")
	check(player_rounds > 205 and player_rounds < 295, "Each round must select sides with equal probability")
	check(player_rounds + enemy_rounds == 500, "Exactly one side must act each round")
	check(int(own[0].health) == 8, "Session must not mutate input snapshot")

func test_area_damage() -> void:
	var session := Session.new()
	var own: Array[Dictionary] = [member("player", 8, [&"earthquake_staff"], 10)]
	var opponents: Array[Dictionary] = [member("a", 2, [&"claw"], 15), member("b", 15, [&"claw"], 15), member("c", 0, [&"claw"], 15)]
	check(session.setup(own, opponents), "Area test must initialize")
	while session.acting_side != Session.Side.PLAYER:
		for enemy in session.enemies:
			if int(enemy.health) > 0:
				session.attack(str(enemy.id), "player")
		session.allies[0].health = 8
		session.begin_round()
	var report := session.attack("player", "")
	check(int(session.enemies[0].health) == 0 and int(session.enemies[1].health) == 12, "Staff must damage all living enemies by 3")
	check(report.targets.size() == 2, "Dead enemies must not be hit again")
	check(session.outcome == Session.Outcome.ACTIVE, "One survivor must keep battle active")
	check(session.attack("player", "b").is_empty(), "Area weapon cannot be used again this round")
	session.enemies[1].health = 1
	session.begin_round()
	while session.acting_side != Session.Side.PLAYER:
		session.attack("b", "player")
		session.allies[0].health = 8
		session.begin_round()
	session.attack("player", "")
	check(session.outcome == Session.Outcome.WON, "All enemies dead must produce victory")
	check(not session.begin_round() and session.attack("player", "b").is_empty(), "Finished battle must reject further actions")
	var invalid := Session.new()
	check(not invalid.setup(own, [{"id": "bad"}]), "Missing enemy stats must not be invented")
