FROM mirror.gcr.io/library/redis:8.2-alpine

# The upstream tag picks up Alpine's security fixes only when it is rebuilt. Install them now. The
# build fails if the upgrade ever changes the server release.
#
# The upgrade must leave every user and group as it was, and redis must keep 999:1000,
# the IDs that own what it writes to its volumes. A package that adds a system user shifts the
# IDs of every user created after it, so the build fails if the user list changes.
# An upgraded busybox adds a klogd user (100:101); nothing here runs klogd, so the upgrade
# removes it again.
RUN ids_before="$(cat /etc/passwd /etc/group | cksum)" && \
  apk --no-cache upgrade && \
  (deluser klogd 2>/dev/null; delgroup klogd 2>/dev/null; true) && \
  [ "$(cat /etc/passwd /etc/group | cksum)" = "$ids_before" ] && \
  [ "$(id -u redis):$(id -g redis)" = "999:1000" ] && \
  redis-server --version | grep -q ' v=8\.2\.'

ARG BUILD_DATE
ARG VCS_REF
ARG VERSION
LABEL org.opencontainers.image.authors="UNB Libraries <libsupport@unb.ca>" \
  org.opencontainers.image.created="$BUILD_DATE" \
  org.opencontainers.image.description="redis:8.2-alpine with the distribution's current security updates." \
  org.opencontainers.image.licenses="RSALv2 OR SSPLv1 OR AGPLv3" \
  org.opencontainers.image.revision="$VCS_REF" \
  org.opencontainers.image.source="https://github.com/unb-libraries/docker-redis" \
  org.opencontainers.image.title="redis" \
  org.opencontainers.image.url="https://github.com/unb-libraries/docker-redis" \
  org.opencontainers.image.vendor="University of New Brunswick Libraries" \
  org.opencontainers.image.version="$VERSION"
