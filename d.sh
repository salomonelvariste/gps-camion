#!/bin/bash
# Mise à jour de l'application EFSE : télécharge la version indiquée et la met en ligne
set -e
cd ~/efse
curl -sL "https://raw.githubusercontent.com/salomonelvariste/gps-camion/$1/efse.tgz" | tar xz
[ -d public/bible/fr ] || python3 mkbible.py
firebase deploy --only hosting,firestore:rules --project ecole-famille-elvariste --non-interactive
