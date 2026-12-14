"""API innodev simulée : données fictives uniquement. Écrit le port dans argv[1]."""
import json, sys
from http.server import BaseHTTPRequestHandler, HTTPServer

TOKEN = "jeton-fictif"
MODE = sys.argv[2] if len(sys.argv) > 2 else "ok"   # ok | 2fa | refuse

class H(BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def _send(self, code, obj):
        b = json.dumps(obj).encode()
        self.send_response(code); self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(b))); self.end_headers(); self.wfile.write(b)
    def _auth(self): return self.headers.get("Authorization") == f"Bearer {TOKEN}"
    def do_POST(self):
        body = json.loads(self.rfile.read(int(self.headers.get("Content-Length", 0))) or b"{}")
        if self.path == "/api/auth/login":
            if MODE == "2fa": return self._send(200, {"twoFactorRequired": True})
            if MODE == "refuse" or body.get("password") != "mdp-fictif": return self._send(401, {"message": "Identifiants invalides."})
            return self._send(200, {"user": {"token": TOKEN}})
        if self.path == "/api/admin/tasks":
            if not self._auth(): return self._send(401, {"message": "Token manquant."})
            return self._send(200, {"id": 7, "ref": "INN-7", "title": body["title"]})
        # Second logiciel fictif : autres chemins, champ "email", jeton dans data.jwt.
        if self.path == "/api/v2/sign-in":
            if body.get("email") != "dev@example.test" or body.get("password") != "mdp-fictif":
                return self._send(401, {"message": "Identifiants invalides."})
            return self._send(200, {"data": {"jwt": TOKEN}})
        if self.path == "/api/v2/issues":
            if not self._auth(): return self._send(401, {"message": "Token manquant."})
            return self._send(200, {"key": "PRJ-9", "title": body["title"]})
        self._send(404, {})
    def do_GET(self):
        if not self._auth(): return self._send(401, {"message": "Token manquant."})
        if self.path == "/api/v2/issues/PRJ-5":
            return self._send(200, {"key": "PRJ-5", "title": "Autre outil"})
        if self.path.startswith("/api/admin/tasks/detail?t.ref$eq=INN-269"):
            return self._send(200, {"ref": "INN-269", "title": "Exemple", "comments": [], "checklist": []})
        self._send(404, {"error": "Tâche introuvable."})

s = HTTPServer(("127.0.0.1", 0), H)
open(sys.argv[1], "w").write(str(s.server_port))
s.serve_forever()
