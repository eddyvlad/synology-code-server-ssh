FROM lscr.io/linuxserver/code-server:latest

RUN set -eu; \
    apt-get update; \
    apt-get install -y --no-install-recommends openssh-server bash; \
    rm -rf /var/lib/apt/lists/*

RUN mkdir -p /var/run/sshd /config/.ssh; \
    chmod 700 /config/.ssh; \
    touch /config/.ssh/authorized_keys; \
    chmod 600 /config/.ssh/authorized_keys; \
    if [ -f /etc/ssh/sshd_config ]; then \
      sed -ri 's/^#?PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config || true; \
      sed -ri 's/^#?ChallengeResponseAuthentication.*/ChallengeResponseAuthentication no/' /etc/ssh/sshd_config || true; \
      sed -ri 's/^#?UsePAM.*/UsePAM no/' /etc/ssh/sshd_config || true; \
    fi; \
    { \
      echo "PubkeyAuthentication yes"; \
      echo "AuthorizedKeysFile /config/.ssh/authorized_keys"; \
      echo "StrictModes yes"; \
      echo "PermitRootLogin no"; \
      echo "AllowUsers abc"; \
    } >> /etc/ssh/sshd_config

COPY root/ /
