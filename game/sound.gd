extends Node
var bank={}
var slots=[]
var theme=AudioStreamPlayer.new()
var index=0
var battle=false
var muted=false
var last_cue={}
var soft_muted=false
var gain={"pulse":-9,"burst":-7,"enemy":-16,"warn":-17,"hit":-11,"kill":-10,"tick":-9,"hurt":-9,"jump":-15,"dash":-11,"swap":-13,"reload":-11}
func synth(key,freq,duration,noise_mix,ending):
	var stream=AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=22050
	var frames=roundi(duration*stream.mix_rate)
	var data=PackedByteArray()
	data.resize(frames*2)
	var rng=RandomNumberGenerator.new()
	rng.seed=83
	var phase=0.
	var filtered=0.
	for i in frames:
		var t=float(i)/frames
		phase+=TAU*lerpf(freq,ending,t)/stream.mix_rate
		filtered=filtered*.72+.28*rng.randf_range(-1.,1.)
		var envelope=clampf(i/82.,0.,1.)*pow(1.-t,3.)
		var sample=lerpf((sin(phase)+sin(phase*1.498)*.31)*.6,filtered,noise_mix)
		data.encode_s16(i*2,roundi(28000.*envelope*sample))
	stream.data=data
	bank[key]=stream
func _ready():
	synth("foot",108.,.14,.67,45.)
	synth("land",135.,.29,.58,38.)
	synth("lift",164.,.6,.19,945.)
	synth("fragment",658.,.93,.035,1318.)
	synth("aid",442.,.55,.085,882.)
	synth("connect",523.,.38,.025,782.)
	synth("critical",112.,.34,.04,52.)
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
	theme.stream_paused=music==0
	AudioServer.set_bus_mute(0,silent or volume==0)
func action(on):
	if muted and DisplayServer.get_name()=="headless":return
	if battle==on and theme.playing:return
	battle=on
	theme.stream=bank["rush" if on else "drift"]
	theme.play()
func play(key,extra=0.):
	if muted or soft_muted:return
	if key in ["warn","enemy","hurt","tick","hit"]:
		var now=Time.get_ticks_msec()
		if now-int(last_cue.get(key,-1000))<(100 if key in ["warn","hurt"] else 34):return
		last_cue[key]=now
	var s=slots[index]
	index=(index+1)%slots.size()
	s.stream=bank[key]
	s.volume_db=gain.get(key,-8)+extra
	s.pitch_scale=randf_range(.966,1.034)
	s.play()
func focus(active):
	soft_muted=not active
	theme.stream_paused=not active
	if not active:
		for s in slots:s.stop()
func silence():
	theme.stop()
	for s in slots:s.stop()
