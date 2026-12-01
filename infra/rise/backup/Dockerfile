FROM postgres:16-alpine
RUN apk add --no-cache rclone age tzdata
COPY backup.sh restore-check.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/backup.sh /usr/local/bin/restore-check.sh \
 && echo "0 0 * * * /usr/local/bin/backup.sh >> /proc/1/fd/1 2>&1" > /etc/crontabs/root
# 00:00 UTC = 02:00 in Maputo
CMD ["crond", "-f", "-l", "8"]
