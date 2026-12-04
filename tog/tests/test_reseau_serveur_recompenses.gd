# test_reseau_serveur_recompenses.gd — serveur du test des récompenses
# de combat de groupe. Les sessions et le groupe de joueurs sont
# injectés ici (en jeu réel, ils viennent de l'authentification et du
# flux d'invitations) ; tout le relais des rencontres vaincues est le
# code réel de reseau.gd.
extends Node

const PORT := 45917

var _pairs: Array = []

func _ready() -> void:
	var peer := ENetMultiplayerPeer.new()
	if peer.create_server(PORT, 8) != OK:
		print("ECHEC : impossible d'ouvrir le port %d" % PORT)
		get_tree().quit(1)
		return
	multiplayer.multiplayer_peer = peer
	Reseau.mode = Reseau.Mode.SERVEUR
	multiplayer.peer_connected.connect(_sur_pair_connecte)
	multiplayer.peer_disconnected.connect(_sur_pair_deconnecte)
	print("SERVEUR PRET port=%d" % PORT)
	await get_tree().create_timer(25.0).timeout
	print("SERVEUR FIN (delai)")
	get_tree().quit(0)

func _sur_pair_connecte(pair: int) -> void:
	Reseau._sessions[pair] = {
		"scene": "carte_test",
		"nom_personnage": "Test%d" % pair,
		"pseudo": "Test%d" % pair,
		"position": Vector2(0.0, 0.0),
		"annonce": false,
	}
	_pairs.append(pair)
	print("SERVEUR SESSION pair=%d" % pair)
	if _pairs.size() == 2:
		var chef := int(_pairs[0])
		var membres := {}
		for pair_id in _pairs:
			membres[pair_id] = true
		Reseau._groupes = {chef: membres}
		print("SERVEUR GROUPE chef=%d membres=%s" % [chef, str(membres.keys())])

func _sur_pair_deconnecte(pair: int) -> void:
	print("SERVEUR DEPART pair=%d" % pair)
	_pairs.erase(pair)
	if _pairs.is_empty():
		print("SERVEUR FIN (pairs partis)")
		get_tree().quit(0)
