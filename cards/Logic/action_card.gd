class_name ActionCard
extends Resource

## Malus du débuff « run-down » : -1 sur chaque caractéristique modifiée par une carte
const MALUS_RUN_DOWN: int = 1
const NB_CRENEAUX: int = 26  # une journée = 26 créneaux de 30 min (créneau 0 = 8h00)
const JOURS_COURTS: Array[String] = ["Lun", "Mar", "Mer", "Jeu", "Ven", "Sam", "Dim"]
const STAT_LABELS: Dictionary[StringName, String] = {
	&"mental_health": "Santé mentale",
	&"intelligence": "Intelligence",
	&"endurance": "Endurance",
	&"discipline": "Discipline",
	&"motivation": "Motivation",
	&"money": "Argent"
}

@export var id: StringName = &""
@export var title: String = ""
@export_multiline var description: String = ""

@export var is_mandatory: bool = false
@export var profile: StringName = &""  # vide = concerne tous les profils

@export_group("Placement")
@export var beginnig: int = 0  # premier créneau où la carte peut commencer (0 = 8h, 20 = 18h, 28 = 22h)
@export var end_limit: int = 26  # la carte doit se terminer avant ce créneau
@export var duration_hours: int = 1  # durée en créneaux de 30 min
@export var max_per_week: int = 1  # nombre de placements possibles par semaine
@export_range(1, 5) var first_week: int = 1
@export var recurring: bool = true  # true = revient chaque semaine dès first_week ; false = uniquement à first_week

@export_group("Effets sur les stats")
@export var effect_mental_health: int = 0
@export var effect_intelligence: int = 0
@export var effect_endurance: int = 0
@export var effect_discipline: int = 0
@export var effect_motivation: int = 0
@export var effect_money: int = 0

@export var name_effect: String = ""

func get_effects() -> Dictionary[StringName, int]:
	return {
		&"mental_health": effect_mental_health,
		&"intelligence": effect_intelligence,
		&"endurance": effect_endurance,
		&"discipline": effect_discipline,
		&"motivation": effect_motivation,
		&"money": effect_money
	}

## Applique les effets de la carte sur un Player, en tenant compte
## de ses buffs/debuffs (discipline module les pertes de santé mentale,.
func apply_to(target_player: Player) -> Dictionary:
	var appliques: Dictionary = {}
	var effects := get_effects()

	for stat_id in effects:
		var amount: int = effects[stat_id]
		if amount == 0:
			continue
		amount = _apply_modifiers(stat_id, amount, target_player)
		var ancienne_valeur: int = int(target_player.get(stat_id))
		var nouvelle_valeur: int = ancienne_valeur + amount
		target_player.set(stat_id, nouvelle_valeur)
		appliques[stat_id] = nouvelle_valeur - ancienne_valeur

	return appliques

## Annule les effets réellement appliqués (valeurs renvoyées par apply_to)
func retirer_effets(target_player: Player, appliques: Dictionary) -> void:
	for stat_id in appliques:
		target_player.set(stat_id, int(target_player.get(stat_id)) - int(appliques[stat_id]))


## ou &"" si la pose est possible. Le calcul tient compte des buffs/debuffs (comme apply_to)
## et du malus « run-down », pour refléter la perte réelle.
func get_missing_stat(target_player: Player, extra: ActionCard = null) -> StringName:
	for stat_id in Player.STAT_IDS:
		var value := target_player.get_stat(stat_id)

		for card: ActionCard in [self, extra]:
			if card == null:
				continue

			var amount: int = card.get("effect_" + stat_id)

			if amount == 0:
				continue

			amount = card._apply_modifiers(stat_id, amount, target_player)

			if target_player.has_debuff(&"run-down"):
				amount -= MALUS_RUN_DOWN

			value = mini(value + amount, PlayerRole.MAX_STAT)

			if value < 0:
				return stat_id

	return &""

func _apply_modifiers(stat_id: StringName, amount: int, target_player: Player) -> int:
	if stat_id == &"mental_health" and amount < 0:
		if target_player.buffs.has(&"disciplined"):
			amount = int(round(amount * 0.5))
		elif target_player.debuffs.has(&"undisciplined"):
			amount = int(round(amount * 1.5))
	elif stat_id == &"intelligence" and amount > 0:
		if target_player.buffs.has(&"motivated"):
			amount = int(round(amount * 1.5))
		elif target_player.debuffs.has(&"unmotivated"):
			amount = int(round(amount * 0.5))
	return amount

## Effets lisibles, une ligne par stat (ex : "Santé mentale +1")
func format_effects() -> String:
	var lines: Array[String] = []
	var effects := get_effects()
	for stat_id in effects:
		var amount: int = effects[stat_id]
		if amount != 0:
			var ligne: String = "%s %+d" % [STAT_LABELS[stat_id], amount]
			if stat_id == &"money":
				ligne += " €"
			lines.append(ligne)
	return "\n".join(lines)

## Créneau -> heure (0 = "8h", 1 = "8h30", 28 = "22h")
static func slot_to_text(slot: int) -> String:
	var heures: int = 8 + floori(slot / 2.0)
	if slot % 2 == 0:
		return "%dh" % heures
	return "%dh30" % heures

func format_window() -> String:
	if end_limit >= NB_CRENEAUX and end_limit - beginnig > duration_hours:
		return "dès %s" % slot_to_text(beginnig)
	return "%s-%s" % [slot_to_text(beginnig), slot_to_text(end_limit)]

func format_duration() -> String:
	var minutes: int = duration_hours * 30
	if minutes % 60 == 0:
		return "%dh" % floori(minutes / 60.0)
	return "%dh%02d" % [floori(minutes / 60.0), minutes % 60]

## Ex : "Lun/Mar/Mer/Jeu · 22h-23h · 1h"
func format_placement() -> String:
	return "%s · %s" % [format_window(), format_duration()]
