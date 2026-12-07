# Devices

A device is an SNMP agent the gateway polls and receives traps from: a
switch, a UPS, a server. What to read comes from its **profile**
([profiles.md](profiles.md)); the device adds the address, the SNMP
credentials, where its points go in the IEC address space, and which
instances (interfaces, sensors) exist.

The list shows address, SNMP version, profile, IOA base and the current
state. Create a device with *New name* + *New device*. From an existing
device, the links *live values*, *SNMP trace* and *SNMP tools* open the
[Live debug](live-debug.md) and [SNMP tools](snmp-tools.md) pages for it.

## Fields

| Field | Default | Meaning |
|---|---|---|
| Name `*` | | Unique name; part of the datapoint names in the debug views, e.g. `core-sw1/if3/operStatus` |
| Description | | Free text |
| Enabled | on | Off: the device is not polled. Its IEC addresses stay reserved |
| Host `*` | | IPv4 address or host name of the agent. Traps are matched to the device by this address |
| Port | 161 | UDP port of the agent |
| Snmp `*` | | Version and credentials, see below |
| Timeout | 2000 | Time in ms (100–60 000) to wait for a response before a retry |
| Retries | 1 | Number of retries (0–10) after a timeout |
| Max varbinds | 30 | Max. number of OIDs per GET request (1–1000). Lower it for agents that answer `tooBig` or time out on large requests |
| Down after | 3 | Number of failed poll cycles in a row (1–100) after which the device is `down` and all its points become *invalid* |
| Profile `*` | | Name of the profile |
| Ioa base `*` | | First IOA of this device (0–16 777 215). The IOAs of its points are calculated from it, see below |
| Instances | none | Which instances (interfaces, ...) instance-scope datapoints are created for |
| Targets | none | Which IEC servers and common addresses receive the points |
| Comm status | | Optional single point that shows whether the device is reachable |
| Overrides | none | Per-device changes to the profile's datapoints |

### Snmp

*Version* selects `v1`, `v2c` or `v3`.

**v1 / v2c**

| Field | Meaning |
|---|---|
| Community `*` | Community string, e.g. `public` |

**v3**

| Field | Meaning |
|---|---|
| User `*` | USM user name |
| Sec level `*` | `no_auth_no_priv`, `auth_no_priv` (authentication) or `auth_priv` (authentication and encryption) |
| Auth protocol | `md5`, `sha`, `sha224`, `sha256`, `sha384`, `sha512`. Required for `auth_no_priv` and `auth_priv`, not allowed for `no_auth_no_priv` |
| Auth password | At least 8 characters. Same rules as *Auth protocol* |
| Priv protocol | `des` or `aes`. Only for `auth_priv` (required there) |
| Priv password | At least 8 characters. Only for `auth_priv` |
| Engine id | The agent's snmpEngineID in hex (5–32 octets, colons allowed), e.g. `80:00:1f:88:80:12:34:56:78`. Leave empty to have it discovered. Needed for SNMPv3 traps from the device (discovered works as well) |

Communities and passwords are stored encrypted. After saving, the form shows
them as `enc:v1:...`. Leave that text as it is to keep the secret, or type a
new plaintext value to replace it.

### IOA assignment

```
device-scope datapoint:    IOA = Ioa base + mapping offset
instance-scope datapoint:  IOA = Ioa base + slot × profile Ioa stride + mapping offset
```

Plan the IOA ranges so that devices do not overlap. Example with a profile
stride of 10 and 48 interfaces: one device uses IOA base … base + 489.
Giving devices bases 10000, 11000, 12000, ... leaves room. Overlaps are
reported on validation as `ioa collision` with the conflicting address.

### Instances

One entry per instance that instance-scope datapoints are created for, e.g.
one per interface you want to see in SCADA.

| Field | Meaning |
|---|---|
| Slot `*` | Your number for the instance (0–65 535). It decides the IOA, so keep it stable. Often the port number |
| Index | Fixed SNMP table index (e.g. ifIndex `10103`). Use only if the device keeps its indexes stable |
| Key | Find the index at runtime: *Resolver* (name of a resolver in the profile, e.g. `if_name`) and *Value* (the key to look for, e.g. `Gi1/0/3`) |

Each instance needs exactly one of *Index* and *Key*. Prefer *Key*: if the
device renumbers its interfaces, a fixed index reads the wrong port, while a
key is looked up again.

### Targets

Binds the profile's target labels to IEC servers. In the form: type the
label (normally `default`, not the server name) into *new key* and click
*Add*. This creates one entry; fill it in, and use *Add item* for each
further server:

| Field | Meaning |
|---|---|
| Server `*` | Name of the IEC server |
| Coa `*` | Common address on that server; must be one of the server's *Common addresses* |

A label can go to several servers (the same points appear on each). A label
used by the profile but not bound here creates no points for this device.
Binding a label the profile does not use is an error (to catch typos).
A device without targets is polled, but provides no IEC points.

### Comm status

An extra single point that is `true` while the device is reachable and
`false` when it is `down` (invalid before the first contact).

| Field | Default | Meaning |
|---|---|---|
| Server `*` | | IEC server |
| Coa `*` | | Common address |
| Ioa `*` | | Absolute IOA (not added to *Ioa base*) |
| Type | `m_sp_tb_1` | `m_sp_na_1` or `m_sp_tb_1` |

### Overrides

Change or disable datapoints of the profile for this device only, without a
separate profile.

| Field | Default | Meaning |
|---|---|---|
| Datapoint `*` | | Datapoint name as in the profile, e.g. `if{slot}/inMbps` |
| Slots | all | Only for instance datapoints: limit the override to these slots, e.g. `24, 48` |
| Enabled | on | Off: the datapoint is not polled or published for this device (and slots) |
| Mappings | | Changes to single mappings: *Index* (position of the mapping in the profile's datapoint, starting at 0), *Enabled*, and optionally a new *Type*, *Transform* or *Deadband* |

## Example: add a switch

Uses the profile `switch-basic` from
[profiles.md](profiles.md#example-create-a-profile-for-a-switch) and the
server `scada` from [iec-servers.md](iec-servers.md#example-add-a-server).

1. **Devices** → *New name* `core-sw1` → *New device*.
2. *Host* `10.0.0.11`.
3. *Snmp* → *Version* `v2c`, *Community* `public`.
4. *Profile* `switch-basic`, *Ioa base* `20000`.
5. *Instances* → *Add item* twice:
   - *Slot* `1`, *Key* → *Add* → *Resolver* `if_name`, *Value* `Gi1/0/1`
   - *Slot* `2`, *Key* → *Resolver* `if_name`, *Value* `Gi1/0/2`
6. *Targets* → *new key* `default` → *Add*, then in the new entry: *Server* `scada`,
   *Coa* `1`.
7. Optional: *Comm status* → *Add*: *Server* `scada`, *Coa* `1`,
   *Ioa* `19999`.
8. *Save*, then validate and activate on the
   [Configuration](configuration.md) page.
9. Check the [Status](status.md) page: `core-sw1` should be `up` and show no
   unresolved instances.

Resulting IEC points on server `scada`, COA 1:

| IOA | Point |
|---|---|
| 19999 | comm status |
| 20000 | uptime |
| 20010 / 20011 | Gi1/0/1 status / Mbit/s |
| 20020 / 20021 | Gi1/0/2 status / Mbit/s |

JSON tab:

```json
{
  "name": "core-sw1",
  "host": "10.0.0.11",
  "snmp": { "version": "v2c", "community": "public" },
  "profile": "switch-basic",
  "ioa_base": 20000,
  "instances": [
    { "slot": 1, "key": { "resolver": "if_name", "value": "Gi1/0/1" } },
    { "slot": 2, "key": { "resolver": "if_name", "value": "Gi1/0/2" } }
  ],
  "targets": { "default": [{ "server": "scada", "coa": 1 }] },
  "comm_status": { "server": "scada", "coa": 1, "ioa": 19999 }
}
```

Tip: to find the interface names, use [SNMP tools](snmp-tools.md) after the
first activation and walk `1.3.6.1.2.1.31.1.1.1.1` (ifName).

## More examples

**SNMPv3 with authentication and encryption:**

```json
"snmp": {
  "version": "v3",
  "user": "monitor",
  "sec_level": "auth_priv",
  "auth_protocol": "sha256",
  "auth_password": "auth-secret-123",
  "priv_protocol": "aes",
  "priv_password": "priv-secret-456"
}
```

**The same points to two SCADA systems:**

```json
"targets": {
  "default": [
    { "server": "scada", "coa": 1 },
    { "server": "scada-backup", "coa": 5 }
  ]
}
```

**Disable traffic for all interfaces, and use a double point for slot 24
only:**

```json
"overrides": [
  { "datapoint": "if{slot}/inMbps", "enabled": false },
  { "datapoint": "if{slot}/operStatus", "slots": [24],
    "mappings": [
      { "index": 0, "type": "m_dp_tb_1",
        "transform": { "kind": "enum", "map": { "1": "on", "2": "off" }, "default": "faulty" } }
    ] }
]
```

## Traps

The gateway receives traps and informs on its trap port (UDP 162; in the
Docker setup published on host port 1162). Configure the device to send
traps there. The trap is assigned to the device by the sender's IP address,
so *Host* must be the address the traps come from. If several devices share
an IP address, their traps are dropped with a warning.
