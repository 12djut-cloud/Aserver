"""Helfer-Dienst für den Bedrock Dedicated Server (Windows/Linux/Raspberry Pi).
Start:  MC_TOKEN=meinGeheimerToken MC_DIR=/pfad/zum/bedrock-server python3 agent.py
"""
import collections, json, os, subprocess, threading
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

TOKEN = os.environ.get("MC_TOKEN", "change-me")
SERVER_DIR = os.environ.get("MC_DIR", ".")
PORT = int(os.environ.get("MC_PORT", "8080"))
EXE = "bedrock_server.exe" if os.name == "nt" else "./bedrock_server"

proc = None
log = collections.deque(maxlen=300)

def running():
    return proc is not None and proc.poll() is None

def reader(p):
    for line in p.stdout:
        log.append(line.rstrip())

def start():
    global proc
    if running():
        return
    env = dict(os.environ)
    if os.name != "nt":
        env["LD_LIBRARY_PATH"] = "."
    proc = subprocess.Popen([EXE], cwd=SERVER_DIR, stdin=subprocess.PIPE,
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                            text=True, env=env)
    threading.Thread(target=reader, args=(proc,), daemon=True).start()

def send(cmd):
    if running():
        proc.stdin.write(cmd + "\n")
        proc.stdin.flush()

class H(BaseHTTPRequestHandler):
    def _out(self, code, obj):
        data = json.dumps(obj).encode()
        self.send_response(code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

    def _auth(self):
        if self.headers.get("X-Token") != TOKEN:
            self._out(401, {"error": "unauthorized"})
            return False
        return True

    def do_GET(self):
        if not self._auth():
            return
        if self.path == "/status":
            self._out(200, {"running": running()})
        elif self.path == "/log":
            self._out(200, {"lines": list(log)})
        else:
            self._out(404, {})

    def do_POST(self):
        if not self._auth():
            return
        n = int(self.headers.get("Content-Length", 0))
        body = json.loads(self.rfile.read(n) or b"{}")
        if self.path == "/start":
            start()
        elif self.path == "/stop":
            send("stop")
        elif self.path == "/cmd":
            send(body.get("cmd", ""))
        else:
            return self._out(404, {})
        self._out(200, {"ok": True})

    def log_message(self, *a):
        pass

if __name__ == "__main__":
    print(f"Agent läuft auf Port {PORT}")
    ThreadingHTTPServer(("0.0.0.0", PORT), H).serve_forever()
