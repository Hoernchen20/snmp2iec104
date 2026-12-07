# Profiles

A profile describes a **device type**, e.g. "access switch model X" or
"Linux host with net-snmp": which OIDs to read, how often, how to convert
each value into an IEC 104 information object, and at which IOA offset.
Many devices can share one profile; each device adds its own address,
credentials, IOA base and instances (see [devices.md](devices.md)).

A profile never names an IEC server. Its mappings carry a **target label**
(normally `default`) that each device binds to a server and common address.

The list shows the number of datapoints, trap rules and the poll groups of
each profile. Create a profile with *New name* + *New profile*.

## Concepts

**Datapoint:** one value read from the device, identified by an OID.

- **Device scope:** exists once per device, e.g. temperature or uptime.
  OID ends in `.0` for scalars, e.g. `1.3.6.1.2.1.1.3.0`.
- **Instance scope:** exists once per instance (interface, sensor, ...)
  configured in the device. The OID ends in `.{index}`, the name contains
  `{slot}`, e.g. `if{slot}/operStatus` with OID `1.3.6.1.2.1.2.2.1.8.{index}`.

**Mapping:** turns a datapoint into an IEC information object: type,
transform, IOA offset, target label. A datapoint can have several mappings,
e.g. a measured value and a "limit exceeded" single point.

**IOA calculation:**

```
device scope:    IOA = device.ioa_base + mapping.ioa_offset
instance scope:  IOA = device.ioa_base + instance.slot × profile.ioa_stride + mapping.ioa_offset
```

Example: IOA base 10000, IOA stride 10, interface in slot 3, offset 1 →
IOA 10031. Temperature (device scope, offset 0) → IOA 10000.

## Fields

| Field | Default | Meaning |
|---|---|---|
| Name `*` | | Unique name; devices refer to it |
| Description | | Free text |
| Ioa stride | 1 | IOA distance between two instances (slots). All instance mapping offsets must be smaller than the stride. Leave room for later additions, e.g. 10 for 3 values per interface |
| Poll groups | none | Named poll intervals in ms (1000–86 400 000), e.g. `fast` = `5000`, `slow` = `60000`. Each datapoint is assigned to one group |
| Resolvers | none | How instance keys (e.g. interface names) are turned into table indexes, see below |
| Datapoints | none | What to read, see below |
| Trap rules | none | How traps update datapoints that are not in the trap's varbinds, see below |

### Poll groups

A map from group name to interval in milliseconds. All datapoints of a group
are read together in one poll cycle (split into GET requests of at most
*Max varbinds* OIDs each, see the device). `sysUpTime.0` is added to every
group automatically to detect device reboots.

Use separate groups for values that change at different speeds, e.g. status
every 5 s and counters every 60 s.

### Resolvers

Interface indexes (ifIndex) and other table indexes can change when a device
reboots or a module is added. Instead of a fixed index, a device can name an
instance by a key, e.g. the interface name `Gi1/0/3`. A resolver says in which
table column to look for that key:

| Field | Meaning |
|---|---|
| (key) | Resolver name, used by the device's instances, e.g. `if_name` |
| Column `*` | OID of the table column whose values are the keys, e.g. `1.3.6.1.2.1.31.1.1.1.1` (IF-MIB ifName) or `1.3.6.1.2.1.2.2.1.2` (ifDescr) |

The gateway walks the column when the device starts, after it was down and
after a reboot, and uses the row whose value equals the key. If no row (or
more than one) matches, the instance's points are *invalid*; the gateway
never guesses an index.

### Datapoints

| Field | Default | Meaning |
|---|---|---|
| Name `*` | | Unique within the profile. Instance scope: must contain `{slot}`, e.g. `if{slot}/operStatus`. Device scope: must not. Letters, digits and `_ . / -` |
| Description | | Free text |
| Oid `*` | | Numeric OID. Instance scope: must end in `.{index}`. You can type a MIB name and click *use ...* |
| Scope | `device` | `device` or `instance`, see above |
| Poll group | | Name of a poll group. Leave empty for a **trap-only** datapoint: it is invalid until the first trap updates it, and again after the device was down |
| Mappings | | One or more mappings, see below. A datapoint without mappings is not published |

### Mappings

| Field | Default | Meaning |
|---|---|---|
| Target | `default` | Target label. The device binds it to IEC servers. A label that a device does not bind produces no points for that device, so you can use e.g. `counters` for optional values |
| Ioa offset `*` | | Added to the device's IOA base (and slot × stride). Two mappings with the same scope and target must not share an offset |
| Type `*` | | IEC 104 type, see table below |
| Transform `*` | | How the SNMP value is converted, see below |
| Deadband | | Only for measured values (`m_me_*`): a new value is only sent if it differs enough from the last sent one. *Kind* `absolute` (difference ≥ *Value*) or `percent` (difference ≥ *Value* % of the last value) |

**IEC types**

| Type | Name | Use with transform |
|---|---|---|
| `m_sp_na_1`, `m_sp_tb_1` | single point (without / with time tag) | `enum`, `bit`, `threshold` |
| `m_dp_na_1`, `m_dp_tb_1` | double point | `enum` |
| `m_st_na_1` | step position (−64..63) | `enum` |
| `m_me_na_1`, `m_me_td_1` | measured value, normalized (−1..+1) | `linear`, `rate` |
| `m_me_nb_1`, `m_me_te_1` | measured value, scaled (16-bit integer) | `linear`, `rate` |
| `m_me_nc_1`, `m_me_tf_1` | measured value, short float | `linear`, `rate` |
| `m_it_na_1`, `m_it_tb_1` | integrated total (counter) | `counter` |

Prefer the time-tagged types (`*_tb_1`, `*_td_1`, `*_te_1`, `*_tf_1`): the
time tag is the time the value was received from the device. Values outside
the range of the type are clamped and get quality *overflow*.

**Transforms** (choose with *Kind*)

| Kind | Fields | Result |
|---|---|---|
| `linear` | *Scale* (default 1), *Offset* (default 0) | `value × scale + offset`. E.g. scale `0.01` turns sysUpTime (1/100 s) into seconds, or tenths of °C into °C |
| `enum` | *Map* `*`: SNMP integer → state; *Default*: state for all other values | Single point: state `true`/`false`. Double point: `off`, `on`, `intermediate`, `faulty`. Step position: −64..63. A value not in the map and without default gives quality *invalid* |
| `bit` | *Bit* `*` (0–63) | Single point: whether the bit is set. Integers: bit 0 is the least significant bit. OCTET STRING / BITS: bit 0 is the most significant bit of the first octet (SNMP BITS order) |
| `threshold` | *Op* `*` (`gt ge lt le eq ne`), *Limit* `*` | Single point: `value <op> limit`, e.g. `gt 70` = "temperature above 70" |
| `counter` | none | Integrated total from a Counter32/Counter64, reported modulo 2³¹ |
| `rate` | *Factor* (default 1) | Change per second of a Counter32/Counter64 × factor, wrap-aware. E.g. ifInOctets with factor `8` = bits/s. The first sample after start or reboot gives no value |

In the form, an enum map is filled like other maps: type the SNMP value
(e.g. `1`) into *new key*, click *Add*, then choose the state.

### Trap rules

SNMP traps update datapoints in two ways:

1. **Automatically:** if a trap carries a varbind whose OID is the OID of a
   datapoint of that device, the value is applied. Standard `linkDown` /
   `linkUp` traps carry `ifOperStatus.<i>`, so interface status works without
   a rule.
2. **Trap rules:** for traps that do not carry the value itself. Rules are
   applied after the automatic match, so a rule wins.

| Field | Default | Meaning |
|---|---|---|
| Name `*` | | Unique within the profile; shown in the trap log |
| Description | | Free text |
| Trap oid `*` | | OID of the notification, e.g. `1.3.6.1.6.3.1.1.5.3` (linkDown). SNMPv1 traps are matched in their SNMPv2 form (`enterprise.0.specific`) |
| Conditions | none | Extra checks on varbinds; all must match. *Oid* (the varbind's OID or a column above it), *Op* `eq`/`ne`, *Value* (integer or string). A missing varbind fails the condition |
| Datapoint `*` | | Name of the datapoint to update, as written in the profile (e.g. `if{slot}/operStatus`) |
| Instance | | Required for instance-scope datapoints, not allowed for device scope. *Oid*: the varbind that tells which instance. *From*: `suffix` = the last number of that varbind's OID is the table index (e.g. `ifDescr.5` → 5); `value` = the varbind's value is the index (e.g. `ifIndex.5 = 5`) |
| Set | | Constant SNMP value to apply, e.g. `2`. Exactly one of *Set* and *Take* |
| Take | | OID of a varbind whose value is applied |
| Auto reset | | After *Delay* ms (100–86 400 000), apply *Value*. Each matching trap restarts the timer. Useful for traps that only signal "alarm" and never "clear" |
| Confirm get after | | After this many ms (0–3 600 000), read the datapoint once by SNMP GET to confirm the trap |

The value from *Set* / *Take* goes through the datapoint's transforms like a
polled value. So for `ifOperStatus` with the map `1 → true`, `set: 2` sends
`false`.

The *Traps* view of [Live debug](live-debug.md) shows for every trap which
rules matched and why the others did not.

## Example: create a profile for a switch

Goal: for every interface, *operational status* as a single point and
*received traffic* in Mbit/s; for the device, *uptime* in seconds.
Interfaces are found by name.

1. **Profiles** → *New name* `switch-basic` → *New profile*.
2. **Ioa stride:** `10` (room for 10 values per interface).
3. **Poll groups:** type `fast` into *new key*, *Add*, enter `10000`. Then
   add `slow` with `60000`.
4. **Resolvers:** add key `if_name`, *Column* `ifName` → click
   *use 1.3.6.1.2.1.31.1.1.1.1*.
5. **Datapoints** → *Add item*:
   - *Name* `uptime`, *Oid* `1.3.6.1.2.1.1.3.0`, *Scope* `device`,
     *Poll group* `slow`.
   - *Mappings* → *Add item*: *Ioa offset* `0`, *Type* `m_me_tf_1`,
     *Transform* → *Kind* `linear`, *Scale* `0.01`.
6. **Datapoints** → *Add item*:
   - *Name* `if{slot}/operStatus`, *Oid* `ifOperStatus` → *use
     1.3.6.1.2.1.2.2.1.8.{index}*, *Scope* `instance`, *Poll group* `fast`.
   - Mapping: *Ioa offset* `0`, *Type* `m_sp_tb_1`, *Transform* *Kind*
     `enum`; in *Map* add key `1` → `true`; *Default* `false`.
7. **Datapoints** → *Add item*:
   - *Name* `if{slot}/inMbps`, *Oid* `1.3.6.1.2.1.31.1.1.1.6.{index}`
     (ifHCInOctets, 64 bit), *Scope* `instance`, *Poll group* `fast`.
   - Mapping: *Ioa offset* `1`, *Type* `m_me_tf_1`, *Transform* *Kind* `rate`,
     *Factor* `0.000008` (bytes → Mbit), *Deadband* `absolute` `1`.
8. *Save*. Then use the profile in a device
   ([devices.md](devices.md#example-add-a-switch)) and activate.

With IOA base 20000, interface slot 1 gives IOAs 20010 (status) and 20011
(traffic), slot 2 gives 20020 / 20021, uptime is 20000.

The same profile in the JSON tab:

```json
{
  "name": "switch-basic",
  "description": "Generic switch: interface status and traffic",
  "ioa_stride": 10,
  "poll_groups": { "fast": 10000, "slow": 60000 },
  "resolvers": { "if_name": { "column": "1.3.6.1.2.1.31.1.1.1.1" } },
  "datapoints": [
    {
      "name": "uptime",
      "oid": "1.3.6.1.2.1.1.3.0",
      "scope": "device",
      "poll_group": "slow",
      "mappings": [
        { "ioa_offset": 0, "type": "m_me_tf_1",
          "transform": { "kind": "linear", "scale": 0.01, "offset": 0 } }
      ]
    },
    {
      "name": "if{slot}/operStatus",
      "oid": "1.3.6.1.2.1.2.2.1.8.{index}",
      "scope": "instance",
      "poll_group": "fast",
      "mappings": [
        { "ioa_offset": 0, "type": "m_sp_tb_1",
          "transform": { "kind": "enum", "map": { "1": true }, "default": false } }
      ]
    },
    {
      "name": "if{slot}/inMbps",
      "oid": "1.3.6.1.2.1.31.1.1.1.6.{index}",
      "scope": "instance",
      "poll_group": "fast",
      "mappings": [
        { "ioa_offset": 1, "type": "m_me_tf_1",
          "transform": { "kind": "rate", "factor": 0.000008 },
          "deadband": { "kind": "absolute", "value": 1 } }
      ]
    }
  ]
}
```

## More examples

**Temperature with alarm.** One datapoint, two mappings: the value in °C and
a single point "above 70 °C".

```json
{
  "name": "temperature",
  "oid": "1.3.6.1.4.1.9.9.13.1.3.1.3.1",
  "scope": "device",
  "poll_group": "slow",
  "mappings": [
    { "ioa_offset": 1, "type": "m_me_tf_1",
      "transform": { "kind": "linear", "scale": 1, "offset": 0 },
      "deadband": { "kind": "absolute", "value": 0.5 } },
    { "ioa_offset": 2, "type": "m_sp_tb_1",
      "transform": { "kind": "threshold", "op": "gt", "limit": 70 } }
  ]
}
```

**Double point from an enum.** A power supply state (1 = normal,
2 = warning, 3 = critical, 4 = shutdown) as a double point:

```json
"transform": {
  "kind": "enum",
  "map": { "1": "on", "2": "intermediate", "3": "faulty", "4": "off" },
  "default": "faulty"
}
```

with `"type": "m_dp_tb_1"`.

**Optional counters on a second target.** Mappings with
`"target": "counters"` are only created for devices that bind the label
`counters`; other devices using the same profile skip them.

**Trap rule for a link-down trap** (index taken from the value of the
`ifIndex` varbind), confirmed by a GET after 30 s:

```json
{
  "name": "link_down",
  "trap_oid": "1.3.6.1.6.3.1.1.5.3",
  "datapoint": "if{slot}/operStatus",
  "instance": { "oid": "1.3.6.1.2.1.2.2.1.1", "from": "value" },
  "set": 2,
  "confirm_get_after": 30000
}
```

**Alarm trap with auto reset:** a vendor trap `1.3.6.1.4.1.9.0.7` sets the
trap-only datapoint `psu_alarm` (no poll group) to 1 and back to 0 after one
minute:

```json
{
  "name": "psu-alarm",
  "trap_oid": "1.3.6.1.4.1.9.0.7",
  "datapoint": "psu_alarm",
  "set": 1,
  "auto_reset": { "delay": 60000, "value": 0 }
}
```

## Common errors on save

| Error | Fix |
|---|---|
| `index placeholder required` / `slot placeholder required` | Instance datapoints need `.{index}` at the end of the OID and `{slot}` in the name |
| `index placeholder not allowed` / `slot placeholder not allowed` | Device datapoints must not use them; set *Scope* to `instance` or remove the placeholders |
| `unknown poll group` | Create the poll group first, or fix the spelling |
| `offset exceeds stride` | An instance mapping's offset must be smaller than *Ioa stride* |
| `duplicate` on *Ioa offset* | Two mappings of the same scope and target use the same offset |
| `incompatible transform` | The transform does not fit the type, see the type table |
| `not applicable` on *Deadband* | Deadbands are only for measured values |
| `invalid state` | An enum state does not fit the type (e.g. `on` for a single point) |
| `set or take required` / `set and take exclusive` | A trap rule needs exactly one of them |
| `unknown datapoint` | The trap rule's datapoint name does not exist in the profile |
