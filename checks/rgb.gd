extends RefCounted
## Optional production capture. Movie Maker still controls time and writes
## the reference soundtrack. A parallel lossless RGB tap avoids subsampling
## the pixel art until the final H.264 encode.
var child={}
var root
var frame_count=0
var stage:=""
var pending_error=false

func begin(window:Window,location:String):
    root=window
    stage=ProjectSettings.globalize_path(location)
    DirAccess.make_dir_recursive_absolute(stage)
    var opts=PackedStringArray(["-hide_banner","-nostdin","-v","error","-y","-f","rawvideo","-pix_fmt","rgb24",
        "-video_size","1280x720","-framerate","60","-i","pipe:0","-an","-c:v","libx264rgb","-crf","0",
        "-preset","veryfast","-g","60","-threads","4",stage.path_join("master.mkv")])
    child=OS.execute_with_pipe("ffmpeg.exe",opts,true)
    if child.is_empty():
        push_error("Lossless capture needs ffmpeg.exe on PATH")
        return
    RenderingServer.frame_post_draw.connect(capture)

func capture():
    if pending_error or child.is_empty():return
    var img=root.get_texture().get_image()
    if img.get_format()!=Image.FORMAT_RGB8:img.convert(Image.FORMAT_RGB8)
    if img.get_size()!=Vector2i(1280,720) or not OS.is_process_running(child.pid):
        push_error("RGB capture lost at frame %d"%frame_count)
        pending_error=true
        return
    child.stdio.store_buffer(img.get_data())
    frame_count+=1

func close():
    if child.is_empty():return
    RenderingServer.frame_post_draw.disconnect(capture)
    child.stdio.close()
    print("RGB frames ",frame_count," saved to ",stage)
    child.clear()
