#!/bin/bash
# EFC – École Familiale Chrétienne : installe ou met à jour l'application
set -e
P=ecole-familiale-chretienne
mkdir -p ~/efc && cd ~/efc
if [ "$2" = "setup" ]; then
  firebase projects:list --non-interactive | grep -q " $P " || firebase projects:create $P --display-name "Ecole Familiale Chretienne" --non-interactive
  firebase apps:list WEB --project $P --non-interactive | grep -q "EFC" || firebase apps:create WEB "EFC" --project $P --non-interactive
  APPID=$(firebase apps:list WEB --project $P --non-interactive | grep EFC | grep -o '1:[0-9]*:web:[a-z0-9]*' | head -1)
  firebase apps:sdkconfig WEB $APPID --project $P --non-interactive > sdk.txt
  python3 -c "
import re,json;t=open('sdk.txt').read();i=t.find('{');j=t.rfind('}');c=json.loads(t[i:j+1]);json.dump(c,open('config.json','w'));print('CONFIG OK',c['projectId'])"
  firebase firestore:databases:create "(default)" --location=nam5 --project $P --non-interactive || echo "base déjà créée"
fi
curl -sL "https://raw.githubusercontent.com/salomonelvariste/gps-camion/$1/efc.tgz" | tar xz
if [ ! -d public/bible/ht ]; then if [ -d ~/efse/public/bible/ht ]; then mkdir -p public/bible && cp -r ~/efse/public/bible/. public/bible/; else python3 mkbible.py; fi; fi
python3 -c "
import json;c=json.load(open('config.json'));p='public/fb.js';s=open(p).read();s=s.replace('__CONFIG__',json.dumps(c));open(p,'w').write(s)"
firebase deploy --only hosting,firestore:rules --project $P --non-interactive
