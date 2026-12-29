#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
docker compose run --rm opa test -v /rules /tests
docker compose up -d
url=http://127.0.0.1:8181
curl -fsS --retry 15 --retry-connrefused --retry-delay 1 "$url/health"
decide() {
  curl -fsS -H 'Content-Type: application/json' --data-binary "@$1.json" "$url/v1/data/lab/roles/allow" |
    python3 -c 'import sys,json; v=json.load(sys.stdin)["result"]; print(sys.argv[1],v); assert v is (sys.argv[1]=="valid")' "$1"
}
decide valid
decide invalid
python3 - <<'PY'
import json, urllib.request
roles=json.load(open('../lab1/roles/opensearch/files/roles.json'))
for name,role in roles.items():
    payload=json.dumps({'input':dict(name=name,role=role)}).encode()
    req=urllib.request.Request('http://127.0.0.1:8181/v1/data/lab/roles/allow',payload,{'Content-Type':'application/json'})
    assert json.load(urllib.request.urlopen(req))['result'] is True
    print(name, 'OK')
PY
