#!/bin/bash
# Bibliothèque d'écoute : remplace seulement la page (index.html) et met en ligne. Tous les autres fichiers restent.
set -e
cd ~/biblio
cp public/index.html ~/biblio-index-avant-ecoute-libre.html
curl -sL "https://raw.githubusercontent.com/salomonelvariste/gps-camion/biblio/index.html" -o /tmp/bib-new.html
grep -q "biblio-owner-free" /tmp/bib-new.html || { echo "Fichier incomplet, rien n'a changé"; exit 1; }
cp /tmp/bib-new.html public/index.html
if [ -f .firebaserc ]; then firebase deploy --only hosting --non-interactive; else firebase deploy --only hosting --project bibliotheque-d-ecoute --non-interactive; fi
echo "✅ Bibliothèque d'écoute en ligne (ancienne page gardée : ~/biblio-index-avant-ecoute-libre.html)"
