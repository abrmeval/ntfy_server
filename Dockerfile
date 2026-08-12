FROM binwiederhier/ntfy:latest

COPY server.yml /etc/ntfy/server.yml
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]