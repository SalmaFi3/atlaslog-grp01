import os, socket
import bcrypt, psycopg2
from flask import Flask, request, render_template_string, redirect, session

app = Flask(__name__)
app.secret_key = os.environ["FLASK_SECRET"]
HOST = socket.gethostname()

def db():
    return psycopg2.connect(host=os.environ["DB_HOST"], dbname=os.environ["DB_NAME"],
                            user=os.environ["DB_USER"], password=os.environ["DB_PASSWORD"])

# --- Masquage des donnees sensibles (challenge P3) : seule une partie est affichee ---
def masquer_carte(v):
    return "**** **** **** " + v[-4:] if v and len(v) >= 4 else "****"

def masquer_cin(v):
    return v[:2] + "****" + v[-2:] if v and len(v) > 4 else "****"

def masquer_tel(v):
    return v[:2] + "******" + v[-2:] if v and len(v) > 4 else "****"

def masquer_email(v):
    if not v or "@" not in v:
        return "****"
    local, domaine = v.split("@", 1)
    return local[0] + "***@" + domaine

def masquer(c):
    id_, nom, prenom, email, tel, cin, carte, ville = c
    return (id_, nom, prenom, masquer_email(email), masquer_tel(tel),
            masquer_cin(cin), masquer_carte(carte), ville)

PAGE = """<!doctype html><html><head><meta charset="utf-8"><title>AtlasLog - Clients</title>
<style>body{font-family:sans-serif;margin:2em}table{border-collapse:collapse}
td,th{border:1px solid #999;padding:4px 8px}footer{margin-top:2em;color:#666}</style></head><body>
<h1>AtlasLog - Portail clients</h1>
{% if user %}<p>Connecte : <b>{{ user }}</b> - <a href="/logout">Deconnexion</a></p>
<p><i>Donnees sensibles masquees (email, telephone, CIN, numero de carte).</i></p>
<table><tr><th>ID</th><th>Nom</th><th>Prenom</th><th>Email</th><th>Telephone</th><th>CIN</th><th>Numero de carte</th><th>Ville</th></tr>
{% for c in clients %}<tr>{% for v in c %}<td>{{ v }}</td>{% endfor %}</tr>{% endfor %}</table>
{% else %}<form method="post" action="/login">
<p>Utilisateur <input name="username"></p><p>Mot de passe <input name="password" type="password"></p>
<button>Connexion</button></form><p style="color:red">{{ error }}</p>{% endif %}
<footer>Servi par {{ host }}</footer></body></html>"""

@app.route("/")
def index():
    if "user" not in session:
        return render_template_string(PAGE, user=None, error="", host=HOST)
    with db() as conn, conn.cursor() as cur:
        cur.execute("SELECT id, nom, prenom, email, telephone, cin, numero_carte, ville FROM clients ORDER BY id")
        clients = [masquer(c) for c in cur.fetchall()]
    return render_template_string(PAGE, user=session["user"], clients=clients, host=HOST)

@app.route("/login", methods=["POST"])
def login():
    u, p = request.form.get("username", ""), request.form.get("password", "")
    with db() as conn, conn.cursor() as cur:
        cur.execute("SELECT password_hash FROM utilisateurs WHERE username = %s", (u,))
        row = cur.fetchone()
    # Verification bcrypt (cout 12) - les anciens hachages MD5 sont refuses
    if row and row[0].startswith("$2") and bcrypt.checkpw(p.encode(), row[0].encode()):
        session["user"] = u
        return redirect("/")
    return render_template_string(PAGE, user=None, error="Identifiants invalides", host=HOST)

@app.route("/logout")
def logout():
    session.clear()
    return redirect("/")
