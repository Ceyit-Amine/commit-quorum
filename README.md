# 09 · Commit quorum

Probe distributed SQL visibility across three nodes. **Passed.** [Demo and acceptance output](EVIDENCE.md)

[Implementation](cluster.sh) · [Acceptance source](cluster.sh) · [Portfolio](https://ceyit-amine.github.io/Portfolio/#portfolio)

## Architecture

~~~mermaid
flowchart LR
    N0["SQL client"] --> N1["Primary"] --> N2["Synchronous replicas"] --> N3["Reader"]
~~~

## Installation and usage

Use Docker Desktop in Linux container mode or a local Linux Docker engine. Review the Dockerfile and dependency sources before building. Containers are disposable. No host mounts or published ports are required. Run commands from this folder. 

### Windows PowerShell and Linux / WSL

~~~powershell
# Prepare once
docker build -t ep25-09 .

# Demo
docker run --rm --network none --memory 1g --cpus 2 ep25-09

# Acceptance
docker run --rm --network none --memory 1g --cpus 2 ep25-09
~~~

The demo has embedded checks and exits with an error on a mismatch. Each invocation uses a fresh container.

## Lab exercise

Read cluster.sh from base backup to remote_apply. Compare the rows printed by the two read-only servers after each transaction.

**Acceptance goal** — compare rollback and commit from other nodes. The execution record contains the commands, terminal output and exit codes.

## What I learned

Waiting for both standbys to apply WAL makes the visibility check meaningful. A rolled-back insert must never surface.

## Security and limitations

Three PostgreSQL processes share one disposable container and private Unix sockets. Trust authentication is confined to its temporary directory. This explores synchronous replication without toyDB Raft elections or sharding.

## Attribution

[erikgrinaker/toydb](https://github.com/erikgrinaker/toydb#readme) is the learning reference. This is an independent exercise with original source and fixtures. Upstream content remains under its own terms. See the [implementation reference](https://www.postgresql.org/docs/current/warm-standby.html).

## Verified Docker commands

Run in this directory using Linux containers. Runtime networking is disabled. The image tag is specific to this test run. Build it before using the homepage command.

~~~sh
docker build -t ep25-check-09:local .
docker run --rm --network none --memory 1g --cpus 2 ep25-check-09:local
docker run --rm --network none --memory 1g --cpus 2 ep25-check-09:local
~~~
