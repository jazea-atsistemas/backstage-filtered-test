# Source - https://stackoverflow.com/a/78783805
# Posted by sashok_bg, modified by community. See post 'Timeline' for change history
# Retrieved 2026-02-20, License - CC BY-SA 4.0

FROM pgvector/pgvector:pg15 AS builder

FROM bitnamilegacy/postgresql:15.4.0-debian-11-r10

COPY --from=builder /usr/lib/postgresql/15/lib/vector.so /opt/bitnami/postgresql/lib/
COPY --from=builder /usr/share/postgresql/15/extension/vector* /opt/bitnami/postgresql/share/extension/

