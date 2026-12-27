#!/usr/bin/env python3
"""Definit le mot de passe d'un utilisateur applicatif AtlasLog (bcrypt, cout 12).
Usage : sudo atlaslog-passwd <username>"""
import os, sys, getpass
import bcrypt, psycopg2

COUT = 12
if len(sys.argv) != 2:
    sys.exit("Usage : atlaslog-passwd <username>")
user = sys.argv[1]
pw = getpass.getpass(f"Nouveau mot de passe pour {user} : ")
if len(pw) < 12:
    sys.exit("Refuse : 12 caracteres minimum")
if pw != getpass.getpass("Confirmer : "):
    sys.exit("Refuse : les deux saisies different")
h = bcrypt.hashpw(pw.encode(), bcrypt.gensalt(rounds=COUT)).decode()
with psycopg2.connect(host=os.environ["DB_HOST"], dbname=os.environ["DB_NAME"],
                      user=os.environ["DB_USER"], password=os.environ["DB_PASSWORD"]) as c, c.cursor() as cur:
    cur.execute("UPDATE utilisateurs SET password_hash = %s WHERE username = %s", (h, user))
    if cur.rowcount != 1:
        sys.exit(f"Refuse : utilisateur {user} inconnu")
print(f"OK : {user} -> {h[:7]}... (bcrypt, cout {COUT}, sel aleatoire de 128 bits)")
