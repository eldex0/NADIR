extends Node
var bank={}
var slots=[]
var theme=AudioStreamPlayer.new()
var index=0
var battle=false
var muted=false
var gain={"pulse":-9,"burst":-7,"enemy":-16,"warn":-17,"hit":-11,"kill":-10,"tick":-9,"hurt":-9,"jump":-15,"dash":-11,"swap":-13,"reload":-11}
func _ready():
	for key in ["pulse","burst","enemy","warn","hurt","kill","hit","dash","jump","reload","swap","click","tick","wave","win","dead","rush","drift"]:
		bank[key]=load("res://audio/"+key+".wav")
	for i in 20:
		var s=AudioStreamPlayer.new()
		slots.append(s)
		add_child(s)
	add_child(theme)
	theme.finished.connect(func():theme.play())
func level(volume,music,silent):
	muted=silent
	AudioServer.set_bus_volume_db(0,linear_to_db(maxf(.00001,volume*.01)))
	theme.volume_db=linear_to_db(maxf(.00001,music*.01))-4.
	AudioServer.set_bus_mute(0,silent or volume==0)
func action(on):
	if muted and DisplayServer.get_name()=="headless":return
	if battle==on and theme.playing:return
	battle=on
	theme.stream=bank["rush" if on else "drift"]
	theme.play()
func play(key,extra=0.):
	if muted and DisplayServer.get_name()=="headless":return
	var s=slots[index]
	index=(index+1)%slots.size()
	s.stream=bank[key]
	s.volume_db=gain.get(key,-8)+extra
	s.pitch_scale=randf_range(.966,1.034)
	s.play()
func silence():
	theme.stop()
	for s in slots:s.stop()
