"""Target only the release game's own process via Windows application audio loopback."""
import ctypes as ct,uuid,struct,time,threading,json
from pathlib import Path
import numpy as np
import soundfile as sf
P=ct.c_void_p
I=ct.c_int32
U=ct.c_uint32
Q=ct.c_uint64
W=ct.WINFUNCTYPE
ref=ct.byref
def succeed(hr,action):
    if hr<0:raise OSError(f'{action} HRESULT 0x{hr&0xffffffff:08x}')
    return hr
def call(p,idx,*types):
    addr=ct.cast(p,ct.POINTER(ct.POINTER(P))).contents[idx]
    fun=W(I,P,*types)(addr)
    return lambda *args:fun(p,*args)
def guid(s):
    return uuid.UUID(s).bytes_le
VALID_IIDS={guid(x) for x in ('00000000-0000-0000-c000-000000000046','41D949AB-9862-444A-80F6-C261334DA5EB','94EA2B94-E9CC-49E0-C0FF-EE64CA8F5B90')}
CLIENT=guid("1CB9AD4C-DBFA-4c32-B178-C2F568A703B2")
CAPTURE=guid("C8ADBD64-E71E-48a0-A4DE-185C395CD317")
class AsyncCallback:
    def __init__(self):
        self.refs=1
        self.event=threading.Event()
        self.hr=I(-1)
        self.client=P()
        @W(I,P,P,ct.POINTER(P))
        def query(o,iid,out):
            if ct.string_at(iid,16) in VALID_IIDS:
                out[0]=o
                self.refs+=1
                return 0
            out[0]=None
            return -2147467262
        @W(U,P)
        def add(o):
            self.refs+=1
            return self.refs
        @W(U,P)
        def release(o):
            self.refs-=1
            return self.refs
        @W(I,P,P)
        def done(o,op):
            self.result=call(op,3,P,P)(ref(self.hr),ref(self.client))
            self.event.set()
            return 0
        self.funcs=[query,add,release,done]
        self.vtable=(P*4)(*[ct.cast(f,P) for f in self.funcs])
        self.obj=P(ct.addressof(self.vtable))

class GameAudio:
    sample_rate=48000
    def __init__(self,w,name='game_audio'):
        self.w=w
        from check_pack_seven import EXE, GAME
        assert w.p.poll() is None and w.exe.name==GAME and w.exe.resolve()==EXE.resolve()
        assert w.p.pid>0
        self.pid=w.p.pid
        self.stem=w.out/name
        self.stop=threading.Event()
        self.ready=threading.Event()
        self.chunks=[]
        self.failed=None
        self.n=0
        self.cues={}
        self.drops=[]
    def mark(self,tag):
        self.cues[tag]=round(self.n/self.sample_rate,4)
        self.w.info('audio',tag,self.cues[tag])
    def run(self):
        com=ct.windll.ole32
        client=grab=op=None
        started=False
        try:
            succeed(com.CoInitializeEx(None,0),'CoInitializeEx')
            handler=AsyncCallback()
            mm=ct.windll.mmdevapi.ActivateAudioInterfaceAsync
            mm.argtypes=[ct.c_wchar_p,P,P,P,P]
            mm.restype=I
            assert ct.sizeof(P)==8
            # AUDIOCLIENT_ACTIVATION_TYPE_PROCESS_LOOPBACK, include only this child tree.
            activation=ct.create_string_buffer(struct.pack('<III',1,self.pid,0))
            prop=ct.create_string_buffer(struct.pack('<H6xI4xQ',65,12,ct.addressof(activation)))
            op=P()
            succeed(mm(r'VAD\Process_Loopback',CLIENT,ref(prop),ref(handler.obj),ref(op)),'ActivateAudioInterfaceAsync')
            assert handler.event.wait(6)
            succeed(handler.result,'GetActivateResult')
            succeed(handler.hr.value,'IAudioClient')
            client=handler.client
            sr=self.sample_rate
            fmt=ct.create_string_buffer(struct.pack('<HHIIHHH',1,2,sr,sr*4,4,16,0))
            succeed(call(client,3,I,U,ct.c_int64,ct.c_int64,P,P)(0,0x00020000|0x80000000,1000000,0,fmt,None),'Initialize')
            grab=P()
            succeed(call(client,14,P,P)(CAPTURE,ref(grab)),'GetService')
            packet=call(grab,5,P)
            get=call(grab,3,P,P,P,P,P)
            release=call(grab,4,U)
            succeed(call(client,10)(),'AudioClient.Start')
            started=True
            self.ready.set()
            num=U()
            data=P()
            flags=U()
            position=Q()
            stamp=Q()
            while not self.stop.wait(.004):
                succeed(packet(ref(num)),'GetNextPacketSize')
                while num.value:
                    succeed(get(ref(data),ref(num),ref(flags),ref(position),ref(stamp)),'GetBuffer')
                    n=num.value
                    if flags.value&1 and self.n>0:self.drops.append(self.n)
                    self.chunks.append(bytes(n*4) if flags.value&2 else ct.string_at(data,n*4))
                    self.n+=n
                    succeed(release(n),'ReleaseBuffer')
                    succeed(packet(ref(num)),'GetNextPacketSize')
        except BaseException as ex:self.failed=ex
        finally:
            if started:call(client,11)()
            for obj in (grab,client,op):
                if obj:call(obj,2)()
            com.CoUninitialize()
            self.ready.set()
    def __enter__(self):
        self.worker=threading.Thread(target=self.run,daemon=True)
        self.worker.start()
        assert self.ready.wait(10)
        if self.failed:raise self.failed
        return self
    def __exit__(self,t,*args):
        self.stop.set()
        self.worker.join(5)
        if self.failed:raise self.failed
        assert not self.worker.is_alive()
        data=np.frombuffer(b''.join(self.chunks),dtype='<i2').reshape(-1,2)
        if not data.size:raise RuntimeError('No captured frames')
        self.cues['end']=round(len(data)/self.sample_rate,4)
        sf.write(self.stem.with_suffix('.flac'),data,self.sample_rate,subtype='PCM_16')
        report=dict(pid=self.pid,method="Windows WASAPI Process Loopback, game PID only",cues=self.cues,
                rate=self.sample_rate,samples=len(data),peak=int(abs(data.astype('i4')).max()),discontinuities=self.drops)
        self.stem.with_suffix('.json').write_text(json.dumps(report,indent=2),encoding='utf8')
        self.w.info("WASAPI",report['samples'],report["peak"],self.drops[:10])
        assert report['peak']>50
