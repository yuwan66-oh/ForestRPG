extends "res://checks/rgb.gd"
## Keep full audio and frame timing, but pipe only selected intervals to the
## lossless RGB encoder. Intervals include edit handles for review.
var intervals=[]
var index=0
var kept=0
func begin(window:Window,location:String):
    intervals=JSON.parse_string(FileAccess.get_file_as_string(location+"intervals.json"))
    super(window,location)

func capture():
    while index<intervals.size() and frame_count>=intervals[index][1]:index+=1
    if index>=intervals.size() or frame_count<intervals[index][0]:
        frame_count+=1
        return
    kept+=1
    super()

func close():
    print("Retained RGB ",kept," of ",frame_count)
    super()
