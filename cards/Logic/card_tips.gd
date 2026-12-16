class_name CardTips
extends RefCounted

## Phrases pédagogiques affichées au survol d'une carte (clé = id de la carte)
const TIPS: Dictionary = {
	&"reviser": "Réviser fait progresser l'intelligence et la discipline, mais fatigue : trop de révisions épuisent le moral. Il en faut au moins 2 par semaine, sinon tu oublies une partie du cours.",
	&"sport": "Le sport protège la santé mentale et développe l'endurance, au prix d'un peu de temps.",
	&"amis": "Voir ses amis soulage le moral, mais ça coûte de l'argent et du temps d'étude.",
	&"repas": "Bien manger aide le moral et la motivation, mais cuisiner coûte du temps et un peu d'argent.",
	&"menage": "Un logement rangé fait du bien au moral, mais ça prend du temps qu'on ne passe pas à étudier.",
	&"nuit_blanche": "Travailler la nuit rapporte de l'intelligence et de la motivation à court terme, mais le lendemain matin est perdu.",
	&"job": "Travailler apporte de l'argent, mais fatigue et prend du temps d'étude.",
	&"job_weekday": "Travailler apporte de l'argent, mais fatigue et prend du temps d'étude.",
	&"job_weekend": "Travailler le week-end apporte de l'argent, mais coûte du repos et du moral.",
	&"inscription": "Les démarches d'inscription sont obligatoires et stressantes en début d'année.",
	&"logement": "Trouver un logement est une lourde charge, surtout au début des études.",
	&"prefecture": "Les étudiants étrangers doivent faire des démarches à la préfecture : c'est long et ça pèse sur le moral.",
	&"sieste": "Après une nuit blanche, tu sèches les cours du lendemain matin."
}

static func pour(id: StringName) -> String:
	return TIPS.get(id, "")
