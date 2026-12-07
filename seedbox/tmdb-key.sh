#!/bin/sh
# Enregistre la cle TMDB (titres officiels francais) et verifie qu'elle marche.
#   sh tmdb-key.sh <cle>     enregistre puis teste
#   sh tmdb-key.sh --test    teste la cle deja enregistree
#   sh tmdb-key.sh --remove  desactive (titres tires des noms de fichiers)

set -eu

BASE="/media/sdt1/bibien/private/seedbox-manager"
KEY_FILE="$BASE/tmdb.key"
PYTHON=/usr/bin/python

case "${1:-}" in
    "")
        echo "Usage : sh tmdb-key.sh <clé TMDB> | --test | --remove" >&2
        exit 1
        ;;
    --remove)
        rm -f "$KEY_FILE"
        echo "Clé TMDB supprimée : les titres seront tirés des noms de fichiers."
        exit 0
        ;;
    --test)
        [ -f "$KEY_FILE" ] || { echo "Aucune clé TMDB enregistrée." >&2; exit 1; }
        ;;
    *)
        case "$1" in
            *[!A-Za-z0-9._-]*) echo "Clé invalide (caractères inattendus)." >&2; exit 1 ;;
        esac
        umask 077
        printf '%s\n' "$1" > "$KEY_FILE"
        echo "Clé TMDB enregistrée."
        ;;
esac

cd "$BASE"
"$PYTHON" - <<'EOF'
# -*- coding: utf-8 -*-
import sys
sys.path.insert(0, '.')
import organizer as o
try:
    results = o.tmdb_request('/search/movie', {'query': 'Le fabuleux destin d Amelie Poulain'})
except o.TmdbUnavailable as exc:
    sys.stdout.write((u'ECHEC : %s\n' % o.error_text(exc)).encode('utf-8')
                     if sys.version_info[0] < 3 else u'ECHEC : %s\n' % o.error_text(exc))
    sys.exit(1)
title = results[0]['title'] if results else u'(aucun résultat)'
message = u'Test TMDB OK : « %s »\n' % title
sys.stdout.write(message.encode('utf-8') if sys.version_info[0] < 3 else message)
EOF
