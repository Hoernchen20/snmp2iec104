# IEC servers

An IEC server is an IEC 60870-5-104 controlled station (slave) that SCADA
masters connect to. The gateway can run several servers, e.g. one per SCADA
system or one plain TCP and one TLS. Which device values a server provides is
set in the devices (*Targets*), not here.

The list shows each server's transport, common addresses, redundancy mode and
state. Create a server with *New name* + *New IEC server*.

## Fields

| Field | Default | Meaning |
|---|---|---|
| Name `*` | | Unique name; used by devices in *Targets* and *Comm status* |
| Description | | Free text |
| Transport `*` | | How masters connect, see below |
| Common addresses `*` | | Common addresses of ASDU (COA / station address) the server answers to, comma-separated, 1–65534, at least one. With *Coa size* 1 at most 254 |
| Params | | Protocol parameters, see below |
| Redundancy | | How several master connections are handled, see below |
| Background scan | off | Interval in ms (1000–86 400 000) at which all values are sent again with cause of transmission *background scan*. Leave empty to turn it off |

### Transport

*Kind* selects the transport:

**tcp** (plain IEC 104)

| Field | Default | Meaning |
|---|---|---|
| Port | 2404 | TCP port |
| Ip | `0.0.0.0` | Local address to listen on; `0.0.0.0` = all interfaces |

**tls** (IEC 104 over TLS)

| Field | Default | Meaning |
|---|---|---|
| Port | 19998 | TCP port |
| Ip | `0.0.0.0` | Local address to listen on |
| Certfile `*` | | Path of the server certificate (PEM) on the gateway machine |
| Keyfile `*` | | Path of the server's private key (PEM) |
| Cacertfile `*` | | Path of the CA certificate(s) used to check the masters' certificates |
| Verify | on | Check the masters' certificates. Turn off only for tests |

Two servers must not listen on the same port (on the same or a wildcard
address); this is checked on validation.

> **Docker:** inside the container the server must listen on a port that is
> published in `compose.yaml` (by default 2404).

### Params

The IEC 104 link parameters. The defaults are the standard values; only
change them if your master needs it.

| Field | Default | Range | Meaning |
|---|---|---|---|
| K | 12 | 1–32767 | Max. number of sent I-frames that are not yet acknowledged |
| W | 8 | 1–32767 | Acknowledge at the latest after W received I-frames. Must be at most ⅔ of K |
| T1 | 15000 | 1000–255000 ms | Timeout for acknowledgements of sent frames; the connection is closed after it |
| T2 | 10000 | 1000–255000 ms | Max. time before an acknowledgement is sent when no data is sent. Must be less than T1 |
| T3 | 20000 | 1000–172800000 ms | Idle time after which a test frame (TESTFR) is sent |
| Coa size | 2 | 1–2 bytes | Length of the common address |
| Ioa size | 3 | 1–3 bytes | Length of the information object address. All IOAs of the server must fit (with 2 bytes: up to 65535) |
| Cot size | 2 | 1–2 bytes | Length of the cause of transmission (2 = with originator address) |

### Redundancy

| Field | Default | Meaning |
|---|---|---|
| Mode | `connection` | `connection`: every connection is independent and gets all data (several masters, no redundancy). `single`: all connections form one redundancy group; only one of them is active (has sent STARTDT) at a time, the others are standby. `multiple`: several redundancy groups, a connection is assigned to a group by the master's IP address |
| Buffer | 1000 | Number of events kept per group that were not yet acknowledged; they are replayed when another connection of the group becomes active. When full, the oldest are dropped |
| Groups | | Only for `multiple` (and required there): list of groups |

Each group:

| Field | Meaning |
|---|---|
| Name `*` | Group name, shown on the Status page |
| Match `*` | Master addresses that belong to this group: IP prefixes such as `10.0.1.0/24` or `10.0.1.5/32` |
| Buffer | Buffer size for this group, overrides the server's *Buffer* |

Connections that match no group go to an extra group named `default`, which
is always present in `multiple` mode and is shown next to your groups on the
Status page and in Live debug. Any master that can reach the port is accepted
this way, even if its address is in no group. To allow only the masters you
listed, block all other addresses with a firewall rule on the gateway host
(or in front of it).

## Restarts

Changing transport, common addresses, params or redundancy restarts the
server when the configuration is activated: all its connections are dropped
and the masters must reconnect. The Configuration page warns you before
activating. Changing *Description* or *Background scan*, or the device data
routed to the server, does not restart it.

## Example: add a server

A server for one SCADA master on the default port, station address 1:

1. *IEC servers* → *New name* `scada` → *New IEC server*.
2. *Transport* → *Kind* `tcp`, leave port and IP empty (2404, all interfaces).
3. *Common addresses*: `1`.
4. *Save*, then validate and activate on the [Configuration](configuration.md)
   page.

JSON tab:

```json
{
  "name": "scada",
  "description": "Control centre",
  "transport": { "kind": "tcp", "port": 2404, "ip": "0.0.0.0" },
  "common_addresses": [1]
}
```

## Example: two redundant control centres

Control centre A (`10.0.1.0/24`) and B (`10.0.2.0/24`) each have a main and a
standby front end. Each centre gets its own redundancy group, so each always
has one active connection and gets all events:

```json
{
  "name": "scada-redundant",
  "transport": { "kind": "tcp", "port": 2404 },
  "common_addresses": [1],
  "redundancy": {
    "mode": "multiple",
    "buffer": 1000,
    "groups": [
      { "name": "centre-a", "match": ["10.0.1.0/24"] },
      { "name": "centre-b", "match": ["10.0.2.0/24"], "buffer": 5000 }
    ]
  }
}
```

## Example: TLS

```json
{
  "name": "scada-tls",
  "transport": {
    "kind": "tls",
    "port": 19998,
    "certfile": "/etc/snmp2iec104/tls/server.crt",
    "keyfile": "/etc/snmp2iec104/tls/server.key",
    "cacertfile": "/etc/snmp2iec104/tls/ca.crt",
    "verify": true
  },
  "common_addresses": [1]
}
```

The files must be readable by the gateway (in Docker: mount them into the
container).
