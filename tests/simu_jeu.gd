extends SceneTree
## Simulation automatique : joue des parties complètes avec le VRAI code du jeu
## (vraies scènes, vraies cartes, vraies règles, vrai écran de fin) et vérifie tout.
## Arguments après "--" : nombre de parties (500 par défaut), graine aléatoire (facultatif).

const PLAYER_PATH := "user://created_player.tres"
const SCENE_EDT := "res://edt/scenes/interface_edt.tscn"
const SCENE_CREATION := "res://character_creation/ui/character_creation.tscn"
const SCENE_FIN := "res://end_screen/end_screen.tscn"
const SCENE_MENU := "res://main_menu/main_menu.tscn"
const RAPPORT := "/tmp/simu_rapport.txt"
const ROLES: Array[String] = [
	"res://character_creation/data/etudiant_natif.tres",
	"res://character_creation/data/etudiant_etranger.tres",
	"res://character_creation/data/etudiant_resident.tres",
]
const METHODES_EDT: Array[String] = [
	"_planifier", "_poser_carte", "_retirer_carte_posee", "_cours_du_jour",
	"_nb_cartes_posees", "_chevauche",
]
## Stratégies : [id de carte, nombre de tentatives par semaine]
const STRATEGIES: Dictionary = {
	"aleatoire": [],
	"equilibre": [["reviser", 3], ["sport", 1], ["repas", 2], ["job_weekday", 1], ["amis", 1]],
	"tout_reviser": [["reviser", 5]],
	"sport_revision": [["sport", 2], ["reviser", 3]],
	"rien": [],
	"fete": [["amis", 2], ["repas", 2], ["menage", 1]],
	"nuits_blanches": [["nuit_blanche", 4], ["reviser", 2]],
	"job_max": [["job_weekday", 2], ["rediger_cv", 1], ["repas", 2]],
	"malin_a": [["reviser", 2], ["sport", 1], ["menage", 1]],
	"malin_b": [["reviser", 3], ["repas", 1], ["sport", 1], ["menage", 1]],
	"calme": [["reviser", 2], ["menage", 2], ["repas", 1]],
}

var rng := RandomNumberGenerator.new()
# Scripts du jeu chargés à l'exécution (et non à la compilation) : ils utilisent les autoloads
var PlayerCls = null
var GameResultCls = null
var CharacterDraftCls = null
var erreurs: Dictionary = {}
var exemples: Dictionary = {}
var infos: Dictionary = {}
var infos_ex: Dictionary = {}
var bilan_profil: Dictionary = {}
var bilan_strategie: Dictionary = {}
var stats_fin: Dictionary = {}
var trajectoire: Dictionary = {}
var scores: Dictionary = {}
var nb_parties: int = 0
var nb_blocages: int = 0
var nb_semaines: int = 0
var nb_cartes_posees_total: int = 0
var nb_clics_refuses: int = 0
var sauvegarde_faite: bool = false
var perso_existait: bool = false


func _initialize() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var nb: int = 500
	var graine: int = 20261217
	if args.size() > 0:
		nb = int(args[0])
	if args.size() > 1:
		graine = int(args[1])
	rng.seed = graine
	print("Simulation : %d parties, graine %d" % [nb, graine])
	_sauvegarder_perso()
	_tout_jouer(nb)


func _tout_jouer(nb: int) -> void:
	await process_frame
	PlayerCls = load("res://character_creation/data/player.gd")
	GameResultCls = load("res://cards/logic/game_result.gd")
	CharacterDraftCls = load("res://character_creation/data/character_draft.gd")
	if not _verifier_api():
		_restaurer_perso()
		quit(2)
		return
	await _tester_creation()
	var roles: Array = []
	for chemin in ROLES:
		roles.append(load(chemin))
	var noms: Array = STRATEGIES.keys()
	for n in nb:
		var role = roles[n % roles.size()]
		var strat: String = noms[floori(float(n) / roles.size()) % noms.size()]
		await _jouer_partie(n, role, strat)
		nb_parties += 1
		if (n + 1) % 25 == 0:
			print("... %d / %d parties jouees" % [n + 1, nb])
	_rapport()
	_restaurer_perso()
	quit(1 if not erreurs.is_empty() else 0)


# ---------------------------------------------------------------------------
# Outils
# ---------------------------------------------------------------------------

func _err(ctx: String, titre: String) -> void:
	erreurs[titre] = int(erreurs.get(titre, 0)) + 1
	if not exemples.has(titre):
		exemples[titre] = ctx


func _info(ctx: String, titre: String) -> void:
	infos[titre] = int(infos.get(titre, 0)) + 1
	if not infos_ex.has(titre):
		infos_ex[titre] = ctx


## Vérifie que les fonctions du jeu appelées par la simulation existent (sinon le jeu a changé)
func _verifier_api() -> bool:
	var scene: Node = (load(SCENE_EDT) as PackedScene).instantiate()
	var ok: bool = true
	for nom in METHODES_EDT:
		if not scene.get_node("%Grille").has_method(nom):
			print("API MANQUANTE dans la grille : " + nom)
			ok = false
	for nom in ["valider_placement", "retirer_carte", "partie_terminee", "_on_valider_semaine",
			"_on_abandon_confirme"]:
		if not scene.get_node("%Panel").has_method(nom):
			print("API MANQUANTE dans le panneau : " + nom)
			ok = false
	scene.free()
	return ok


func _sauvegarder_perso() -> void:
	var chemin: String = ProjectSettings.globalize_path(PLAYER_PATH)
	var copie: String = chemin + ".sauvegarde_simu"
	if FileAccess.file_exists(copie):
		sauvegarde_faite = true  # un essai précédent a été interrompu : on garde SA sauvegarde
		return
	if FileAccess.file_exists(PLAYER_PATH):
		perso_existait = true
		DirAccess.copy_absolute(chemin, copie)
		sauvegarde_faite = true


func _restaurer_perso() -> void:
	var chemin: String = ProjectSettings.globalize_path(PLAYER_PATH)
	var copie: String = chemin + ".sauvegarde_simu"
	if sauvegarde_faite and FileAccess.file_exists(copie):
		DirAccess.copy_absolute(copie, chemin)
		DirAccess.remove_absolute(copie)
	elif not perso_existait and FileAccess.file_exists(PLAYER_PATH):
		DirAccess.remove_absolute(chemin)


## Crée un personnage comme le ferait un joueur : dépense au hasard une partie (ou tous) ses points
func _creer_perso(role) :
	var draft = CharacterDraftCls.new(role)
	var a_depenser: int = draft.get_available_points()
	if rng.randf() < 0.3:
		a_depenser = rng.randi_range(0, a_depenser)
	var essais: int = 0
	var depenses: int = 0
	while depenses < a_depenser and essais < 300:
		essais += 1
		var stat: StringName = PlayerCls.STAT_IDS[rng.randi_range(0, PlayerCls.STAT_IDS.size() - 1)]
		if draft.change_stat(stat, 1):
			depenses += 1
	return draft.finish()


func _instantane(joueur) -> Array:
	return [joueur.mental_health, joueur.intelligence, joueur.endurance,
		joueur.discipline, joueur.motivation, joueur.money]


func _cle(jour: int, entree: Dictionary) -> String:
	return "%d|%d|%s" % [jour, int(entree["debut"]), str(entree["action"].id)]


## Toutes les cartes posées dans la grille de la semaine : [{jour, entree}]
func _cartes_posees(edt) -> Array:
	var res: Array = []
	for jour in 5:
		for e in edt._cours_du_jour(jour):
			if e["type"] == 1:
				res.append({"jour": jour, "entree": e})
	return res


func _cles_posees(edt) -> Array:
	var res: Array = []
	for c in _cartes_posees(edt):
		res.append(_cle(c["jour"], c["entree"]))
	res.sort()
	return res


## État complet visible : caractéristiques, argent, compteurs de cartes, cartes dans la grille
func _etat(panel, edt) -> Array:
	var compteurs: Array = []
	for c in panel.manager.get_available_cards():
		compteurs.append([str(c.id), panel.manager.get_placed_count(c.id)])
	return [_instantane(panel.player), compteurs, _cles_posees(edt)]


func _visible(panel, carte) -> bool:
	return panel._cartes_cheres_actives or not (carte.resource_path in panel.CARTES_CHERES)


func _positions_ok(edt, carte) -> Array:
	var res: Array = []
	for jour in 5:
		for slot in 26:
			if edt._planifier(carte, jour, slot)["ok"]:
				res.append([jour, slot])
	return res


## Pose la carte à une place valide choisie au hasard (comme un clic du joueur).
## Renvoie {jour, entree} si la carte est bien posée, {} sinon.
func _poser(ctx: String, panel, edt, carte) -> Dictionary:
	var positions: Array = _positions_ok(edt, carte)
	if positions.is_empty():
		return {}
	var choix: Array = positions[rng.randi_range(0, positions.size() - 1)]
	var avant_cles: Array = _cles_posees(edt)
	var avant: int = panel.manager.get_placed_count(carte.id)
	edt._poser_carte(carte, choix[0], choix[1])
	var apres: int = panel.manager.get_placed_count(carte.id)
	if apres != avant + 1:
		# Refusée au dernier moment (par exemple : pas assez de caractéristiques)
		if edt.has_method("_ce_qui_manque"):
			var manque: String = str(edt.call("_ce_qui_manque", carte))
			if manque != "":
				if carte.is_mandatory:
					_err(ctx + " | " + str(carte.id) + " | " + manque,
						"carte OBLIGATOIRE refusée pour manque de caractéristiques")
				else:
					_info(ctx + " | " + str(carte.id), "carte refusée : caractéristiques insuffisantes")
				return {}
		_err(ctx + " | carte " + str(carte.id) + " | compteur " + str(avant) + " -> " + str(apres),
			"carte jugée posable mais refusée ou mal comptée")
		return {}
	nb_cartes_posees_total += 1
	for c in _cartes_posees(edt):
		var k: String = _cle(c["jour"], c["entree"])
		if not avant_cles.has(k) and c["entree"]["action"] == carte:
			return c
	_err(ctx + " | carte " + str(carte.id), "carte posée introuvable dans la grille")
	return {}


func _retirer_tout(edt) -> void:
	for tour in 40:
		var retirable: Array = []
		for c in _cartes_posees(edt):
			if c["entree"]["action"].id != &"sieste":
				retirable.append(c)
		if retirable.is_empty():
			return
		edt._retirer_carte_posee(retirable[0]["jour"], retirable[0]["entree"])


func _carte_dispo(panel, id: String) :
	var candidates: Array = []
	for c in panel.manager.get_available_cards():
		if c.is_mandatory or not _visible(panel, c):
			continue
		if id == "?" or str(c.id) == id:
			candidates.append(c)
	if candidates.is_empty():
		return null
	return candidates[rng.randi_range(0, candidates.size() - 1)]


# ---------------------------------------------------------------------------
# Une semaine
# ---------------------------------------------------------------------------

func _poser_obligatoires(ctx: String, panel, edt) -> bool:
	for tour in 12:
		var attente: Array = panel.manager.get_pending_mandatory_cards()
		if attente.is_empty():
			return true
		var carte = attente[0]
		if not _poser(ctx, panel, edt, carte).is_empty():
			continue
		# Impossible tant que d'autres cartes sont posées : le joueur peut les retirer
		var plafond: bool = edt._nb_cartes_posees() >= 6
		_retirer_tout(edt)
		if not _poser(ctx, panel, edt, carte).is_empty():
			if plafond:
				_info(ctx + " | " + str(carte.id), "obligatoire refusée car 6 cartes déjà posées (il faut en retirer une)")
			else:
				_info(ctx + " | " + str(carte.id), "obligatoire refusée tant que d'autres cartes sont posées")
			continue
		nb_blocages += 1
		_err(ctx + " | carte " + str(carte.id) + " | stats " + str(_instantane(panel.player)),
			"BLOCAGE : carte obligatoire impossible à poser même sans autre carte")
		return false
	return false


func _poser_optionnelles(ctx: String, panel, edt, strat: String) -> void:
	var liste: Array = []
	if strat == "aleatoire":
		for i in rng.randi_range(2, 8):
			liste.append("?")
	else:
		for entree in STRATEGIES[strat]:
			for i in int(entree[1]):
				liste.append(entree[0])
	for id in liste:
		var carte = _carte_dispo(panel, str(id))
		if carte != null:
			_poser(ctx, panel, edt, carte)


## Pose 1 à 4 cartes puis les retire. Dans l'ordre inverse, tout doit revenir EXACTEMENT comme avant.
## Dans le désordre, un petit écart est possible (plafond 0 / 10) : on le note sans le compter en erreur.
func _tester_annulation(ctx: String, panel, edt, ordre_inverse: bool) -> void:
	var avant: Array = _etat(panel, edt)
	var posees: Array = []
	var noms: Array = []
	for i in rng.randi_range(1, 4):
		var carte = _carte_dispo(panel, "?")
		if carte == null:
			break
		var p: Dictionary = _poser(ctx, panel, edt, carte)
		if not p.is_empty():
			posees.append(p)
			noms.append(str(carte.id))
	if ordre_inverse:
		posees.reverse()
	else:
		posees.shuffle()
	for p in posees:
		edt._retirer_carte_posee(p["jour"], p["entree"])
	var apres: Array = _etat(panel, edt)
	if apres != avant:
		var detail: String = ctx + " | cartes " + str(noms) + " | avant " + str(avant[0]) \
			+ " apres " + str(apres[0])
		if apres[1] != avant[1] or apres[2] != avant[2]:
			detail += " | compteurs/grille differents"
			_err(detail, "retirer des cartes ne remet pas les compteurs / la grille comme avant")
		else:
			_err(detail, "retirer des cartes ne remet pas exactement les caractéristiques d'avant")
		_retirer_tout(edt)


## Clics invalides : rien ne doit changer (ni stats, ni compteurs, ni grille)
func _tester_refus(ctx: String, panel, edt) -> void:
	for i in 12:
		var dispo: Array = panel.manager.get_available_cards()
		if dispo.is_empty():
			return
		var carte = dispo[rng.randi_range(0, dispo.size() - 1)]
		var jour: int = rng.randi_range(0, 4)
		var slot: int = rng.randi_range(0, 25)
		if edt._planifier(carte, jour, slot)["ok"]:
			continue
		var avant: Array = _etat(panel, edt)
		edt._poser_carte(carte, jour, slot)
		nb_clics_refuses += 1
		var apres: Array = _etat(panel, edt)
		if apres != avant:
			_err(ctx + " | " + str(carte.id) + " jour " + str(jour) + " slot " + str(slot)
				+ " | " + str(avant[0]) + " -> " + str(apres[0]),
				"un clic refusé a quand même modifié la partie")
			_retirer_tout(edt)
			return


func _jouer_semaine(ctx: String, panel, edt, strat: String, optionnelles_d_abord: bool) -> bool:
	var tirage: float = rng.randf()
	if tirage < 0.2:
		_tester_annulation(ctx, panel, edt, true)
	elif tirage < 0.3:
		_tester_annulation(ctx, panel, edt, false)
	if rng.randf() < 0.3:
		_tester_refus(ctx, panel, edt)
	if optionnelles_d_abord:
		_poser_optionnelles(ctx, panel, edt, strat)
		if not _poser_obligatoires(ctx, panel, edt):
			return false
	else:
		if not _poser_obligatoires(ctx, panel, edt):
			return false
		_poser_optionnelles(ctx, panel, edt, strat)
	if rng.randf() < 0.15:
		# retire une carte posée au hasard (sauf sieste), puis remet les obligatoires
		var retirables: Array = []
		for c in _cartes_posees(edt):
			if c["entree"]["action"].id != &"sieste":
				retirables.append(c)
		if not retirables.is_empty():
			var c: Dictionary = retirables[rng.randi_range(0, retirables.size() - 1)]
			edt._retirer_carte_posee(c["jour"], c["entree"])
	return _poser_obligatoires(ctx, panel, edt)


# ---------------------------------------------------------------------------
# Vérifications
# ---------------------------------------------------------------------------

func _verifier(ctx: String, panel, edt) -> void:
	var p = panel.player
	for stat in PlayerCls.STAT_IDS:
		var v: int = int(p.get(stat))
		if v < 0 or v > 10:
			_err(ctx + " | " + str(stat) + " = " + str(v), "caractéristique hors de 0..10")
	var comptes: Dictionary = {}
	for jour in 5:
		var cartes_jour: Array = []
		for e in edt._cours_du_jour(jour):
			if e["type"] != 1:
				continue
			cartes_jour.append(e)
			var id: String = str(e["action"].id)
			comptes[id] = int(comptes.get(id, 0)) + 1
			if e["debut"] < 0 or e["debut"] + e["duree"] > 26:
				_err(ctx + " | " + id, "carte posée en dehors de la grille")
		for i in cartes_jour.size():
			for k in range(i + 1, cartes_jour.size()):
				if edt._chevauche(cartes_jour[i], cartes_jour[k]):
					_err(ctx + " | jour " + str(jour), "deux cartes se chevauchent")
	for id in comptes:
		if id == "sieste":
			if int(comptes[id]) > 1:
				_info(ctx, "plusieurs siestes dans la semaine (seule la première applique ses effets)")
			continue
		var attendu: int = panel.manager.get_placed_count(StringName(id))
		if int(comptes[id]) != attendu:
			_err(ctx + " | " + id + " grille " + str(comptes[id]) + " manager " + str(attendu),
				"nombre de cartes de la grille différent du compteur du manager")
	if edt._nb_cartes_posees() > 6:
		_err(ctx, "plus de 6 cartes dans la semaine")
	# Les buffs / débuffs affichés doivent correspondre aux caractéristiques
	var temoin = p.copy()
	temoin.refresh_effects()
	var b1: Array = temoin.buffs.duplicate()
	var b2: Array = p.buffs.duplicate()
	var d1: Array = temoin.debuffs.duplicate()
	var d2: Array = p.debuffs.duplicate()
	b1.sort()
	b2.sort()
	d1.sort()
	d2.sort()
	if b1 != b2 or d1 != d2:
		_info(ctx + " | " + str(b2) + str(d2) + " attendu " + str(b1) + str(d1),
			"buffs/débuffs pas à jour avec les caractéristiques (recalculés seulement chaque semaine)")


func _verifier_obligatoires(ctx: String, panel, semaine: int) -> void:
	var profil: String = ""
	if panel.player.role != null:
		profil = str(panel.player.role.id)
	var attendu: Array[String] = ["courses_semaine"]
	if semaine == 1:
		attendu.append("inscription")
		attendu.append("logement")
	if semaine >= 2 and profil == "etudiant_etranger":
		attendu.append("prefecture")
	var presentes: Array[String] = []
	for c in panel.manager.get_pending_mandatory_cards():
		presentes.append(str(c.id))
	for id in attendu:
		if not presentes.has(id):
			_err(ctx + " | semaine " + str(semaine) + " | " + id, "carte obligatoire attendue absente")
	for id in presentes:
		if attendu.has(id):
			continue
		if semaine == 1 or (id != "job_weekday" and id != "rediger_cv"):
			_err(ctx + " | semaine " + str(semaine) + " | " + id, "carte obligatoire inattendue")
	if semaine > 1:
		var job_attendu: bool = panel.player.money <= 0
		if presentes.has("job_weekday") != job_attendu:
			_err(ctx + " | semaine " + str(semaine) + " | argent " + str(panel.player.money),
				"le job est obligatoire alors qu'il reste de l'argent (ou l'inverse)")
		if panel._cartes_cheres_actives == job_attendu:
			_err(ctx + " | semaine " + str(semaine) + " | argent " + str(panel.player.money),
				"repas/sorties bloqués alors qu'il reste de l'argent (ou l'inverse)")


func _fin_attendue(sante: int, intelligence: int) -> String:
	if sante <= 0:
		return "Abandon pour santé mentale"
	if intelligence < GameResultCls.SEUIL_REUSSITE:
		return "Échec académique"
	if sante >= GameResultCls.SEUIL_SEREIN:
		return "Diplômé serein"
	return "Diplômé épuisé"


func _verifier_ecran_fin(ctx: String, ecran: Node, resultat: Dictionary) -> void:
	var titre: Label = ecran.get_node("%Titre")
	var bilan: Label = ecran.get_node("%Bilan")
	var score: Label = ecran.get_node("%ValeurScore")
	var argent: Label = ecran.get_node("%ValeurArgent")
	if titre.text != str(resultat["fin"]).to_upper():
		_err(ctx + " | affiche " + titre.text, "le titre de l'écran de fin ne correspond pas à la fin obtenue")
	if bilan.text.strip_edges() == "":
		_err(ctx, "bilan pédagogique vide")
	if score.text != str(int(resultat["score"])):
		_err(ctx, "le score affiché ne correspond pas au score calculé")
	if argent.text != "%d €" % int(resultat["argent"]):
		_err(ctx + " | " + argent.text, "l'argent affiché ne correspond pas à l'argent du joueur")


# ---------------------------------------------------------------------------
# Une partie complète
# ---------------------------------------------------------------------------

func _jouer_partie(num: int, role, strat: String) -> void:
	var ctx: String = "partie %d [%s | %s]" % [num + 1, role.id, strat]
	var joueur = _creer_perso(role)
	if joueur == null:
		_err(ctx, "création du personnage impossible")
		return
	if ResourceSaver.save(joueur, PLAYER_PATH) != OK:
		_err(ctx, "sauvegarde du personnage impossible")
		return

	var scene: Node = (load(SCENE_EDT) as PackedScene).instantiate()
	root.add_child(scene)
	current_scene = scene
	await process_frame
	await process_frame
	var panel = scene.get_node("%Panel")
	var edt = scene.get_node("%Grille")
	var final = panel.player

	if final.role == null or final.role.id != role.id:
		_err(ctx, "le jeu n'a pas chargé le bon personnage")
	for stat in PlayerCls.STAT_IDS:
		if int(final.get(stat)) != int(joueur.get(stat)):
			_err(ctx + " | " + str(stat), "le personnage chargé n'a pas les stats choisies")
	if final.money != joueur.money:
		_err(ctx, "le personnage chargé n'a pas l'argent de départ")
	if edt._nb_cartes_posees() != 0 or panel.manager.get_current_week() != 1:
		_err(ctx, "la partie ne repart pas de zéro (grille ou semaine)")

	var semaine_abandon: int = 0
	if rng.randf() < 0.04:
		semaine_abandon = rng.randi_range(1, 5)
	var optionnelles_d_abord: bool = rng.randf() < 0.3
	var abandon: bool = false
	var fini: bool = false
	var garde: int = 0
	while not panel.partie_terminee() and garde < 8:
		garde += 1
		var semaine: int = panel.manager.get_current_week()
		nb_semaines += 1
		_cumuler_semaine(str(role.id), semaine, panel.player)
		_verifier_obligatoires(ctx, panel, semaine)
		if semaine == semaine_abandon:
			abandon = true
			panel._on_abandon_confirme()
			fini = true
			break
		if not _jouer_semaine(ctx, panel, edt, strat, optionnelles_d_abord):
			abandon = true
			panel._on_abandon_confirme()
			fini = true
			break
		_verifier(ctx, panel, edt)
		if not panel.manager.can_advance_week():
			_err(ctx, "obligatoires placées mais la semaine ne peut pas être validée")
			abandon = true
			panel._on_abandon_confirme()
			fini = true
			break
		var argent_avant: int = panel.player.money
		panel._on_valider_semaine()
		fini = panel.partie_terminee()
		if fini:
			break
		await process_frame
		_verifier(ctx, panel, edt)
		if panel.manager.get_current_week() != semaine + 1:
			_err(ctx, "la semaine n'avance pas après la validation")
			abandon = true
			panel._on_abandon_confirme()
			fini = true
			break
		if edt.semaine_active != semaine:
			_err(ctx, "la grille n'a pas changé de semaine")
		if _cartes_posees(edt).size() != 0:
			_err(ctx, "des cartes restent dans la grille de la nouvelle semaine")
		if panel.player.money != argent_avant - panel.LOYER:
			_err(ctx + " | avant " + str(argent_avant) + " apres " + str(panel.player.money),
				"le loyer n'est pas prélevé comme prévu")

	if not fini and not panel.partie_terminee():
		_err(ctx, "la partie ne se termine pas en 8 semaines")
		panel._on_abandon_confirme()

	# Boutons pressés plusieurs fois après la fin : rien ne doit changer ni planter
	var apres_fin: Dictionary = GameResultCls.dernier_resultat.duplicate()
	panel._on_valider_semaine()
	panel._on_abandon_confirme()
	if GameResultCls.dernier_resultat != apres_fin:
		_err(ctx, "valider / abandonner une 2e fois après la fin modifie le résultat")

	# Écran de fin
	for i in 4:
		await process_frame
	var resultat: Dictionary = GameResultCls.dernier_resultat.duplicate()
	var ecran: Node = current_scene
	if resultat.is_empty():
		_err(ctx, "aucun résultat de partie")
	else:
		var fin: String = str(resultat["fin"])
		var attendue: String = "Abandon volontaire"
		if not abandon:
			attendue = _fin_attendue(final.mental_health, final.intelligence)
		if fin != attendue:
			_err(ctx + " | obtenu " + fin + " attendu " + attendue,
				"fin de partie différente de celle attendue")
		if int(resultat["score"]) != GameResultCls.calculer_score(final):
			_err(ctx, "le score ne correspond pas aux caractéristiques finales")
		_compter(str(role.id), strat, fin, int(resultat["score"]))
		_cumuler_fin(str(role.id), fin, final)
		if ecran == null or ecran.scene_file_path != SCENE_FIN:
			_err(ctx, "l'écran de fin ne s'affiche pas")
		else:
			_verifier_ecran_fin(ctx, ecran, resultat)
			if num % 10 == 0:
				ecran._on_rejouer()
				for i in 3:
					await process_frame
				ecran = current_scene
				if ecran == null or ecran.scene_file_path != SCENE_MENU:
					_err(ctx, "Rejouer ne ramène pas au menu principal")
	if ecran != null and is_instance_valid(ecran):
		ecran.queue_free()
	await process_frame
	if is_instance_valid(scene) and scene.is_inside_tree():
		scene.queue_free()
		await process_frame


func _cumuler_fin(profil: String, fin: String, joueur) -> void:
	var cle: String = profil + " -> " + fin
	if not stats_fin.has(cle):
		stats_fin[cle] = [0, 0, 0, 0, 0, 0, 0]
	var e: Array = stats_fin[cle]
	e[0] += 1
	e[1] += joueur.mental_health
	e[2] += joueur.intelligence
	e[3] += joueur.endurance
	e[4] += joueur.discipline
	e[5] += joueur.motivation
	e[6] += joueur.money


func _cumuler_semaine(profil: String, semaine: int, joueur) -> void:
	var cle: String = "%s | début semaine %d" % [profil, semaine]
	if not trajectoire.has(cle):
		trajectoire[cle] = [0, 0, 0, 0, 0]
	var e: Array = trajectoire[cle]
	e[0] += 1
	e[1] += joueur.mental_health
	e[2] += joueur.intelligence
	e[3] += joueur.discipline
	e[4] += joueur.money


func _compter(profil: String, strat: String, fin: String, score: int) -> void:
	for cle in [[bilan_profil, profil], [bilan_strategie, strat]]:
		var table: Dictionary = cle[0]
		var nom: String = cle[1]
		if not table.has(nom):
			table[nom] = {}
		table[nom][fin] = int(table[nom].get(fin, 0)) + 1
	if not scores.has(strat):
		scores[strat] = []
	scores[strat].append(score)


# ---------------------------------------------------------------------------
# Création du personnage (vraie scène)
# ---------------------------------------------------------------------------

func _tester_creation() -> void:
	var ps: PackedScene = load(SCENE_CREATION)
	for idx in 3:
		var ecran: Node = ps.instantiate()
		root.add_child(ecran)
		current_scene = ecran
		await process_frame
		var role = ecran.roles[idx]
		var ctx: String = "création [%s]" % role.id
		ecran._on_role_selected(idx + 1)
		await process_frame
		for i in 60:
			var stat: StringName = PlayerCls.STAT_IDS[rng.randi_range(0, PlayerCls.STAT_IDS.size() - 1)]
			ecran._on_change_requested(stat, 1)
		if ecran.draft.get_available_points() != 0:
			_err(ctx, "des points restent après avoir tout dépensé")
		ecran._on_confirm_pressed()
		for i in 4:
			await process_frame
		var charge = ResourceLoader.load(PLAYER_PATH, "", ResourceLoader.CACHE_MODE_IGNORE)
		if charge == null:
			_err(ctx, "le personnage n'est pas sauvegardé")
		else:
			var somme: int = charge.mental_health + charge.intelligence + charge.endurance \
				+ charge.discipline + charge.motivation
			var base: int = role.base_mental_health + role.base_intelligence + role.base_endurance \
				+ role.base_discipline + role.base_motivation
			if somme != base + role.starting_points:
				_err(ctx + " | somme " + str(somme) + " base " + str(base),
					"le total des caractéristiques ne correspond pas aux points dépensés")
			if charge.money != role.base_money:
				_err(ctx, "l'argent de départ est modifié")
			if charge.role == null or charge.role.id != role.id:
				_err(ctx, "le rôle sauvegardé n'est pas celui choisi")
		if current_scene == null or current_scene.scene_file_path != SCENE_EDT:
			_err(ctx, "après la création, l'emploi du temps ne s'ouvre pas")
		if current_scene != null and is_instance_valid(current_scene):
			current_scene.queue_free()
		await process_frame


# ---------------------------------------------------------------------------
# Rapport
# ---------------------------------------------------------------------------

func _tableau(titre: String, table: Dictionary) -> String:
	var s: String = "\n--- %s ---\n" % titre
	for nom in table:
		var ligne: Array = []
		for fin in table[nom]:
			ligne.append("%s : %d" % [fin, table[nom][fin]])
		s += "%s -> %s\n" % [nom, " | ".join(ligne)]
	return s


func _rapport() -> void:
	var s: String = "\n==================== RAPPORT DE SIMULATION ====================\n"
	s += "Parties jouees : %d | semaines jouees : %d | cartes posees : %d | clics refuses testes : %d\n" \
		% [nb_parties, nb_semaines, nb_cartes_posees_total, nb_clics_refuses]
	s += "Blocages (carte obligatoire impossible a poser) : %d\n" % nb_blocages
	s += _tableau("Fins par profil", bilan_profil)
	s += _tableau("Fins par strategie", bilan_strategie)
	s += "\n--- Caracteristiques finales moyennes : sante / intel / endurance / discipline / motivation / argent ---\n"
	for cle in stats_fin:
		var e: Array = stats_fin[cle]
		var n: float = float(e[0])
		s += "%s (%d parties) : %.1f / %.1f / %.1f / %.1f / %.1f / %.0f\n" % [cle, e[0], e[1] / n, e[2] / n, e[3] / n, e[4] / n, e[5] / n, e[6] / n]
	s += "\n--- Debut de chaque semaine, moyenne : sante / intel / discipline / argent ---\n"
	var cles: Array = trajectoire.keys()
	cles.sort()
	for cle in cles:
		var e: Array = trajectoire[cle]
		var n: float = float(e[0])
		s += "%s (%d) : %.1f / %.1f / %.1f / %.0f\n" % [cle, e[0], e[1] / n, e[2] / n, e[3] / n, e[4] / n]
	s += "\n--- Score moyen par strategie ---\n"
	for strat in scores:
		var total: int = 0
		for v in scores[strat]:
			total += int(v)
		s += "%s : %d\n" % [strat, floori(float(total) / maxi(scores[strat].size(), 1))]
	s += "\n--- Remarques (pas forcement des bugs) ---\n"
	if infos.is_empty():
		s += "aucune\n"
	for titre in infos:
		s += "[x%d] %s\n      exemple : %s\n" % [infos[titre], titre, infos_ex[titre]]
	s += "\n--- PROBLEMES TROUVES ---\n"
	if erreurs.is_empty():
		s += "AUCUN\n"
	for titre in erreurs:
		s += "[x%d] %s\n      exemple : %s\n" % [erreurs[titre], titre, exemples[titre]]
	s += "===============================================================\n"
	print(s)
	var f := FileAccess.open(RAPPORT, FileAccess.WRITE)
	if f != null:
		f.store_string(s)
		f.close()
