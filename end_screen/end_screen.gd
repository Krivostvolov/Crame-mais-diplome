extends Control

## Scène lancée quand on clique sur "Rejouer" : retour au menu principal
const GAME_SCENE := "res://main_menu/main_menu.tscn"

@onready var _titre: Label = %Titre
@onready var _message: Label = %Message
@onready var _valeur_score: Label = %ValeurScore
@onready var _valeur_sante: Label = %ValeurSante
@onready var _valeur_intelligence: Label = %ValeurIntelligence
@onready var _valeur_argent: Label = %ValeurArgent
@onready var _bilan: Label = %Bilan
@onready var _bouton_rejouer: Button = %BoutonRejouer

func _ready() -> void:
	var resultat: Dictionary = GameResult.dernier_resultat
	if resultat.is_empty():
		push_warning("Aucun résultat de partie : écran de fin lancé seul (valeurs de test).")
		resultat = {
			"fin": "Diplômé par chance",
			"message": "Oups, le chien du Z. a mangé ton diplôme...",
			"score": 67,
			"sante": 1,
			"intelligence": 1,
			"argent": 1,
			"profil": "etudiant"
		}

	_titre.text = str(resultat["fin"]).to_upper()
	_message.text = resultat["message"]
	_valeur_score.text = str(int(resultat["score"]))
	_valeur_sante.text = str(int(resultat.get("sante", 0)))
	_valeur_intelligence.text = str(int(resultat.get("intelligence", 0)))
	_valeur_argent.text = "%d €" % int(resultat.get("argent", 0))
	_bilan.text = _construire_bilan(resultat)
	_bouton_rejouer.pressed.connect(_on_rejouer)

	# Apparition en fondu, comme un générique de fin
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 1.5)

func _on_rejouer() -> void:
	SoundFX.play_effect()
	get_tree().change_scene_to_file(GAME_SCENE)

## Bilan pédagogique : ce que la partie montre, selon le profil et les choix du joueur
func _construire_bilan(resultat: Dictionary) -> String:
	var profil: String = str(resultat.get("profil", ""))
	var sante: int = int(resultat.get("sante", 0))
	var intelligence: int = int(resultat.get("intelligence", 0))
	var argent: int = int(resultat.get("argent", 0))
	var lignes: PackedStringArray = []

	if bool(resultat.get("abandon_volontaire", false)):
		lignes.append("Tu as abandonné avant la fin. Beaucoup d'étudiants décrochent quand les démarches, l'argent et la fatigue s'accumulent : ce n'est pas un échec personnel. En parler tôt à un enseignant, à l'administration ou au service de santé de l'établissement permet souvent de trouver une solution.")
	elif sante <= 0:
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

	return "\n".join(lignes)
