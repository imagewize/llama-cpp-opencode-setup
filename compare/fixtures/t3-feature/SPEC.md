# LRUCache (implement in lru.py)

`LRUCache(capacity)` - least-recently-used cache.

- `capacity` must be a positive int, otherwise raise `ValueError`.
- `put(key, value)`: insert or update. Marks the key most recently used. If the cache is over capacity afterwards, evict the least recently used key.
- `get(key, default=None)`: return the value (marks key most recently used) or `default` if missing.
- `peek(key, default=None)`: like `get` but does NOT change recency and does NOT count in stats.
- `__len__`, `__contains__` (does not change recency or stats).
- `stats()` returns `{"hits": int, "misses": int}` counting only `get` calls.
- `keys()` returns keys ordered from least to most recently used.
- No third-party packages.
