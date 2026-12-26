import ctypes as c
import ctypes.wintypes as w
from PIL import Image
user=c.WinDLL("user32",use_last_error=True)
gdi=c.WinDLL("gdi32",use_last_error=True)
def sig(d,k,ret,*args):
    f=getattr(d,k);f.restype=ret;f.argtypes=args
    return f
HANDLE=w.HANDLE
class Rect(c.Structure):
    _fields_=[('left',w.LONG),('top',w.LONG),('right',w.LONG),('bottom',w.LONG)]
class Bitmap(c.Structure):
    _fields_=[('size',w.DWORD),('width',w.LONG),('height',w.LONG),('planes',w.WORD),('bpp',w.WORD),
    ('compression',w.DWORD),('bytes',w.DWORD),('x',w.LONG),('y',w.LONG),('used',w.DWORD),('important',w.DWORD)]
class Keys:
    VK_UP=38;VK_DOWN=40;VK_LEFT=37;VK_RIGHT=39;VK_RETURN=13;VK_ESCAPE=27;VK_TAB=9;VK_BACK=8;VK_SPACE=32
    WM_CLOSE=16;WM_KEYDOWN=256;WM_KEYUP=257;WM_MOUSEMOVE=512;WM_LBUTTONDOWN=513;WM_LBUTTONUP=514
class Windows:
    @staticmethod
    def GetWindowThreadProcessId(h):
        pid=w.DWORD()
        tid=user.GetWindowThreadProcessId(h,c.byref(pid))
        return tid,pid.value
    @staticmethod
    def GetClientRect(h):
        r=Rect()
        assert user.GetClientRect(h,c.byref(r))
        return r.left,r.top,r.right,r.bottom
    @staticmethod
    def GetWindowText(h):
        text=c.create_unicode_buffer(320)
        user.GetWindowTextW(h,text,320)
        return text.value
    @staticmethod
    def GetClassName(h):
        text=c.create_unicode_buffer(320)
        user.GetClassNameW(h,text,320)
        return text.value
    @staticmethod
    def EnumWindows(fn,arg):
        cls=c.WINFUNCTYPE(w.BOOL,w.HWND,w.LPARAM)
        cb=cls(lambda h,_: (fn(h,arg),True)[1])
        assert user.EnumWindows(cb,0)
    @staticmethod
    def IsWindowVisible(h):return user.IsWindowVisible(h)
    @staticmethod
    def PostMessage(h,m,a,b):
        if not user.PostMessageW(h,m,a,b):raise c.WinError(c.get_last_error())
    @staticmethod
    def MAKELONG(x,y):return x+(y<<16)
    @staticmethod
    def MapVirtualKey(v,mode):return user.MapVirtualKeyW(v,mode)
sig(user,"GetDC",HANDLE,HANDLE)
sig(user,"ReleaseDC",c.c_int,HANDLE,HANDLE)
sig(user,"PrintWindow",w.BOOL,HANDLE,HANDLE,w.UINT)
sig(gdi,"CreateCompatibleDC",HANDLE,HANDLE)
sig(gdi,"CreateDIBSection",HANDLE,HANDLE,c.POINTER(Bitmap),w.UINT,c.POINTER(c.c_void_p),HANDLE,w.DWORD)
sig(gdi,"SelectObject",HANDLE,HANDLE,HANDLE)
sig(gdi,"DeleteObject",w.BOOL,HANDLE)
sig(gdi,"DeleteDC",w.BOOL,HANDLE)
def capture(hwnd):
    _,_,width,height=Windows.GetClientRect(hwnd)
    if min(width,height)<=0:
        raise RuntimeError('Unavailable game surface',width,height,user.IsIconic(hwnd))
    hdc=user.GetDC(hwnd)
    dst=gdi.CreateCompatibleDC(hdc)
    info=Bitmap(c.sizeof(Bitmap),width,-height,1,32)
    ptr=c.c_void_p()
    bmp=gdi.CreateDIBSection(hdc,c.byref(info),0,c.byref(ptr),None,0)
    if not (bmp and ptr.value):
        e=c.get_last_error()
        if dst:gdi.DeleteDC(dst)
        if hdc:user.ReleaseDC(hwnd,hdc)
        raise RuntimeError('Could not allocate surface',width,height,e)
    old=gdi.SelectObject(dst,bmp)
    try:
        if not user.PrintWindow(hwnd,dst,3):raise c.WinError(c.get_last_error())
        gdi.GdiFlush()
        return Image.frombytes("RGB",(width,height),c.string_at(ptr,width*height*4),'raw','BGRX')
    finally:
        gdi.SelectObject(dst,old);gdi.DeleteObject(bmp);gdi.DeleteDC(dst);user.ReleaseDC(hwnd,hdc)
