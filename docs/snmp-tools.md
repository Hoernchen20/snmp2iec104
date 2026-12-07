# SNMP tools

Send SNMP GET and walk requests to a device, e.g. to find OIDs and table
indexes while writing a profile, or to check what a device returns.

Requests go through a **running device of the active configuration**, with
its address, credentials, timeout and retries. No credentials are entered
here. A new device must therefore be saved and activated first (a profile
without datapoints is enough). Tool requests do not count for the device's
health; they appear in its *SNMP trace* ([live-debug.md](live-debug.md)).

| Field | Meaning |
|---|---|
| Device | The device to send the request through. Only running devices are listed |

## GET

| Field | Meaning |
|---|---|
| OIDs | Numeric OIDs, one per line (or separated by spaces). At most the device's *Max varbinds* |
| Get | Sends one GET request |

The defaults are `sysDescr.0`, `sysUpTime.0` and `sysName.0`.

## Walk

Reads all OIDs below a root OID (GETBULK, or GETNEXT on SNMPv1).

| Field | Default | Meaning |
|---|---|---|
| Root OID | `1.3.6.1.2.1.2.2.1.2` (ifDescr) | Subtree to read |
| At most | 1000 | Stop after this many varbinds (1–10 000). A warning shows if the walk was cut off |
| Walk | | Starts the walk |

## Results

| Column | Meaning |
|---|---|
| OID | Numeric OID with its MIB name, e.g. `IF-MIB::ifName.10103`. Click to open it in the OID browser |
| Type | SNMP type, e.g. `integer`, `octet_string`, `counter32`, `counter64`, `gauge32`, `timeticks`, `oid`, or an exception such as `no_such_object` / `no_such_instance` |
| Value | The value; enum values with their label, e.g. `up (1)`. Binary strings are shown as hex (`0x...`) |

## Example: find the index of an interface

1. Choose the device.
2. Walk `1.3.6.1.2.1.31.1.1.1.1` (ifName).
3. The result contains e.g. `IF-MIB::ifName.10103 = Gi1/0/3`. The last
   number, `10103`, is the ifIndex.
4. In the device, use the name: instance *Key* with resolver `if_name` and
   value `Gi1/0/3` (if the profile has a resolver on ifName). Or, if the
   index is stable, *Index* `10103`.

## Example: check an OID before adding it to a profile

1. GET `1.3.6.1.4.1.9.9.13.1.3.1.3.1`.
2. Type `gauge32` and a plausible value → good. `no_such_object` or
   `no_such_instance` → wrong OID or index; walk the parent to see what
   exists.
3. The type tells which transform fits: integers and gauges → `linear`,
   `enum`, `threshold`; counters → `counter` or `rate` (see
   [profiles.md](profiles.md#mappings)).
