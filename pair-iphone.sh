#!/bin/sh
# Pair the Rex for iOS app with this machine's Rex server (no account, VPN or open port).
#   ./pair-iphone.sh open [NAME]   open a 5-minute pairing window, write pair-qr.png and show a QR here
#   ./pair-iphone.sh status        show any pending request (with its 6-digit code) and paired devices
#   ./pair-iphone.sh confirm       confirm the pending request (only if the iPhone shows the same code)
#   ./pair-iphone.sh reject | close
set -eu
export PATH="$HOME/.local/bin:$PATH"
DIR=$(cd "$(dirname "$0")" && pwd)
PY="$DIR/.venv/bin/python"

rex server status >/dev/null 2>&1 || rex server start

status() { rex api call server.status | "$PY" -I -c '
import json,sys
p=json.load(sys.stdin).get("pairing",{})
print("pairing state:", p.get("state"), "| open until:", p.get("open_until","-"))
if p.get("error"): print("error:", p["error"])
r=p.get("request")
if r: print("REQUEST from %r  code %s  id %s" % (r.get("name"), r["code"], r["device_id"]))
for d in p.get("devices") or []: print("paired:", d.get("name"), d["id"][:20], "connected" if d.get("connected") else "")
'; }

case "${1:-status}" in
open)
	NAME=${2:-$(hostname | cut -c1-20)}
	LINK=$(rex api call server.pairing.open "{\"name\":\"$NAME\"}" | "$PY" -I -c 'import json,sys;print(json.load(sys.stdin)["link"])')
	"$PY" -I - "$LINK" "$DIR/pair-qr.png" <<'EOF'
import sys, qrcode
link, out = sys.argv[1], sys.argv[2]
qrcode.make(link).save(out)
q = qrcode.QRCode(border=1); q.add_data(link); q.print_ascii(invert=True)
EOF
	echo "QR saved to $DIR/pair-qr.png (valid ~5 min). Scan it with the iPhone camera or in Rex."
	echo "Then run: $0 status   and   $0 confirm   once the codes match." ;;
status) status ;;
confirm)
	ID=$(rex api call server.status | "$PY" -I -c 'import json,sys;r=json.load(sys.stdin).get("pairing",{}).get("request");print(r["device_id"] if r else "")')
	[ -n "$ID" ] || { echo "no device is waiting to pair"; exit 1; }
	rex api call server.pairing.confirm "{\"device_id\":\"$ID\"}" >/dev/null && echo "confirmed"; status ;;
reject)
	ID=$(rex api call server.status | "$PY" -I -c 'import json,sys;r=json.load(sys.stdin).get("pairing",{}).get("request");print(r["device_id"] if r else "")')
	rex api call server.pairing.reject "{\"device_id\":\"$ID\"}" >/dev/null && echo rejected ;;
close) rex api call server.pairing.close >/dev/null && echo closed; status ;;
*) sed -n 2,6p "$0" ;;
esac
