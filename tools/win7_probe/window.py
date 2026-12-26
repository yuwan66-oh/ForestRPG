"""Black-box tests for the Windows release. Only address the window of the unpacked child EXE."""
from pathlib import Path
import time,ctypes,os,subprocess,json,re
from .client import Windows as gui, Keys as wc, capture
api=proc=gui
from PIL import Image
import numpy as np

from check_pack_seven import EXE, BASE, WORK, digest
E=BASE/'native'
QA=WORK/'native_profiles'
user=ctypes.windll.user32
try:
    user.SetThreadDpiAwarenessContext.argtypes=[ctypes.c_void_p]
    user.SetThreadDpiAwarenessContext.restype=ctypes.c_void_p
    user.SetThreadDpiAwarenessContext(ctypes.c_void_p(-4))
except Exception:pass
KEYS={'up':wc.VK_UP,'down':wc.VK_DOWN,'left':wc.VK_LEFT,'right':wc.VK_RIGHT,'enter':wc.VK_RETURN,
      'esc':wc.VK_ESCAPE,'tab':wc.VK_TAB,'space':wc.VK_SPACE,'back':wc.VK_BACK}
def windows(pid):
    found=[]
    def find(hwnd,_):
        if gui.IsWindowVisible(hwnd) and proc.GetWindowThreadProcessId(hwnd)[1]==pid:
            x,y,w,h=gui.GetClientRect(hwnd)
            found.append((hwnd,gui.GetWindowText(hwnd),gui.GetClassName(hwnd),w,h))
    gui.EnumWindows(find,0)
    return sorted(found,key=lambda r:r[3]*r[4],reverse=True)
class Window:
    def __init__(self,folder,exe=EXE,flags=None,bare=False,home=QA):
        assert EXE.resolve()==Path(exe).resolve()
        assert digest(EXE)==json.loads((BASE/'package.json').read_text('utf8'))['sha256']
        assert home.resolve().is_relative_to(QA.resolve())
        self.out=E/folder
        self.out.mkdir(parents=True,exist_ok=True)
        self.events=[]
        self.exe=Path(exe).resolve()
        self.path=home
        home.mkdir(exist_ok=True,parents=True)
        env=os.environ.copy()
        env['APPDATA']=str(home)
        env['LOCALAPPDATA']=str(home/'Local')
        (home/'Local').mkdir(exist_ok=True)
        # Keep Godot, Python, Blender, FFmpeg and the developer workspace off the game's PATH.
        env["PATH"]=str(Path(env["SYSTEMROOT"])/"System32")+";"+env["SYSTEMROOT"]
        self.file=(self.out/'process.log').open('wb')
        args=[str(self.exe)]
        if not bare:
            args+=['--position','95,70','--log-file',str(self.out/'game.log')]
        args+=flags or []
        self.args=args
        self.begin=time.perf_counter()
        self.screen=None
        self.p=subprocess.Popen(args,cwd=self.exe.parent,env=env,stdin=subprocess.DEVNULL,
                 stdout=self.file,stderr=subprocess.STDOUT,creationflags=subprocess.CREATE_NO_WINDOW)
        self.h=None
        self.info('start',self.p.pid,str(self.exe),args[1:])
        try:
            for i in range(330):
                found=windows(self.p.pid)
                if found and found[0][3]>600:
                    self.h=found[0][0]
                    self.info('window',found[0]);break
                if self.p.poll() is not None:raise RuntimeError('Game closed during boot',self.p.returncode)
                time.sleep(.1)
            if not self.h:raise RuntimeError('No game window')
            self.width,self.height=gui.GetClientRect(self.h)[2:]
        except BaseException:
            self.close(False)
            raise
    def now(self):return round(time.perf_counter()-self.begin,4)
    def info(self,*parts):
        self.events.append([self.now(),*parts])
        print(self.events[-1],flush=True)
    def surface(self):
        if not self.h or self.p.poll() is not None or proc.GetWindowThreadProcessId(self.h)[1]!=self.p.pid:raise RuntimeError('Game window closed')
        if user.IsIconic(self.h):
            self.info('QA window minimized, restoring without activation')
            user.ShowWindowAsync(self.h,4)
            for _ in range(30):
                time.sleep(.075)
                if not user.IsIconic(self.h) and min(gui.GetClientRect(self.h)[2:])>0:break
        size=gui.GetClientRect(self.h)[2:]
        if min(size)<=0:raise RuntimeError('no drawable surface',size)
    def message(self,msg,w,l):
        if msg!=wc.WM_CLOSE:self.surface()
        elif not self.h or self.p.poll() is not None or proc.GetWindowThreadProcessId(self.h)[1]!=self.p.pid:raise RuntimeError('Game window closed')
        gui.PostMessage(self.h,msg,w,l)
    def send(self,key,down=True):
        v=KEYS[key] if key in KEYS else ord(key.upper())
        scan=api.MapVirtualKey(v,0)
        extra=(1<<24) if key in ('up','down','left','right') else 0
        code=1|(scan<<16)|extra|(0 if down else 0xc0000000)
        self.message(wc.WM_KEYDOWN if down else wc.WM_KEYUP,v,ctypes.c_int(code).value)
        self.events.append([self.now(),'down' if down else 'up',key])
    def key(self,key,hold=.062,delay=.16):
        self.send(key)
        time.sleep(hold)
        self.send(key,False)
        time.sleep(delay)
    def click(self,x,y,delay=.25):
        self.info('click',x,y)
        xy=api.MAKELONG(int(x),int(y))
        self.message(wc.WM_MOUSEMOVE,0,xy)
        time.sleep(.052)
        self.message(wc.WM_LBUTTONDOWN,1,xy)
        time.sleep(.05)
        self.message(wc.WM_LBUTTONUP,0,xy)
        time.sleep(delay)
    def frame(self):
        if not self.h or self.p.poll() is not None or proc.GetWindowThreadProcessId(self.h)[1]!=self.p.pid:raise RuntimeError('Game window closed')
        for attempt in range(4):
            self.surface()
            try:return capture(self.h)
            except (RuntimeError,OSError) as ex:
                self.info('surface unavailable',str(ex))
                if attempt==3:raise
                time.sleep(.12)
    def ready(self):
        for i in range(160):
            im=self.frame()
            if np.asarray(im)[::8,::8,:].std()>31:
                self.info("loaded",gui.GetWindowText(self.h),im.size)
                time.sleep(.74)
                return
            time.sleep(.15)
        raise RuntimeError('No live scene appeared')
    def shot(self,name,img=None):
        if img is None:img=self.frame()
        img.save(self.out/(name+'.png'),compress_level=3)
        a=np.array(img)[::5,::5]
        self.info('capture',name,list(img.size),round(float(a.mean()),1),round(float(a.std()),1))
        return img
    def close(self,check=True):
        if self.p.poll() is None and self.h:self.message(wc.WM_CLOSE,0,0)
        try:code=self.p.wait(timeout=13)
        except subprocess.TimeoutExpired:
            self.p.terminate()
            code=self.p.wait(timeout=8)
        self.file.close()
        self.info("close",code)
        (self.out/'actions.json').write_text(json.dumps(self.events,ensure_ascii=False,indent=1),encoding='utf8')
        self.h=None
        if check:
            assert code==0,code
            for f in self.out.glob('*.log'):
                issues=[l for l in f.read_text('utf-8',errors='replace').splitlines() if re.search(r'WARNING:|ERROR:|SCRIPT ERROR|leaked at exit',l)]
                assert not issues,(str(f),issues[:5])
    def __enter__(self):return self
    def __exit__(self,t,*args):self.close(not t)
