#!/bin/bash
set -euo pipefail
python3 - <<'PY'
from pathlib import Path
p = Path('/usr/local/bin/traceos-toolkit')
s = p.read_text()
s = s.replace('''            self.autopsy_process = subprocess.Popen(
                args, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                text=True, errors="replace", env=env,
            )''', '''            log_path = Path("/tmp/traceos-autopsy.log")
            log_file = log_path.open("ab", buffering=0)
            self.autopsy_process = subprocess.Popen(
                args, stdin=subprocess.DEVNULL, stdout=log_file,
                stderr=subprocess.STDOUT, env=env, start_new_session=True,
                close_fds=True,
            )
            log_file.close()''')
s = s.replace('''            subprocess.Popen(["xdg-open", url])
            self.set_status("Autopsy sudah aktif di browser.")''', '''            self.set_status("Autopsy sudah aktif; buka manual: " + url)''')
s = s.replace('''                    GLib.idle_add(subprocess.Popen, ["xdg-open", url])
                    GLib.idle_add(self.set_status, "Autopsy aktif di browser: " + url)''', '''                    GLib.idle_add(self.set_status, "Autopsy aktif; buka manual: " + url)''')
if 'stdout=subprocess.PIPE, stderr=subprocess.STDOUT,\n                text=True, errors="replace", env=env,' in s:
    raise SystemExit('Autopsy output redirection patch did not apply')
p.write_text(s)
PY
chmod 755 /usr/local/bin/traceos-toolkit
for f in /etc/xdg/xdg-xubuntu/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml /home/roxtong1337/.config/xfce4/xfconf/xfce-perchannel-xml/xfwm4.xml; do
  if [ -f "$f" ]; then sed -i '/name="use_compositing"/s/value="true"/value="false"/' "$f"; fi
done
rm -f /home/roxtong1337/.cache/sessions/*
echo 'TraceOS: patch applied. Autopsy starts without auto-opening a browser; XFCE compositor disabled; saved session cleared.'
