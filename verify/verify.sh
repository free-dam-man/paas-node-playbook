#!/usr/bin/env bash
# Generic node verification template.
#
# Dials generate_204 three times through YOUR node (via a local client that
# is already configured to use it, exposed as a SOCKS5/HTTP proxy), then
# checks the exit IP's country against the expected one.
#
# Usage:
#   PROXY="socks5h://127.0.0.1:<LOCAL_PROXY_PORT>" \
#   EXPECTED_COUNTRY="<ISO_CODE>" \
#   ./verify.sh
#
# Or pass as args:  ./verify.sh <proxy_url> <expected_country_iso>
# Exit code 0 = alive and exit country matches; 1 = failed.
set -u

PROXY="${1:-${PROXY:-}}"
EXPECTED="${2:-${EXPECTED_COUNTRY:-}}"

if [ -z "$PROXY" ] || [ -z "$EXPECTED" ]; then
  echo "usage: PROXY=<proxy_url> EXPECTED_COUNTRY=<ISO> $0" >&2
  exit 2
fi

fail=0

echo "== generate_204 x3 via $PROXY =="
for i in 1 2 3; do
  code=$(curl -s -o /dev/null -w '%{http_code}' --max-time 15 -x "$PROXY" \
           https://www.google.com/generate_204)
  echo "sample $i: HTTP $code"
  [ "$code" = "204" ] || fail=1
done

echo "== exit check =="
info=$(curl -s --max-time 15 -x "$PROXY" https://ipinfo.io/json)
echo "$info"
country=$(printf '%s' "$info" | sed -n 's/.*"country":[[:space:]]*"\([A-Z][A-Z]\)".*/\1/p')
if [ "$country" = "$EXPECTED" ]; then
  echo "exit country OK: $country"
else
  echo "exit country MISMATCH: got '$country', expected '$EXPECTED'"
  fail=1
fi

[ "$fail" -eq 0 ] && echo "RESULT: ALIVE" || echo "RESULT: FAILED"
exit "$fail"
