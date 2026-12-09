#!/bin/sh
# Arguments are passed separately by Process; never evaluated as shell source.
# Wait for normal application shutdown before LaunchServices opens the same bundle.
case "$1" in ''|*[!0-9]*|0|1) exit 64 ;; esac
[ -d "$2" ] && [ "${2##*.}" = app ] || exit 64
attempt=0
while /bin/kill -0 "$1" 2>/dev/null; do
    [ "$attempt" -lt 300 ] || exit 75
    /bin/sleep 0.1
    attempt=$((attempt + 1))
done
exec /usr/bin/open "$2"
