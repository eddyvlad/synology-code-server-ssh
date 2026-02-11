# code-server-ssh

Dockerized `code-server` with SSH enabled so one environment supports both:
- browser-based editing (`code-server` web UI)
- desktop VS Code Remote Development over SSH

This pattern is useful when the host OS cannot run VS Code Server prerequisites reliably, but a container can.

## What this project provides

- LinuxServer `code-server` base image
- OpenSSH server inside the same container
- Key-based SSH auth (`PasswordAuthentication no`)
- Startup permission fix for `/config/.ssh` on NAS/USB-backed storage
- Helper script to manage `authorized_keys`

## Why SSH is included

`code-server` alone gives browser editing. Adding SSH allows local VS Code clients to attach to the same container using Remote-SSH, so you can switch between web and desktop workflows without duplicating environments.

## Common use cases

- Edit Home Assistant configuration files from browser or VS Code Remote-SSH.
- Maintain Docker Compose projects from the same environment.

## Project layout

- `docker-compose.yml`: runtime definition
- `Dockerfile`: extends LinuxServer image with OpenSSH
- `root/etc/cont-init.d/10-sshd`: ssh init and ownership setup
- `root/etc/services.d/sshd/run`: ssh daemon service
- `root/etc/services.d/ssh-perms/run`: one-time best-effort SSH perms fixer
- `scripts/ssh-keys.sh`: add/list/set SSH public keys
- `.env.example`: required environment variables

## Quick start

1. Copy env template:

```bash
cp .env.example .env
```

2. Edit `.env` values for your host paths and ports.

3. Start:

```bash
docker compose up -d --build
```

4. Add your public key:

```bash
scripts/ssh-keys.sh add --file ~/.ssh/id_ed25519.pub
```

5. Connect:

```bash
ssh -p <SSH_PORT> abc@<host>
```

6. Open web UI:

```text
http://<host>:<HOST_PORT>
```

## Password hashing

You can set plain-text `PASSWORD` / `SUDO_PASSWORD`, but hashed values are preferred.

### Web UI (`HASHED_PASSWORD`)

Generate an Argon2 hash:

```bash
echo -n "your-web-password" | npx argon2-cli -e
```

Put the output in `.env` as `HASHED_PASSWORD`.
If using Docker Compose, escape `$` as `$$`.

Source:
- https://coder.com/docs/code-server/FAQ#can-i-store-my-password-hashed
- https://docs.linuxserver.io/images/docker-code-server/

### Terminal sudo (`SUDO_PASSWORD_HASH`)

Generate a SHA-512 crypt hash:

```bash
printf '%s' "your-sudo-password" | openssl passwd -6 -stdin
```

Put the output in `.env` as `SUDO_PASSWORD_HASH`.
Format is `$type$salt$hashed`.

Source:
- https://docs.linuxserver.io/images/docker-code-server/

## VS Code Remote-SSH setup

Example `~/.ssh/config` entry:

```sshconfig
Host code-server
  HostName <host>
  User abc
  Port <SSH_PORT>
  IdentityFile ~/.ssh/id_ed25519
```

Then run:

```bash
ssh code-server
```

In VS Code, use **Remote-SSH: Connect to Host...** and pick `code-server`.

## Security notes

- SSH password auth is disabled.
- Keep `authorized_keys` minimal and rotate keys periodically.
- Do not commit `.env` with real hashes or host-specific paths.

## Collaboration

Issues and pull requests are welcome.

For changes, keep these constraints:
- preserve both web and SSH workflows
- avoid host-specific hardcoding in defaults
- keep secrets out of the repository

## License

MIT. See `LICENSE`.

## References

- https://github.com/coder/code-server
- https://hub.docker.com/r/linuxserver/code-server
