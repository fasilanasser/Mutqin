import sqlite3, json, sys

src, out = sys.argv[1], sys.argv[2]

con = sqlite3.connect(src)
cur = con.cursor()

cur.execute("SELECT name FROM sqlite_master WHERE type='table'")
tables = [r[0] for r in cur.fetchall()]

result = {}
for t in tables:
    cur.execute(f"SELECT * FROM {t}")
    cols = [d[0] for d in cur.description]
    result[t] = [dict(zip(cols, row)) for row in cur.fetchall()]

with open(out, "w", encoding="utf-8") as f:
    json.dump(result, f, ensure_ascii=False)

print("tables found:", tables)
print("wrote:", out)
