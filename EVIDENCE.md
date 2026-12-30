# Lab 09 execution

UTC 2026-12-30T16:30:03.380532+00:00

## Build

~~~text
$ docker build --progress=plain -t ep25-check-09:local .
Build finished. See image ID below.
Exit 0
~~~

## Image

~~~text
$ docker image inspect ep25-check-09:local --format {{.Id}}
sha256:713889305b9fd2fc5bf5fa4a7de16b7d18439ff2f28a0ddb313806dad297654b
Exit 0
~~~

## Demo

~~~text
$ docker run --rm --network none --memory 1g --cpus 2 ep25-check-09:local
waiting for server to start.... done
server started
waiting for server to start.... done
server started
waiting for server to start.... done
server started
server signaled
node 5542 rollback invisible
node 5543 rollback invisible
node 5541 committed rows: 22
node 5542 committed rows: 22
node 5543 committed rows: 22
Exit 0
~~~

## Acceptance

~~~text
$ docker run --rm --network none --memory 1g --cpus 2 ep25-check-09:local
waiting for server to start.... done
server started
waiting for server to start.... done
server started
waiting for server to start.... done
server started
server signaled
node 5542 rollback invisible
node 5543 rollback invisible
node 5541 committed rows: 22
node 5542 committed rows: 22
node 5543 committed rows: 22
Exit 0
~~~
