extends Control

## Scène lancée quand on clique sur "Rejouer" : retour au menu principal
const GAME_SCENE := "res://main_menu/main_menu.tscn"

@onready var _titre: Label = %Titre
@onready var _message: Label = %Message
@onready var _score: Label = %Score
@onready var _stats: Label = %Stats
@onready var _bouton_rejouer: Button = %BoutonRejouer

func _ready() -> void:
	var resultat: Dictionary = GameResult.dernier_resultat
	if resultat.is_empty():
		push_warning("Aucun résultat de partie : écran de fin lancé seul (valeurs de test).")
		resultat = {
			"fin": "Diplômé serein",
			"message": "Tu as ton diplôme et tu es en forme. Bravo !",
			"score": 1234,
			"sante": 8,
			"intelligence": 7,
			"argent": 1800
		}

	_titre.text = resultat["fin"]
	_message.text = resultat["message"]
	_score.text = "Score : %d" % resultat["score"]
	_stats.text = "Santé mentale %d | Intelligence %d | Argent %d €" % [resultat["sante"], resultat["intelligence"], resultat["argent"]]
	_bouton_rejouer.pressed.connect(_on_rejouer)

func _on_rejouer() -> void:
	SoundFX.play_effect()
	get_tree().change_scene_to_file(GAME_SCENE)
