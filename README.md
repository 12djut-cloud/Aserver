# Aserver (Bedrock)

## 1. Server-PC / VPS / Raspberry Pi
1. Bedrock Dedicated Server von minecraft.net herunterladen und entpacken.
2. Deine Add-ons: Behavior Packs in `behavior_packs/`, Resource Packs in `resource_packs/`,
   UUIDs in `worlds/<Welt>/world_behavior_packs.json` bzw. `world_resource_packs.json` eintragen.
3. `server-helper/agent.py` starten (Python 3):
   `MC_TOKEN=deinToken MC_DIR=/pfad/zum/server python3 agent.py`
4. Port 8080 (Agent) im Heimnetz erreichbar machen, für unterwegs besser VPN (z. B. Tailscale).
   Minecraft selbst nutzt UDP 19132.

## 2. IPA bauen
1. Ordner in ein GitHub-Repo pushen.
2. Tab "Actions" -> "Build IPA" -> Artifact `Aserver-ipa` herunterladen.
3. Die .ipa in ESign laden und signieren.

## 3. App
Server-URL (z. B. http://192.168.0.10:8080) und Token eingeben. Start/Stop, Konsole, Befehle.
