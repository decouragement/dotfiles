import os, sys, json, time, math, fcntl, subprocess, shutil
from pathlib import Path
from contextlib import contextmanager
root=Path(os.environ.get('XDG_RUNTIME_DIR',f'/tmp/waybar-timer-{os.getuid()}'))/'waybar-timer'
root.mkdir(mode=0o700,parents=True,exist_ok=True)
state=root/'state.json'
@contextmanager
def locked():
    with (root/'lock').open('a') as f:
        fcntl.flock(f,fcntl.LOCK_EX)
        try: s=json.loads(state.read_text())
        except (OSError,ValueError): s={}
        yield s
        state.write_text(json.dumps(s))
def now(): return time.monotonic()
def seconds(s):
    if not s: return 0
    if s.get('paused'): return s['value']
    return max(0,s['end']-now()) if s['mode']=='timer' else now()-s['start']
def fmt(n):
    n=max(0,int(n)); h,r=divmod(n,3600); m,sec=divmod(r,60)
    return f'{h:02} : {m:02} : {sec:02}' if h else f'{m:02} : {sec:02}'
def notify():
    if shutil.which('notify-send'): subprocess.Popen(['notify-send','Timer','Time is up!'],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    if shutil.which('canberra-gtk-play'): subprocess.Popen(['canberra-gtk-play','-i','complete'],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
    elif shutil.which('paplay'):
        for p in ['/usr/share/sounds/freedesktop/stereo/complete.oga','/usr/share/sounds/freedesktop/stereo/bell.oga']:
            if Path(p).exists(): subprocess.Popen(['paplay',p],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL); break
def tick():
    done=False
    with locked() as s:
        if s and s['mode']=='timer' and not s.get('paused') and seconds(s)<=0: s.clear(); done=True
        result=dict(s)
    if done: notify()
    return result
import argparse
parser=argparse.ArgumentParser()
parser.add_argument('command', choices=['status','start','stopwatch','toggle','reset','adjust'])
parser.add_argument('minutes', nargs='?', type=int)
a=parser.parse_args()
if a.command=='start' and (a.minutes is None or a.minutes<=0): parser.error('positive minutes required')
if a.command=='adjust' and a.minutes is None: parser.error('minutes required')
if a.command=='status':
    s=tick()
    print(json.dumps({'text':fmt(math.ceil(seconds(s)) if s.get('mode')=='timer' else seconds(s)) if s else '', 'tooltip':('Paused' if s.get('paused') else s.get('mode','').title()), 'class':'paused' if s.get('paused') else 'running' if s else 'idle'}))
else:
    tick()
    with locked() as s:
        t=now()
        if a.command=='start':
            s.clear(); s.update(mode='timer',end=t+a.minutes*60,paused=False)
        elif a.command=='stopwatch':
            s.clear(); s.update(mode='stopwatch',start=t,paused=False)
        elif a.command=='reset': s.clear()
        elif a.command=='toggle' and s:
            if s.get('paused'):
                if s['mode']=='timer': s['end']=t+s['value']
                else: s['start']=t-s['value']
                s['paused']=False
            else: s['value']=seconds(s); s['paused']=True
        elif a.command=='adjust' and s.get('mode')=='timer':
            value=max(0,seconds(s)+a.minutes*60)
            if value<=0: s.clear()
            elif s.get('paused'): s['value']=value
            else: s['end']=t+value
