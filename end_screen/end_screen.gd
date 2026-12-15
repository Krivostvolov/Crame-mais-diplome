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
	_ajouter_bilan(resultat)
	_bouton_rejouer.pressed.connect(_on_rejouer)

func _on_rejouer() -> void:
	SoundFX.play_effect()
	get_tree().change_scene_to_file(GAME_SCENE)

## Bilan pédagogique : ce que la partie montre, selon le profil et les choix du joueur
func _ajouter_bilan(resultat: Dictionary) -> void:
	var profil: String = str(resultat.get("profil", ""))
	var sante: int = int(resultat.get("sante", 0))
	var intelligence: int = int(resultat.get("intelligence", 0))
	var argent: int = int(resultat.get("argent", 0))
	var lignes: PackedStringArray = []

	if sante <= 0:
		lignes.append("Quand la santé mentale s'effondre, les études passent au second plan : s'épuiser pour réussir peut finir par tout faire abandonner.")
	elif intelligence < GameResult.SEUIL_REUSSITE:
		lignes.append("Se ménager est important, mais sans assez de travail la réussite scolaire ne suit pas : il faut trouver un équilibre.")
	elif sante < GameResult.SEUIL_SEREIN:
		lignes.append("Tu as réussi, mais au prix de ta santé mentale : réussir ne devrait pas coûter aussi cher.")
	else:
		lignes.append("Tu as réussi en gardant ton équilibre : alterner travail, repos et activités qui font du bien est la clé.")

	if profil == "etudiant_etranger":
		lignes.append("En tant qu'étudiant étranger, tu as dû ajouter des démarches administratives (la préfecture) à tes études : cette charge supplémentaire pèse sur le moral.")
	else:
		lignes.append("Chaque profil a ses contraintes : rejoue avec un autre profil, par exemple étudiant étranger, pour comparer.")

	if argent <= 0:
		lignes.append("Tu as fini sans argent : la précarité oblige à travailler, ce qui prend du temps sur les révisions et le repos.")

	lignes.append("Si tu traverses une période difficile, parles-en à une personne de confiance ou au service de santé de ton établissement.")

	var conteneur: Node = _stats.get_parent()
	var titre := Label.new()
	titre.text = "Ce que cette partie montre"
	titre.add_theme_font_size_override("font_size", 22)
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var texte := Label.new()
	texte.text = "\n".join(lignes)
	texte.add_theme_font_size_override("font_size", 16)
	texte.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	texte.custom_minimum_size = Vector2(680, 0)
	var place: int = _stats.get_index() + 1
	conteneur.add_child(titre)
	conteneur.move_child(titre, place)
	conteneur.add_child(texte)
	conteneur.move_child(texte, place + 1)
