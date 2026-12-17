class_name GameResult
extends RefCounted

## Valeurs provisoires, à valider avec l'équipe
const SEUIL_REUSSITE: int = 6  # intelligence minimale pour valider l'année
const SEUIL_SEREIN: int = 6    # santé mentale minimale pour finir "serein"

## Dernier résultat calculé, lu par l'écran de fin (end_screen/end_screen.tscn)
static var dernier_resultat: Dictionary = {}

## Fin immédiate : la santé mentale est tombée à 0
static func est_abandon(joueur: Player) -> bool:
	return joueur.mental_health <= 0

static func calculer_score(joueur: Player) -> int:
	var bonus: int = joueur.endurance + joueur.discipline + joueur.motivation
	return joueur.mental_health * 100 + joueur.intelligence * 100 + bonus * 10 + int(joueur.money / 10.0)

## Abandon volontaire (bouton « Abandonner ») : la partie s'arrête tout de suite
static func abandonner(joueur: Player) -> Dictionary:
	var profil: String = ""
	if joueur.role != null:
		profil = str(joueur.role.id)
	dernier_resultat = {
		"fin": "Abandon volontaire",
		"message": "Tu as décidé d'arrêter ta partie avant la fin des cinq semaines.",
		"score": calculer_score(joueur),
		"sante": joueur.mental_health,
		"intelligence": joueur.intelligence,
		"argent": joueur.money,
		"profil": profil,
		"abandon_volontaire": true
	}
	return dernier_resultat

## Calcule la fin de partie, la mémorise dans dernier_resultat et la retourne
static func evaluer(joueur: Player) -> Dictionary:
	var profil: String = ""
	if joueur.role != null:
		profil = str(joueur.role.id)
	var fin: String
	var message: String
	if est_abandon(joueur):
		fin = "Abandon pour santé mentale"
		message = "Ta santé mentale est tombée à zéro : tu as décroché."
	elif joueur.intelligence < SEUIL_REUSSITE:
		fin = "Échec académique"
		message = "Tu n'as pas assez de réussite scolaire pour valider l'année."
	elif joueur.mental_health >= SEUIL_SEREIN:
		fin = "Diplômé serein"
		message = "Tu as ton diplôme et tu es en forme. Bravo !"
	else:
		fin = "Diplômé épuisé"
		message = "Tu as ton diplôme, mais de justesse et à bout de forces."
	dernier_resultat = {
		"fin": fin,
		"message": message,
		"score": calculer_score(joueur),
		"sante": joueur.mental_health,
		"intelligence": joueur.intelligence,
		"argent": joueur.money,
		"profil": profil
	}
	return dernier_resultat
