"""Stage authorized JSONL records, without publishing."""
import argparse
import json
import os
from pathlib import Path

def main():
    import psycopg
    from psycopg.types.json import Jsonb
    parser = argparse.ArgumentParser()
    parser.add_argument('source')
    parser.add_argument('file', type=Path)
    args = parser.parse_args()
    with psycopg.connect(os.environ['DATABASE_URL']) as conn, conn.cursor() as cur:
        cur.execute("SELECT id FROM catalogue.data_source WHERE code=%s AND permission_status='APPROVED' FOR SHARE", (args.source,))
        source = cur.fetchone()
        if not source:
            raise SystemExit('Source is not approved for ingestion')
        count = 0
        with args.file.open(encoding='utf-8') as f:
            for line in f:
                if not line.strip():
                    continue
                record = json.loads(line)
                key = record['external_key']
                if not isinstance(key, str) or not key.strip():
                    raise ValueError('external_key must be a nonempty string')
                cur.execute('INSERT INTO catalogue.source_record(source_id,external_key,source_url,payload) VALUES (%s,%s,%s,%s)', (source[0], key, record.get('source_url'), Jsonb(record['payload'])))
                count += 1
    print(f'Staged {count} records; no publication performed')

if __name__ == '__main__':
    main()
