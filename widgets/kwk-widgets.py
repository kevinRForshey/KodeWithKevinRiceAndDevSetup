#!/usr/bin/env python3
"""KWK desktop widgets layout for the 'Desktop Widgets' (azclock) GNOME extension.
   Rerunnable: replaces the widget list with the KWK clock + system cards. Tweak in the extension prefs."""
import os, gi
gi.require_version("Gio", "2.0")
from gi.repository import Gio, GLib

EXT = os.path.expanduser("~/.local/share/gnome-shell/extensions/azclock@azclock.gitlab.com/schemas")
SRC = Gio.SettingsSchemaSource.new_from_directory(EXT, Gio.SettingsSchemaSource.get_default(), False)
ROOT_ID = "org.gnome.shell.extensions.azclock"; ROOT = "/org/gnome/shell/extensions/azclock/"
UI = "JetBrainsMono Nerd Font Propo"; MONO = "JetBrainsMono Nerd Font Mono"
GLOW = (True, "rgba(137, 180, 250, 0.55)", 0, 0, 0, 22)
SOFT = (True, "rgba(17, 17, 27, 0.85)", 0, 2, 0, 8)
NOSHADOW = (False, "black", 0, 0, 0, 0)

def settings(schema, path):
    return Gio.Settings.new_full(SRC.lookup(schema, False), None, path)

def put(s, **kv):
    for k, v in kv.items():
        k = k.replace("_", "-")
        kind, allowed = s.props.settings_schema.get_key(k).get_range().unpack()
        if kind == "enum":
            assert v in allowed, (k, v, allowed)
            s.set_string(k, v)          # GSettings stores enums by nick
        else:
            s.set_value(k, GLib.Variant(s.get_value(k).get_type_string(), v))

def widget(wid, name, elements, **kv):
    w = settings(f"{ROOT_ID}.widget-data", f"{ROOT}widget-data/{wid}/")
    for k in w.props.settings_schema.list_keys(): w.reset(k)
    put(w, name=name, **kv)
    refs = []
    for i, (etype, ename, ekv) in enumerate(elements):
        eid = f"{wid}-{i}"
        e = settings(f"{ROOT_ID}.element-data", f"{ROOT}widget-data/{wid}/element-data/{eid}/")
        for k in e.props.settings_schema.list_keys(): e.reset(k)
        put(e, name=ename, element_type=etype, **ekv)
        refs.append({eid: GLib.Variant("a{sv}", {"enabled": GLib.Variant("b", True)})})
    w.set_value("elements", GLib.Variant("aa{sv}", refs))
    return {wid: GLib.Variant("a{sv}", {"enabled": GLib.Variant("b", True)})}

code = ('<span foreground="#6c7086">// </span><span foreground="#cba6f7">await</span> '
        '<span foreground="#f9e2af">Kevin</span><span foreground="#cdd6f4">.</span>'
        '<span foreground="#89b4fa">BuildSomethingAwesomeAsync</span><span foreground="#cdd6f4">();</span>')
clock = widget("kwkclock", "KWK Clock", [
    ("Digital_Clock", "Time", dict(date_format="%-I:%M", font_size=140, font_weight=800, foreground_color="#cdd6f4",
                                   font_family_override=(True, UI), shadow=GLOW, line_alignment="Start")),
    ("Digital_Clock", "Date", dict(date_format="%A  ·  %B %-d", font_size=30, font_weight=600, foreground_color="#cba6f7",
                                   font_family_override=(True, UI), shadow=SOFT, line_alignment="Start", margin=(0, 0, 4, 0))),
    ("Text_Label", "Code", dict(text=code, font_size=20, font_family_override=(True, MONO), shadow=SOFT,
                                line_alignment="Start", margin=(18, 0, 0, 0))),
    ("Command_Label", "Now playing", dict(command="kwk-widget-stats --music", polling_interval=2000, hide_on_error=True,
                                          font_size=20, font_family_override=(True, UI), shadow=SOFT,
                                          line_alignment="Start", margin=(28, 0, 0, 0))),
], anchor_point="Top_Left", vertical=True, spacing=0, padding=(0, 0, 0, 0),
   location_data='{"monitorIndex": 0, "relativeX": 0.0195, "relativeY": 0.046}', show_background=False)

stats = widget("kwkstats", "KWK System", [
    ("Text_Label", "Header", dict(text='<span foreground="#89b4fa" weight="bold">  kode with kevin</span>'
                                       '<span foreground="#585b70">  //  system</span>',
                                  font_size=17, font_family_override=(True, MONO), shadow=NOSHADOW,
                                  line_alignment="Start", margin=(0, 0, 10, 0))),
    ("Command_Label", "Stats", dict(command="kwk-widget-stats", polling_interval=2000, hide_on_error=False,
                                    font_size=17, font_family_override=(True, MONO), shadow=NOSHADOW,
                                    line_alignment="Start")),
], anchor_point="Top_Right", vertical=True, spacing=4, padding=(26, 30, 26, 30),
   location_data='{"monitorIndex": 0, "relativeX": 0.985, "relativeY": 0.07}',
   show_background=True, background_color="rgba(24, 24, 37, 0.66)", border_radius=22,
   show_border=True, border_width=1, border_color="rgba(137, 180, 250, 0.35)")

root = settings(ROOT_ID, ROOT)
root.set_boolean("create-initial-widget", False)
root.set_boolean("update-notifier-enabled", False)
root.set_value("widgets", GLib.Variant("aa{sv}", [clock, stats]))
Gio.Settings.sync()
print("KWK widgets written:", [list(w)[0] for w in (clock, stats)])
