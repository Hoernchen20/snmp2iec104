# snmp2iec104 user guide

This guide covers the web UI, one page per tab of the top navigation bar.
For the architecture and design decisions, see [DESIGN.md](DESIGN.md).

| Tab | Page | What it is for |
|---|---|---|
| Status | [status.md](status.md) | Health of the IEC 104 servers and SNMP devices that are running |
| Devices | [devices.md](devices.md) | The SNMP agents the gateway polls and receives traps from |
| Profiles | [profiles.md](profiles.md) | Reusable descriptions of a device type: what to poll and how to map it to IEC 104 |
| IEC servers | [iec-servers.md](iec-servers.md) | The IEC 60870-5-104 servers that SCADA masters connect to |
| Configuration | [configuration.md](configuration.md) | Validating and activating changes, versions, backup, audit log |
| Live debug | [live-debug.md](live-debug.md) | Live values, SNMP trace, traps, IEC connections, log |
| SNMP tools | [snmp-tools.md](snmp-tools.md) | Ad-hoc SNMP GET and walk through a configured device |
| MIBs | [mibs.md](mibs.md) | Uploading MIB files and browsing the OID tree |
| Users | [users.md](users.md) | User accounts and roles (admins only); also covers the Account page |
| About | [about.md](about.md) | Versions and third-party components |

## How the pieces fit together

```
Profile  ──  what to read (OIDs), how to convert it, at which IOA offset
   │
Device   ──  where to read it (host, SNMP credentials), which profile,
   │         IOA base, which interfaces/instances, which IEC server
   ▼
IEC server ── where the SCADA master connects (port, common address)
```

A typical first setup:

1. Create an **IEC server** ([iec-servers.md](iec-servers.md)).
2. Create a **profile** for your device type ([profiles.md](profiles.md#example-create-a-profile-for-a-switch)).
3. Create a **device** that uses the profile and points to the server
   ([devices.md](devices.md#example-add-a-switch)).
4. **Validate and activate** the configuration ([configuration.md](configuration.md)).
5. Check the **Status** page and the **Live debug** views.

## Staged and active configuration

Everything you edit on the Devices, Profiles and IEC servers pages goes into
the **staged** configuration. The gateway keeps running with the **active**
configuration until you activate the staged one on the
[Configuration](configuration.md) page. While there are staged changes, a
yellow banner at the top of every page links there.

## Working with the entity editor

Devices, profiles and IEC servers use the same editor:

- **Create:** on the list page, type a name into *New name* and click
  *New device* / *New profile* / *New IEC server*. Names start with a letter
  or digit and may contain letters, digits, `_`, `.` and `-` (at most 64
  characters). The name cannot be changed later. To rename, create a copy
  with the new name (e.g. through the JSON tab) and delete the old one.
- **Form / JSON tabs:** the *Form* tab shows every field; the *JSON* tab shows
  the same entity as JSON, handy for copying parts between entities.
- **Required fields** are marked with `*`. A greyed-out number in an empty
  field is the default that is used if you leave it empty. Times are in
  milliseconds; the unit is shown next to the field.
- **References** to other things (a device's profile, a target's IEC server,
  a datapoint's poll group, ...) are chosen from a drop-down of the defined
  ones. Create the profile or server first. A name that is no longer defined
  is shown as *(not defined)*.
- **Optional sections** (e.g. *Comm status*) show an *Add* button; once added
  they can be taken away again with *remove*.
- **Lists** (datapoints, mappings, instances, ...) have *Add item*, and
  *move up* / *move down* / *remove* per entry.
- **Maps** (poll groups, resolvers, targets) have a *new key* field and an
  *Add* button: type the key (e.g. `fast`), click *Add*, then fill in the value.
- **OID fields** accept a numeric OID or a MIB name such as `ifOperStatus` or
  `IF-MIB::ifOperStatus`. If the name is known (see [mibs.md](mibs.md)), the
  field shows *use 1.3.6.1...*; click it to put in the numeric OID. For a
  numeric OID, the field shows its MIB name, syntax and enum values.
- **Save** writes to the staged configuration. The gateway checks the entity
  on save; errors are shown in red next to the field they belong to.
  Checks that span several entities (does the profile exist? is the IOA
  free?) run when you validate on the Configuration page.
- **Discard changes** reloads the saved state; **Delete** removes the entity
  from the staged configuration.

Users with the role *viewer* see all pages read-only.
