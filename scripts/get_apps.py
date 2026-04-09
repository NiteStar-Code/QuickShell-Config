import os
import json
import re

dirs = ["/usr/share/applications", os.path.expanduser("~/.local/share/applications")]
apps = []
seen = set()

for d in dirs:
    if not os.path.exists(d): continue
    for f in os.listdir(d):
        if f.endswith(".desktop"):
            path = os.path.join(d, f)
            name, icon, exec_cmd, comment, nodisplay = "", "", "", "", False
            
            try:
                with open(path, 'r', encoding='utf-8') as file:
                    for line in file:
                        line = line.strip()
                        if line.startswith("Name=") and not name:
                            name = line[5:]
                        elif line.startswith("Icon=") and not icon:
                            icon = line[5:]
                        elif line.startswith("Exec=") and not exec_cmd:
                            exec_cmd = line[5:]
                        elif line.startswith("Comment=") and not comment:
                            comment = line[8:] # Grab the description!
                        elif line.startswith("NoDisplay=true"):
                            nodisplay = True
            except: continue
            
            if name and exec_cmd and not nodisplay and name not in seen:
                exec_clean = re.sub(r' %[a-zA-Z]', '', exec_cmd).strip()
                apps.append({
                    "name": name, 
                    "icon": icon, 
                    "exec": exec_clean,
                    "comment": comment # Add it to our JSON output
                })
                seen.add(name)

print(json.dumps(sorted(apps, key=lambda x: x['name'])))