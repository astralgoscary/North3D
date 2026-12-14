extends Node
var music=AudioStreamPlayer.new()
var feet=AudioStreamPlayer.new()
var step_time=0.0
var enabled=false
func _ready():
 add_child(music)
 add_child(feet)
 var tune=AudioStreamWAV.new()
 tune.mix_rate=16000
 tune.format=AudioStreamWAV.FORMAT_16_BITS
 var data=PackedByteArray()
 var beat=9600
 var notes=[0,7,14,15,7,12,3,7,-4,3,10,12,3,7,10,3,-9,-2,5,7,10,5,-2,7,-2,5,12,14,10,7,5,2]
 var bass=[0,-4,-9,-2]
 data.resize(beat*32*2)
 for j in 32:
  var w=TAU*220*pow(2,notes[j]/12.0)
  var low=TAU*110*pow(2,bass[j/8]/12.0)
  for i in beat:
   var t=i/16000.0
   var measure=(i+beat*(j%8))/16000.0
   var hit=(sin(w*t)+.31*sin(2*w*t)+.13*sin(w*3.02*t))*exp(-5.2*t)*min(1,t*42)*min(1,(.6-t)*30)
   var pad=(sin(low*measure)+.48*sin(1.499*low*measure))*sin(PI*measure/4.8)
   data.encode_s16(2*(beat*j+i),int(5100*hit+3800*pad))
 tune.data=data
 tune.loop_mode=AudioStreamWAV.LOOP_FORWARD
 tune.loop_end=beat*32
 music.stream=tune
 music.volume_db=-9
 var step=AudioStreamWAV.new()
 step.mix_rate=16000
 step.format=AudioStreamWAV.FORMAT_16_BITS
 var noise=PackedByteArray()
 noise.resize(3200)
 var rng=RandomNumberGenerator.new()
 rng.seed=71
 var lowpass=0.0
 for i in 1600:
  lowpass=lerpf(lowpass,rng.randf_range(-1,1),.33)
  noise.encode_s16(i*2,int(6500*(lowpass+sin(i*.034)*.38)*exp(-i*.003)))
 step.data=noise
 feet.stream=step
func tick(g,dt):
 if enabled!=g.run.s.sound:
  enabled=g.run.s.sound
  if enabled:music.play()
  else:music.stop()
 music.volume_db=move_toward(music.volume_db,-8 if g.page=="title" else -21,dt*14)
 step_time-=dt
 if enabled and g.axis.length()>.2 and step_time<0:
  step_time=.225
  feet.pitch_scale=1+sin(g.clock*13)*.12
  feet.play()
