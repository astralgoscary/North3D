extends AudioStreamPlayer
var clips=[]
func _ready():
 for pitch in [450,150,90,700]:
  var wav=AudioStreamWAV.new()
  wav.format=AudioStreamWAV.FORMAT_8_BITS
  wav.mix_rate=16000
  var data=PackedByteArray()
  for j in 2400:
   var u=float(j)/2400
   data.append(int(45*sin(pitch*TAU*.15*u*(1-u*.38))*(1-u)*(1-u))&255)
  wav.data=data
  clips.append(wav)
func tone(i):
 if not clips.size():return
 stream=clips[i]
 play()
