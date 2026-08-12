import sqlite3, sys, os

db_path = os.path.join(os.environ.get('TEMP', ''), 'absenku.db')
conn = sqlite3.connect(db_path)
cur = conn.cursor()

table = sys.argv[1] if len(sys.argv) > 1 else None

if table:
    cur.execute(f'SELECT * FROM {table}')
    rows = cur.fetchall()
    cols = [d[0] for d in cur.description]
    print('\t'.join(cols))
    print('-' * 60)
    for r in rows:
        print('\t'.join(str(x) for x in r))
else:
    cur.execute("SELECT name FROM sqlite_master WHERE type='table'")
    print('Tables:', [r[0] for r in cur.fetchall()])

conn.close()
