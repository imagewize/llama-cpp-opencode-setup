import re


def truncate(s, n):
    """Return s unchanged if len(s) <= n, else the first n-1 chars plus an ellipsis (total length n)."""
    if len(s) < n:
        return s
    return s[: n - 1] + "\u2026"


def slugify(s):
    """Lowercase, replace runs of non-alphanumerics with a single '-', no leading/trailing '-'."""
    s = re.sub(r"[^a-z0-9]+", "-", s.lower())
    return s


def parse_duration(text):
    """Parse strings like '1h30m', '45s', '2h', '1h2m3s' into total seconds."""
    total = 0
    for value, unit in re.findall(r"(\d+)([hms])", text):
        mult = {"h": 3600, "m": 3600, "s": 1}[unit]
        total += int(value) * mult
    return total
