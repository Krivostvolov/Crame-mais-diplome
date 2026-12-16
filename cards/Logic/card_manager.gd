class_name CardManager
extends RefCounted

signal availability_changed
signal week_advanced(new_week: int)

const MAX_WEEK: int = 5

var _all_cards: Array[ActionCard] = []
var _placed_counts: Dictionary = {}  # id de carte -> nombre de placements cette semaine
var _current_week: int = 1
var _current_profile: StringName = &""
var effets_derniere_carte: Dictionary = {}  # effets réellement appliqués par le dernier place_card

const CARTES_CHERES: Array[String] = [
	"res://cards/Data/repas.tres",
	"res://cards/Data/amis.tres",
]
var _cartes_cheres_actives: bool = true

func _init(cards: Array[ActionCard]) -> void:
	_all_cards = cards

## À appeler une seule fois, au début de la partie
func start_game(profile: StringName) -> void:
	_current_profile = profile
	_current_week = 1
	_placed_counts.clear()
	availability_changed.emit()

## Combien de fois la carte peut encore être placée cette semaine
func get_remaining(card: ActionCard) -> int:
	return card.max_per_week - int(_placed_counts.get(card.id, 0))

func set_cartes_cheres_actives(actif: bool) -> void:
	_cartes_cheres_actives = actif
	availability_changed.emit()

func get_available_cards() -> Array[ActionCard]:
	var result: Array[ActionCard] = []
	for card in _all_cards:
		if _matches_week_and_profile(card) and get_remaining(card) > 0:
			result.append(card)
	return result

func get_pending_mandatory_cards() -> Array[ActionCard]:
	var result: Array[ActionCard] = []
	for card in get_available_cards():
		if card.is_mandatory:
			result.append(card)
	return result

func place_card(card: ActionCard, target_player: Player) -> bool:
	if get_remaining(card) <= 0:
		return false
	effets_derniere_carte = card.apply_to(target_player)
	_placed_counts[card.id] = int(_placed_counts.get(card.id, 0)) + 1
	availability_changed.emit()
	return true

## Retire une carte posée : annule ses effets et la rend de nouveau disponible
func unplace_card(card: ActionCard, target_player: Player, appliques: Dictionary) -> void:
	card.retirer_effets(target_player, appliques)
	_placed_counts[card.id] = maxi(int(_placed_counts.get(card.id, 0)) - 1, 0)
	availability_changed.emit()

## Combien de fois la carte a déjà été placée cette semaine
func get_placed_count(card_id: StringName) -> int:
	return int(_placed_counts.get(card_id, 0))

func is_card_placed(card_id: StringName) -> bool:
	return int(_placed_counts.get(card_id, 0)) > 0

func can_advance_week() -> bool:
	return get_pending_mandatory_cards().is_empty()

func get_current_week() -> int:
	return _current_week

func is_last_week() -> bool:
	return _current_week >= MAX_WEEK

## Passe à la semaine suivante si les obligatoires sont réglées.
## Réinitialise les compteurs : les cartes "recurring" redeviennent dispo.
func advance_week() -> bool:
	if not can_advance_week():
		return false
	if is_last_week():
		return false
	_current_week += 1
	_placed_counts.clear()
	week_advanced.emit(_current_week)
	availability_changed.emit()
	return true

func _matches_week_and_profile(card: ActionCard) -> bool:
	var week_ok: bool
	if card.recurring:
		week_ok = _current_week >= card.first_week
	else:
		week_ok = _current_week == card.first_week
	var profile_ok: bool = card.profile == &"" or card.profile == _current_profile
	return week_ok and profile_ok
