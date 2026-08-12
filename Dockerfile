FROM binwiederhier/ntfy:latest

COPY server.yml /etc/ntfy/server.yml
COPY entrypoint-auto-provision.sh /entrypoint-auto-provision.sh
RUN chmod +x /entrypoint-auto-provision.sh

ENTRYPOINT ["/entrypoint-auto-provision.sh"]