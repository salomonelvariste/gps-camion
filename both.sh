#!/bin/bash
# met à jour les deux applications (EFSE et EFC)
curl -sL "https://raw.githubusercontent.com/salomonelvariste/gps-camion/$1/d.sh" | bash -s $1
curl -sL "https://raw.githubusercontent.com/salomonelvariste/gps-camion/$1/e.sh" | bash -s $1
