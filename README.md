# snmp2iec104

Gateway from SNMP (v1/v2c/v3, polling and traps) to IEC 60870-5-104, built on
Erlang/OTP and [erl60870](https://github.com/Hoernchen20/erl60870).

The [user guide](docs/README.md) explains every page of the web UI, with
examples (e.g. how to add a profile, a device or an IEC server).
[docs/DESIGN.md](docs/DESIGN.md) describes the architecture.

- [Installation on Debian](#installation-on-debian): run it as a systemd
  service, without Docker
- [Try it with Docker](#try-it-with-docker): test setup with a demo SNMP agent
- [Development](#development): build and run from source

## Installation on Debian

Each [release](https://github.com/Hoernchen20/snmp2iec104/releases) has a
self-contained tarball for amd64 (`x86_64`) and arm64 (`aarch64`). It includes
the Erlang runtime, so Erlang does not have to be installed. It needs
**Debian 13 (trixie)** or a distribution with at least the same glibc and
OpenSSL 3 versions; Debian 12 and Ubuntu 24.04 are too old.

The steps below use this layout, which keeps configuration and data out of
the program directory:

| Path | Content |
|---|---|
| `/opt/snmp2iec104-X.Y.Z` | the unpacked release; `/opt/snmp2iec104` links to the version in use |
| `/etc/snmp2iec104` | `sys.config`, `vm.args` and `secret.key` |
| `/var/lib/snmp2iec104` | database (configuration, users, audit log), SNMP state, MIB cache |

### 1. Download and unpack

```sh
VERSION=0.1.0      # the release to install
TARBALL=snmp2iec104-$VERSION-trixie-$(uname -m).tar.gz
URL=https://github.com/Hoernchen20/snmp2iec104/releases/download/v$VERSION

sudo apt-get update
sudo apt-get install -y curl ca-certificates libssl3t64 libtinfo6 libstdc++6
curl -fL --remote-name-all "$URL/$TARBALL" "$URL/SHA256SUMS"
sha256sum -c --ignore-missing SHA256SUMS

sudo mkdir -p "/opt/snmp2iec104-$VERSION"
sudo tar -xzf "$TARBALL" -C "/opt/snmp2iec104-$VERSION"
sudo ln -sfn "/opt/snmp2iec104-$VERSION" /opt/snmp2iec104
```

### 2. Create the user and the configuration

```sh
sudo useradd --system --home-dir /var/lib/snmp2iec104 --shell /usr/sbin/nologin snmp2iec104
sudo install -d -m 0750 -g snmp2iec104 /etc/snmp2iec104

sudo tee /etc/snmp2iec104/sys.config >/dev/null <<'EOF'
[
    {kernel, [{logger_level, info}]},
    {mnesia, [{dir, "/var/lib/snmp2iec104/mnesia"}]},
    {s2i_core, [{secret_key_file, "/etc/snmp2iec104/secret.key"}]},
    {s2i_snmp, [
        {dir, "/var/lib/snmp2iec104/snmp"},
        {ip, "0.0.0.0"},
        {port, 162}
    ]},
    {s2i_web, [
        {initial_password_file, "/var/lib/snmp2iec104/initial_admin_password"},
        {http, [{ip, "127.0.0.1"}, {port, 8080}]}
        %% ,{https, [{ip, "0.0.0.0"}, {port, 8443},
        %%           {certfile, "/etc/snmp2iec104/web.crt"},
        %%           {keyfile, "/etc/snmp2iec104/web.key"}]}
    ]}
].
EOF

# node name and a random Erlang cookie
sudo tee /etc/snmp2iec104/vm.args >/dev/null <<EOF
-sname snmp2iec104@localhost
-setcookie $(head -c 24 /dev/urandom | base64 | tr -d '/+=')
-kernel inet_dist_use_interface {127,0,0,1}
+K true
+A 30
EOF

# key that encrypts the stored SNMP secrets
head -c 32 /dev/urandom | base64 | sudo tee /etc/snmp2iec104/secret.key >/dev/null

sudo chown root:snmp2iec104 /etc/snmp2iec104/sys.config /etc/snmp2iec104/vm.args
sudo chmod 0640 /etc/snmp2iec104/sys.config /etc/snmp2iec104/vm.args
sudo chown snmp2iec104: /etc/snmp2iec104/secret.key
sudo chmod 0600 /etc/snmp2iec104/secret.key
```

Do not change the node name (`-sname`) later: the database is bound to it.

### 3. Create and start the service

```sh
sudo tee /etc/systemd/system/snmp2iec104.service >/dev/null <<'EOF'
[Unit]
Description=SNMP to IEC 60870-5-104 gateway
After=network-online.target
Wants=network-online.target

[Service]
User=snmp2iec104
Environment=LANG=C.UTF-8
Environment=ERL_EPMD_ADDRESS=127.0.0.1
Environment=ERL_CRASH_DUMP=/var/lib/snmp2iec104/erl_crash.dump
Environment=RELX_CONFIG_PATH=/etc/snmp2iec104/sys.config
Environment=VMARGS_PATH=/etc/snmp2iec104/vm.args
ExecStart=/opt/snmp2iec104/bin/snmp2iec104 foreground
Restart=on-failure
RestartSec=5
StateDirectory=snmp2iec104
StateDirectoryMode=0750
# UDP port 162 (SNMP traps) without root
AmbientCapabilities=CAP_NET_BIND_SERVICE
CapabilityBoundingSet=CAP_NET_BIND_SERVICE
NoNewPrivileges=true
ProtectSystem=strict
ProtectHome=true
PrivateTmp=true

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable --now snmp2iec104
```

### 4. Log in

The first start takes a few seconds. It creates the user `admin` with a random
password, which must be changed on the first login:

```sh
sudo cat /var/lib/snmp2iec104/initial_admin_password
```

The web UI listens on <http://127.0.0.1:8080>, on the machine itself only. From
another machine, use an SSH tunnel (`ssh -L 8080:127.0.0.1:8080 <host>`) or
enable HTTPS: put a certificate and its key into `/etc/snmp2iec104`, readable
for the group `snmp2iec104`, uncomment the `https` lines in `sys.config` and
restart the service.

| Port | Use | Set in |
|---|---|---|
| 162/udp | SNMP traps and informs | `sys.config` |
| 2404/tcp (default) | IEC 104, one port per IEC server | web UI |
| 8080/tcp, 8443/tcp | web UI and REST API (HTTP, HTTPS) | `sys.config` |

Open the ones you need in the firewall. If port 162 is already taken (e.g. by
`snmptrapd`), change `port` in `sys.config`.

### Operation

```sh
sudo systemctl restart snmp2iec104      # after changes in /etc/snmp2iec104
sudo journalctl -u snmp2iec104 -f       # logs
```

**Backup:** stop the service and save `/var/lib/snmp2iec104` and
`/etc/snmp2iec104`. Keep `secret.key` in a separate, safe place: without it
the stored SNMP communities and passwords cannot be decrypted.

**Upgrade:** make a backup, repeat step 1 with the new version and restart the
service. Configuration and data stay in place. Delete the old
`/opt/snmp2iec104-X.Y.Z` directory when you no longer need it.

## Try it with Docker

Needs only Docker with Compose v2; everything else is built in the image.

```sh
git clone https://github.com/Hoernchen20/snmp2iec104.git
cd snmp2iec104
docker compose up --build -d      # first build takes a few minutes
```

Open <http://localhost:8080> and log in as `admin` / `changeme` (you are asked
for a new password). The stack also runs a demo SNMP agent (net-snmp, host
`demo-agent`, v2c community `public`, v3 user `demo` with SHA/AES and
passphrase `demopassword`).

For a ready-made setup, import [docker/demo/config.json](docker/demo/config.json)
on the Configuration page (Backup → Import), then Activate. It contains:

- IEC server `scada`: IEC 104 on port 2404, common address 1
- profile `net-snmp-host` and device `demo-agent`:

  | IOA | Point | Source |
  |---|---|---|
  | 1000 | `M_ME_TF_1` uptime in s | `sysUpTime.0` |
  | 1001 | `M_ME_TF_1` 1 min load | `laLoadInt.1` / 100 |
  | 1010 / 1020 | `M_SP_TB_1` interface up (`lo` / `eth0`) | `ifOperStatus`, `linkDown` / `linkUp` traps |
  | 1011 / 1021 | `M_ME_TF_1` received bytes/s (`lo` / `eth0`) | `ifInOctets` (rate) |

Connect an IEC 104 master (e.g. QTester104) to `127.0.0.1:2404`, common
address 1. To send traps from the demo agent:

```sh
docker compose exec demo-agent send-traps down 2   # linkDown for ifIndex 2 (eth0)
docker compose exec demo-agent send-traps up 2     # also: cold, inform
```

The polls every 5 s read the real interface state again, so a `linkDown`
shows up in the live debugging view and in the IEC 104 events, but does not
last.

| Port (host) | Container | Variable |
|---|---|---|
| 8080/tcp web UI and REST API | 8080 | `S2I_HTTP_PORT` |
| 2404/tcp IEC 104 | 2404 | `S2I_IEC_PORT` |
| 1162/udp SNMP traps and informs | 162 | `S2I_TRAP_PORT` |

All ports are published on `127.0.0.1` only. To reach the gateway from
other machines (real devices, an IEC 104 master on the network), set
`S2I_BIND=0.0.0.0` and send traps to port 1162 of the host (or set
`S2I_TRAP_PORT=162`). Put these variables in a `.env` file next to
`compose.yaml`. An IEC server configured in the UI must listen on port 2404
in the container, which is the default. To publish more servers, add ports to
`compose.yaml`.

The configuration, users and the MIB cache are kept in the volume `data`, and
the key for the stored SNMP secrets in the volume `etc`.
`docker compose down -v` deletes both and starts from scratch, including
the initial `changeme` password. Logs: `docker compose logs -f gateway`;
Erlang shell: `docker compose exec gateway bin/snmp2iec104 remote_console`.

## Releases

Pushing a tag `vX.Y.Z` (equal to the release version in `rebar.config`) runs
the [release workflow](.github/workflows/release.yml): the CI checks, then the
[Dockerfile](Dockerfile) natively on amd64 and arm64. It publishes:

- the image `ghcr.io/hoernchen20/snmp2iec104:X.Y.Z` (also `X.Y` and `latest`)
- a GitHub release with `snmp2iec104-X.Y.Z-<debian>-<arch>.tar.gz` and
  `SHA256SUMS`: the self-contained release, ERTS included, for that Debian
  release or newer, see [Installation on Debian](#installation-on-debian)

The same build runs locally: `docker build -t snmp2iec104 .` for the image,
and `docker buildx build --target artifact -o dist .` for the tarball.

## Layout

| App | Role |
|---|---|
| `snmp2iec104` | application entry point, root supervisor `s2i_sup` |
| `s2i_core` | config model, validation, transforms, routing (library) |
| `s2i_snmp` | SNMP manager side: snmpm, one process per device (polling, traps), MIB library (library) |
| `s2i_iec` | IEC 104 server side on top of erl60870 (library) |
| `s2i_web` | REST API, web UI, WebSocket debugging (library) |
| `frontend/` | React + TypeScript source of the web UI, built into `apps/s2i_web/priv/www` |
| `Dockerfile`, `compose.yaml`, `docker/` | image and release build, test setup with a demo SNMP agent |

## Development

Requires Erlang/OTP 27 or newer and rebar3.

```sh
rebar3 compile
rebar3 check      # compile + eunit + xref + dialyzer
rebar3 ct         # common_test suites (run on their own)
rebar3 shell      # boots the gateway
rebar3 release    # builds _build/default/rel/snmp2iec104 (dev mode, uses the local OTP)
rebar3 as prod release   # self-contained release with ERTS (what the Dockerfile builds)
```

The SNMP manager listens on UDP 162 (the trap port) by default, which needs
`CAP_NET_BIND_SERVICE` or a port redirect. As an unprivileged user, set
`s2i_snmp` `port` in `config/sys.config` or override it on start, e.g.
`ERL_FLAGS="-s2i_snmp port 1162" rebar3 shell`.

The web UI and the REST API listen on `http://127.0.0.1:8080` (UI) and
`/api/v1` (`s2i_web` `http` / `https` in `config/sys.config`). On the first start an `admin` user is
created; its password comes from `S2I_ADMIN_PASSWORD`, `s2i_web`
`admin_password`, or is generated into `data/initial_admin_password`, and
must be changed on the first login:

```sh
curl -c jar -H 'X-Requested-With: curl' -H 'content-type: application/json' \
     -d '{"username":"admin","password":"..."}' http://127.0.0.1:8080/api/v1/login
curl -b jar -H 'X-Requested-With: curl' -H 'content-type: application/json' \
     -d '{"current_password":"...","new_password":"..."}' http://127.0.0.1:8080/api/v1/me/password
curl -b jar http://127.0.0.1:8080/api/v1/status
```

### Web UI

The UI is a separate build (Node.js 20 or newer); the gateway serves the
result from `apps/s2i_web/priv/www` (not committed). Build it before
`rebar3 release`:

```sh
cd frontend
npm ci
npm run build     # typecheck + production build into apps/s2i_web/priv/www
npm test          # Vitest + React Testing Library
npm run dev       # dev server on :5173, proxies /api and /ws to 127.0.0.1:8080
npm run gen:api   # regenerate src/api/schema.d.ts after API changes (needs rebar3 compile)
```

Pages: status (devices, IEC servers and their redundancy groups), devices /
profiles / IEC servers (forms generated from the API schemas, or raw JSON),
configuration (staged changes, validate, activate, versions and rollback,
export / import, audit log), live debugging, SNMP GET / walk, MIBs, users.

Live debugging uses the WebSocket `/ws` (session cookie, same origin):
values of a device (raw SNMP value → IEC point) or of an IEC server, the SNMP
request/response trace of a device, received traps (also unmatched or from
unknown agents), IEC connections and redundancy groups, and the gateway log.

### MIBs

The gateway works on numeric OIDs; MIBs only give them names in the UI. Upload
MIB files on the MIBs page (or `POST /api/v1/mibs` with
`{"sources": ["<file text>", ...]}`), in any order: each module is compiled
with OTP's `snmpc` once the modules it imports are there. Modules that fail to
compile are listed with the compiler's message. Built in are the MIBs that
ship with OTP (`SNMPv2-MIB`, `RFC1213-MIB`, …) and some 320 standard IETF and
IANA MIBs (`IF-MIB`, `ENTITY-MIB`, `UPS-MIB`, `HOST-RESOURCES-MIB`, …, see
[apps/s2i_snmp/priv/mibs/README.md](apps/s2i_snmp/priv/mibs/README.md); license:
[LICENSE.md](apps/s2i_snmp/priv/mibs/LICENSE.md)), so
vendor MIBs usually find their imports; they are compiled on the first start
(a few seconds). Uploading a module of the same name replaces a bundled one
until it is deleted. Compiled modules are cached in
`data/snmp/mibs` (`s2i_snmp` `mib_dir`); the sources are stored in Mnesia but
are not part of configuration exports.

## License

snmp2iec104 is licensed under the [Apache License 2.0](LICENSE).

The bundled standard MIB modules in `apps/s2i_snmp/priv/mibs` are not
covered by it: they come from IETF RFCs and IANA and are licensed by the
IETF Trust under the BSD License, see
[apps/s2i_snmp/priv/mibs/LICENSE.md](apps/s2i_snmp/priv/mibs/LICENSE.md)
for the notice and the source of each module. The release tarball and the
Docker image include the license texts of all third-party components
(Erlang/OTP, cowboy, ranch, erl60870, the web UI packages and the MIBs), see
[THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).
