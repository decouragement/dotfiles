#!/usr/bin/env python3
import os, sys, subprocess, threading, re, fcntl, signal
import gi
gi.require_version('Gtk','3.0')
gi.require_version('GtkLayerShell','0.1')
from gi.repository import Gtk, Gdk, GLib, GtkLayerShell as LS
mode=sys.argv[1] if len(sys.argv)>1 else 'wifi'
if mode not in ('wifi','bluetooth'): sys.exit(2)
lock=open(os.path.join(os.environ.get('XDG_RUNTIME_DIR','/tmp'),f'waybar-connect-{os.getuid()}.lock'),'a+')
try: fcntl.flock(lock,fcntl.LOCK_EX|fcntl.LOCK_NB)
except BlockingIOError:
    lock.seek(0)
    try: os.kill(int(lock.read()),signal.SIGTERM)
    except (ValueError,ProcessLookupError): pass
    sys.exit(0)
lock.seek(0); lock.truncate(); lock.write(str(os.getpid())); lock.flush()
def run(*args,timeout=35):
    try:
        p=subprocess.run(args,capture_output=True,text=True,timeout=timeout,env={**os.environ,'LC_ALL':'C'})
        return p.returncode,p.stdout.strip(),p.stderr.strip()
    except (OSError,subprocess.TimeoutExpired) as e: return 1,'',str(e)
def split(s):
    return [re.sub(r'\\(.)',r'\1',x) for x in re.split(r'(?<!\\):',s)]
win=Gtk.Window(); LS.init_for_window(win); LS.set_layer(win,LS.Layer.OVERLAY); LS.set_namespace(win,'waybar-connect'); LS.set_anchor(win,LS.Edge.TOP,True); LS.set_anchor(win,LS.Edge.RIGHT,True); LS.set_margin(win,LS.Edge.TOP,45); LS.set_margin(win,LS.Edge.RIGHT,145); LS.set_keyboard_mode(win,LS.KeyboardMode.ON_DEMAND)
try:
    display=Gdk.Display.get_default(); _,x,y=display.get_default_seat().get_pointer().get_position(); LS.set_monitor(win,display.get_monitor_at_point(x,y))
except Exception: pass
win.set_default_size(340,-1); win.set_resizable(False); win.set_name('popup'); win.connect('destroy',Gtk.main_quit); win.connect('key-press-event',lambda w,e: (win.destroy() or True) if e.keyval==Gdk.KEY_Escape else False)
css=Gtk.CssProvider(); css.load_from_data(b'''window#popup {background-color: rgba(20,20,20,0.96); border:1px solid #474747; border-radius:8px; color:#c0c0c0;} * {font-family:Montserrat; font-weight:700; font-size:14px; color:#c0c0c0;} button, entry {background-image:none; background-color:#353535; border:1px solid #474747; border-radius:6px; padding:8px; box-shadow:none; text-shadow:none;} button:hover {background-color:#474747;} label.connected {color:#78997a;} label.error {color:#b05a5a;}'''); Gtk.StyleContext.add_provider_for_screen(Gdk.Screen.get_default(),css,Gtk.STYLE_PROVIDER_PRIORITY_APPLICATION)
root=Gtk.Box(orientation=Gtk.Orientation.VERTICAL,spacing=8); root.set_border_width(12); win.add(root)
head=Gtk.Box(spacing=8); root.pack_start(head,False,False,0); title=Gtk.Label(label='Wi-Fi' if mode=='wifi' else 'Bluetooth',xalign=0); head.pack_start(title,True,True,0)
def button(text,cb,box):
    b=Gtk.Button(label=text); b.connect('clicked',lambda *_:cb()); box.pack_start(b,False,False,0); return b
switch=Gtk.Switch(); head.pack_start(switch,False,False,0); button('×',win.destroy,head)
status=Gtk.Label(xalign=0); status.set_line_wrap(True); root.pack_start(status,False,False,0)
scroll=Gtk.ScrolledWindow(); scroll.set_policy(Gtk.PolicyType.NEVER,Gtk.PolicyType.AUTOMATIC); scroll.set_min_content_height(180); scroll.set_max_content_height(320); scroll.set_propagate_natural_height(True); root.pack_start(scroll,True,True,0)
rows=Gtk.Box(orientation=Gtk.Orientation.VERTICAL,spacing=5); scroll.add(rows)
editor=Gtk.Box(orientation=Gtk.Orientation.VERTICAL,spacing=5); root.pack_start(editor,False,False,0)
busy=False; updating=False
def clear(box):
    for child in box.get_children(): box.remove(child)
def message(s,error=False):
    status.set_text(s); ctx=status.get_style_context(); ctx.remove_class('error');
    if error: ctx.add_class('error')
def task(fn,done):
    global busy
    if busy:return
    busy=True; message('Working…'); switch.set_sensitive(False); rows.set_sensitive(False); editor.set_sensitive(False)
    def worker():
        try: result=fn()
        except Exception as e: result=(1,'',str(e))
        def finish():
            global busy
            busy=False; switch.set_sensitive(True); rows.set_sensitive(True); editor.set_sensitive(True); done(result); return False
        GLib.idle_add(finish)
    threading.Thread(target=worker,daemon=True).start()
def load():
    if mode=='wifi':
        rc,power,err=run('nmcli','radio','wifi'); rc2,data,err2=run('nmcli','-t','-f','IN-USE,BSSID,SSID,SECURITY,SIGNAL','device','wifi','list','--rescan','auto'); return power=='enabled',data,err or err2
    rc,power,err=run('bluetoothctl','show'); rc2,data,err2=run('bluetoothctl','devices'); _,connected,_=run('bluetoothctl','devices','Connected'); _,paired,_=run('bluetoothctl','devices','Paired'); return 'Powered: yes' in power,(data,connected,paired),err or err2
def refresh(): task(load,render)
def result(r):
    rc,out,err=r
    if rc: message(err or out or 'Operation failed',True)
    else: refresh()
def action(*args): task(lambda:run(*args),result)
def wifi_select(ssid,bssid,security,active):
    clear(editor)
    if active:
        button('Disconnect',lambda:action('nmcli','connection','down','id',ssid),editor)
    else:
        entry=Gtk.Entry(); entry.set_visibility(False); entry.set_placeholder_text('Wi-Fi password'); editor.pack_start(entry,False,False,0)
        def connect():
            password=entry.get_text(); args=['nmcli','--wait','25','device','wifi','connect',bssid];
            if password: args+=['password',password]
            entry.set_text(''); action(*args)
        button('Connect to '+ssid,connect,editor); entry.connect('activate',lambda *_:connect()); entry.grab_focus()
    editor.show_all()
def bt_select(mac,name,connected,paired):
    clear(editor)
    if connected: button('Disconnect '+name,lambda:action('bluetoothctl','disconnect',mac),editor)
    elif paired: button('Connect '+name,lambda:action('bluetoothctl','connect',mac),editor)
    else: button('Pair '+name,lambda:action('bluetoothctl','--timeout','25','pair',mac),editor)
    if paired: button('Forget device',lambda:action('bluetoothctl','remove',mac),editor)
    editor.show_all()
def render(r):
    global updating
    if isinstance(r[0],int) and not isinstance(r[0],bool): message(r[2],True); return
    power,data,err=r; updating=True; switch.set_active(power); updating=False; clear(rows); clear(editor); message(err if err else ('Available networks' if mode=='wifi' else 'Available devices') if power else 'Disabled',bool(err))
    if power and mode=='wifi':
        seen=set()
        for line in data.splitlines():
            parts=split(line)
            if len(parts)!=5:continue
            active,bssid,ssid,security,strength=parts
            if not ssid or ssid in seen:continue
            seen.add(ssid); button(('✓ ' if active=='*' else '')+ssid+'  '+strength+'%',lambda s=ssid,b=bssid,k=security,a=active=='*':wifi_select(s,b,k,a),rows)
    elif power:
        data,connected,paired=data
        for line in data.splitlines():
            parts=line.split(' ',2)
            if len(parts)!=3 or parts[0]!='Device':continue
            _,mac,name=parts; c=mac in connected; p=mac in paired; button(('✓ ' if c else '')+name,lambda m=mac,n=name,c=c,p=p:bt_select(m,n,c,p),rows)
    rows.show_all()
def toggle(w,prop):
    if not updating: action(*(['nmcli','radio','wifi'] if mode=='wifi' else ['bluetoothctl','power']), 'on' if w.get_active() else 'off')
switch.connect('notify::active',toggle)
def scan():
    if mode=='wifi': task(lambda:run('nmcli','device','wifi','rescan'),result)
    else: task(lambda:run('bluetoothctl','--timeout','10','scan','on',timeout=15),result)
button('Refresh / Scan',scan,root); win.show_all(); refresh(); Gtk.main()
