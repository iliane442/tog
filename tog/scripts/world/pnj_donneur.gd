extends "res://scripts/pnj.gd"

@export var apparence := "humain_pirate"

@onready var etiquette: Label = $Nom
@onready var marqueur: Label = $MarqueurQuete

func _ready() -> void:
	super._ready()
	sprite.texture = Personnage.portrait_visuel(apparence)
	etiquette.text = nom_affiche
	QuestManager.quete_acceptee.connect(_actualiser_marqueur.unbind(1))
	QuestManager.quete_etape_changee.connect(_actualiser_marqueur.unbind(2))
	QuestManager.quete_abandonnee.connect(_actualiser_marqueur.unbind(1))
	QuestManager.quete_terminee.connect(_actualiser_marqueur.unbind(1))
	_actualiser_marqueur()

func _actualiser_marqueur() -> void:
	var a_rendre := not quete_a_valider().is_empty()
	marqueur.visible = a_rendre or not quest_suivante().is_empty()
	marqueur.text = "?" if a_rendre else "!"
	marqueur.add_theme_color_override("font_color", Color("#a9df88") if a_rendre else Color("#ffda7c"))
