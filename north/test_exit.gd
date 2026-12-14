extends SceneTree
func _initialize():run.call_deferred()
func run():
 var game=load("res://World.tscn").instantiate()
 root.add_child(game)
 await process_frame
 await process_frame
 game.go("")
 game.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
 assert(game.page=="hub" and game.audio.music.stream_paused)
 game.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
 assert(not game.audio.music.stream_paused)
 game.go("title")
 game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
 assert(game.quitting)
 print("PASS pause, resume and Android back")
