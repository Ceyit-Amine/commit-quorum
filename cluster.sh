set -euo pipefail
root=$(mktemp -d)
export PGHOST="$root" PGDATABASE=postgres PGPORT=5541
trap 'for node in primary east west; do pg_ctl -D "$root/$node" -m immediate stop >/dev/null 2>&1 || true; done' EXIT
initdb -D "$root/primary" -A trust >/dev/null
start() {
    pg_ctl -D "$root/$1" -l "$root/$1.log" -o "-p $2 -k $root -c listen_addresses=''" -w start
}
start primary 5541
port=5541
for node in east west; do
    port=$((port+1))
    pg_basebackup -D "$root/$node" -X stream
    touch "$root/$node/standby.signal"
    echo "primary_conninfo = 'host=$root port=5541 user=postgres application_name=$node'" >> "$root/$node/postgresql.auto.conf"
    start "$node" "$port"
done
sql() { psql -X -v ON_ERROR_STOP=1 -qAt -p "$1" -c "$2"; }
for attempt in {1..40}; do
    if [[ $(sql 5541 "SELECT count(*) FROM pg_stat_replication WHERE state='streaming'") == 2 ]]; then break; fi
    sleep .25
done
[[ $(sql 5541 "SELECT count(*) FROM pg_stat_replication WHERE state='streaming'") == 2 ]]
echo "synchronous_standby_names = 'FIRST 2 (east, west)'" >> "$root/primary/postgresql.conf"
pg_ctl -D "$root/primary" reload
for attempt in {1..40}; do
    if [[ $(sql 5541 "SELECT count(*) FROM pg_stat_replication WHERE sync_state='sync'") == 2 ]]; then break; fi
    sleep .25
done
[[ $(sql 5541 "SELECT count(*) FROM pg_stat_replication WHERE sync_state='sync'") == 2 ]]
sql 5541 "SET synchronous_commit='remote_apply'; CREATE TABLE ledger(id int primary key);"
sql 5541 "BEGIN; INSERT INTO ledger VALUES (11); ROLLBACK;"
for p in 5542 5543; do
    [[ $(sql "$p" 'SELECT pg_is_in_recovery()') == t ]]
    [[ $(sql "$p" 'SELECT count(*) FROM ledger') == 0 ]]
    echo "node $p rollback invisible"
done
sql 5541 "BEGIN; SET LOCAL synchronous_commit='remote_apply'; INSERT INTO ledger VALUES (22); COMMIT;"
for p in 5541 5542 5543; do
    result=$(sql "$p" 'SELECT id FROM ledger')
    echo "node $p committed rows: $result"
    [[ $result == 22 ]]
done
