FROM postgres:17-bookworm
COPY cluster.sh /lab.sh
USER postgres
ENTRYPOINT ["bash","/lab.sh"]
