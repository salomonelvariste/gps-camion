#!/bin/bash
# Bibliothèque d'écoute : remplace seulement la page (index.html) et met en ligne. Tous les autres fichiers restent.
set -e
cd ~/biblio
B=~/biblio-index-avant-$(date +%Y%m%d-%H%M).html; cp public/index.html $B
curl -sL "https://raw.githubusercontent.com/salomonelvariste/gps-camion/biblio/index.html" -o /tmp/bib-new.html
grep -q "lecture fluide" /tmp/bib-new.html || { echo "Fichier incomplet, rien n'a changé"; exit 1; }
cp /tmp/bib-new.html public/index.html
if [ -f .firebaserc ]; then firebase deploy --only hosting --non-interactive; else firebase deploy --only hosting --project bibliotheque-d-ecoute --non-interactive; fi
echo "✅ Bibliothèque d'écoute en ligne (ancienne page gardée : $B)"
