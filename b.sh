#!/bin/bash
# Classe Bonne Nouvelle : installe ou met à jour l'application (Firebase)
# Première fois :  curl -sL https://raw.githubusercontent.com/salomonelvariste/gps-camion/bonne-nouvelle/b.sh | bash -s bonne-nouvelle setup
# Mise à jour   :  curl -sL https://raw.githubusercontent.com/salomonelvariste/gps-camion/bonne-nouvelle/b.sh | bash -s bonne-nouvelle
set -e
BR=${1:-bonne-nouvelle}
mkdir -p ~/bn && cd ~/bn
if [ "$2" = "setup" ] || [ ! -f config.json ]; then
  P=""
  for C in classe-bonne-nouvelle classe-bonne-nouvelle-se bonne-nouvelle-elvariste; do
    if firebase projects:list --non-interactive | grep -q " $C "; then P=$C; break; fi
    if firebase projects:create $C --display-name "Classe Bonne Nouvelle" --non-interactive; then P=$C; break; fi
  done
  [ -n "$P" ] || { echo "Impossible de créer le projet Firebase"; exit 1; }
  echo "$P" > project.txt
  firebase apps:list WEB --project $P --non-interactive | grep -q "BonneNouvelle" || firebase apps:create WEB "BonneNouvelle" --project $P --non-interactive
  APPID=$(firebase apps:list WEB --project $P --non-interactive | grep BonneNouvelle | grep -o '1:[0-9]*:web:[a-z0-9]*' | head -1)
  firebase apps:sdkconfig WEB $APPID --project $P --non-interactive > sdk.txt
  python3 -c "
import json;t=open('sdk.txt').read();i=t.find('{');j=t.rfind('}');c=json.loads(t[i:j+1]);json.dump(c,open('config.json','w'));print('CONFIG OK',c['projectId'])"
  firebase firestore:databases:create "(default)" --location=nam5 --project $P --non-interactive || echo "base déjà créée"
fi
P=$(cat project.txt)
curl -sL "https://raw.githubusercontent.com/salomonelvariste/gps-camion/$BR/bn.tgz" | tar xz
if [ ! -d public/bible/fr ]; then
  if [ -d ~/efse/public/bible/fr ]; then mkdir -p public/bible && cp -r ~/efse/public/bible/. public/bible/; else python3 mkbible.py; fi
fi
python3 -c "
import json;c=json.load(open('config.json'));c['authDomain']=c['projectId']+'.web.app';p='public/fb.js';s=open(p).read();s=s.replace('__CONFIG__',json.dumps(c));open(p,'w').write(s)"
firebase deploy --only hosting,firestore:rules --project $P --non-interactive
echo ""
echo "✅ Classe Bonne Nouvelle en ligne : https://$P.web.app"
