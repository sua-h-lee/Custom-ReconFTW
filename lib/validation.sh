# Reads URLs from stdin, prints only those whose host is exactly $1.
function filter_in_scope_urls() {
    python3 -c '
import sys
from urllib.parse import urlsplit

domain = sys.argv[1].rstrip(".").lower()
for raw in sys.stdin:
    url = raw.strip()
    try:
        parsed = urlsplit(url)
    except ValueError:
        continue
    if parsed.scheme not in ("http", "https"):
        continue
    if parsed.username is not None or parsed.password is not None:
        continue
    host = (parsed.hostname or "").rstrip(".").lower()
    if host == domain:
        print(url)
' "$1"
}
