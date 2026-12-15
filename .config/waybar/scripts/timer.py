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
if len(sys.argv)>1 and sys.argv[1]=='status':
    s=tick(); print(json.dumps({'text':fmt(math.ceil(seconds(s)) if s.get('mode')=='timer' else seconds(s)) if s else '', 'tooltip':('Paused' if s.get('paused') else s.get('mode','').title()),'class':'paused' if s.get('paused') else 'running' if s else 'idle'})); sys.exit()
# Single popup instance.
import signal
lock=(root/'menu.lock').open('a+')
try: fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
except BlockingIOError:
    try:
        pid=int((root/"menu.pid").read_text())
        if "--daemon" not in sys.argv: os.kill(pid, signal.SIGUSR1)
    except (OSError, ValueError): pass
    sys.exit(0)
(root/"menu.pid").write_text(str(os.getpid()))
from ctypes import CDLL
CDLL("libgtk4-layer-shell.so")
import gi
gi.require_version('Gtk','4.0'); gi.require_version('Gtk4LayerShell','1.0')
from gi.repository import Gtk,Gdk,GLib,Gtk4LayerShell as Layer
app=Gtk.Application(application_id='local.waybar.Timer')
window=None
def toggle_window():
    if window is not None:
        if window.get_visible(): window.hide()
        else: window.present()
    return True
GLib.unix_signal_add(GLib.PRIORITY_DEFAULT, signal.SIGUSR1, toggle_window)
def activate(app):
    global window
    if window is not None: return
    app.hold()
    w=Gtk.ApplicationWindow(application=app); w.set_decorated(False); window=w
    Layer.init_for_window(w); Layer.set_namespace(w,'waybar-timer'); Layer.set_layer(w,Layer.Layer.OVERLAY)
    for edge in (Layer.Edge.TOP,Layer.Edge.BOTTOM,Layer.Edge.LEFT,Layer.Edge.RIGHT): Layer.set_anchor(w,edge,True)
    Layer.set_exclusive_zone(w,-1); Layer.set_keyboard_mode(w,Layer.KeyboardMode.ON_DEMAND)
    css=Gtk.CssProvider(); css.load_from_data(b"""window { background: transparent; } .panel { background: rgba(20,20,20,0.95); border: 1px solid rgba(192,192,192,0.3); border-radius: 8px; padding: 16px; } * { font-family: Montserrat; font-weight: 700; color: #c0c0c0; } button { background: #252525; border: none; box-shadow: none; border-radius: 8px; padding: 8px; } button:hover, button.selected { background: #444444; } button.tab { background: transparent; border-radius: 0; color: #777777; } button.tab.selected { color: #eeeeee; border-bottom: 2px solid #c0c0c0; } .digits { font-size: 42px; color: #eeeeee; } button.primary { background: #dddddd; color: #141414; } button.primary image { color: #141414; }""")
    Gtk.StyleContext.add_provider_for_display(Gdk.Display.get_default(),css,Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION)
    overlay=Gtk.Overlay(); w.set_child(overlay)
    backdrop=Gtk.Box(); backdrop.set_hexpand(True); backdrop.set_vexpand(True); overlay.set_child(backdrop)
    click=Gtk.GestureClick(); click.connect('pressed',lambda *_:w.hide()); backdrop.add_controller(click)
    box=Gtk.Box(orientation=Gtk.Orientation.VERTICAL,spacing=12); box.add_css_class('panel'); box.set_size_request(320,-1); box.set_halign(Gtk.Align.CENTER); box.set_valign(Gtk.Align.START); box.set_margin_top(50); overlay.add_overlay(box)
    active=tick(); mode=active.get('mode','timer'); chosen=30
    def row(homogeneous=True):
        r=Gtk.Box(spacing=6,homogeneous=homogeneous); box.append(r); return r
    def button(r,label,fn):
        b=Gtk.Button(label=label); b.connect('clicked',fn); r.append(b); return b
    tabs=row(); tabbuttons={}
    for m,label in [('timer','Timer'),('stopwatch','Stopwatch')]:
        tabbuttons[m]=button(tabs,label,lambda _,m=m:select_mode(m)); tabbuttons[m].add_css_class('tab')
    box.append(Gtk.Separator())
    display=Gtk.Label(); display.add_css_class('digits'); box.append(display)
    presets=row(); presetbuttons={}
    for n in (5,10,30,60): presetbuttons[n]=button(presets,f'{n}m',lambda _,n=n:choose(n))
    button(presets,'+',lambda _:custom.set_visible(not custom.get_visible()))
    custom=row(); spin=Gtk.SpinButton.new_with_range(1,999,1); spin.set_value(chosen); custom.append(spin); button(custom,'Set',lambda _:apply_custom()); custom.set_visible(False)
    controls=row(False); play=Gtk.Button(); play.add_css_class('primary'); play.set_hexpand(True); controls.append(play); play.connect('clicked',lambda _:toggle())
    reset=Gtk.Button(); reset.set_icon_name('view-refresh-symbolic'); reset.set_tooltip_text('Reset'); controls.append(reset); reset.connect('clicked',lambda _:clear())
    def clear():
        with locked() as s: s.clear()
        refresh()
    def select_mode(m):
        nonlocal mode
        if m!=mode: mode=m; clear()
        refresh()
    def choose(n):
        nonlocal chosen
        chosen=n; clear(); custom.set_visible(False); refresh()
    def apply_custom(): choose(spin.get_value_as_int())
    def toggle():
        with locked() as s:
            if not s: s.update(mode=mode,start=now(),end=now()+chosen*60,paused=False)
            elif s.get('paused'):
                if mode=='timer': s['end']=now()+s['value']
                else: s['start']=now()-s['value']
                s['paused']=False
            else: s['value']=seconds(s); s['paused']=True
        refresh()
    def refresh():
        s=tick(); display.set_label(fmt((math.ceil(seconds(s)) if mode=='timer' else seconds(s)) if s else chosen*60 if mode=='timer' else 0))
        running=bool(s and not s.get('paused')); play.set_icon_name('media-playback-pause-symbolic' if running else 'media-playback-start-symbolic'); play.set_tooltip_text('Pause' if running else 'Start / Resume')
        for m,b in tabbuttons.items(): (b.add_css_class if m==mode else b.remove_css_class)('selected')
        for n,b in presetbuttons.items(): (b.add_css_class if n==chosen else b.remove_css_class)('selected')
        presets.set_visible(mode=='timer')
        if mode!='timer': custom.set_visible(False)
        return True
    key=Gtk.EventControllerKey(); key.connect('key-pressed',lambda _,k,*a:(w.hide() or True) if k==Gdk.KEY_Escape else False); w.add_controller(key)
    refresh(); GLib.timeout_add(250,lambda: refresh() if w.get_visible() else True)
    w.connect("close-request",lambda *_: (w.hide() or True))
    if "--daemon" not in sys.argv: w.present()
app.connect('activate',activate); app.run([])
