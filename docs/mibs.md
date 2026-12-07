# MIBs

The MIB library gives names to OIDs in the UI: in the debug views, the SNMP
tools, the OID browser and the OID fields of profiles. The gateway itself
always works with numeric OIDs. A MIB that fails to compile never blocks the
configuration; you can always enter numeric OIDs.

About 320 standard IETF and IANA MIBs (IF-MIB, ENTITY-SENSOR-MIB, ...) and
the MIBs that come with Erlang/OTP are built in. Upload vendor MIBs for the
names of vendor OIDs.

The page has two tabs: *Modules* and *OID browser*.

## Modules

### Upload (admins only)

| Control | Meaning |
|---|---|
| File chooser | One or more text files with MIB modules (SMIv1 or SMIv2). A file may contain several modules. At most 6 MB per file |
| Upload | Uploads and compiles the files. Order does not matter: each module is compiled after the modules it imports, also across uploads |

After the upload, a summary shows how many modules compiled, which were
skipped because they are built into the compiler, and the problems of the
others.

A module with the same name as an existing one replaces it. A module with the
name of a built-in MIB replaces the built-in one until it is deleted.

### Module list

By default only uploaded modules are listed. *show the N built-in modules*
also lists the built-in ones.

| Column | Meaning |
|---|---|
| Module | Module name, e.g. `CISCO-ENVMON-MIB` |
| Status | `ok`: compiled. `pending`: being compiled. `error`: the compiler rejected it. `missing imports`: imports a module that is not available; upload it. `dependency failed`: an imported module did not compile. *built-in* marks bundled modules. *why?* shows the details: missing modules, failed dependencies, compiler messages with line numbers |
| Objects | Number of named objects in the module |
| Imports | Modules it imports |
| Uploaded | When and by whom |
| source | Shows the MIB text |
| Delete | Removes an uploaded module (admins only; built-in modules cannot be deleted) |

Uploaded MIBs are kept across restarts, but are not part of configuration
exports. To move them to another gateway, upload the files there again.

## OID browser

Browse the OID tree and look up definitions.

| Control | Meaning |
|---|---|
| Search | Type part of a name (at least two characters), e.g. `ifOper`; the results list name, module and kind. A numeric OID (*Go to ...*), or a full name such as `IF-MIB::ifInOctets.3` (*Go to ... = 1.3.6...*) jumps directly |
| Path | The ancestors of the current node; click one to go up |
| Definition | Of the current node: OID, module, kind (scalar, column, table, notification, ...), syntax, range, units, access, description |
| Datapoint OID | For scalars and columns: what to enter as a datapoint OID in a profile, e.g. `1.3.6.1.2.1.1.3.0` or `1.3.6.1.2.1.2.2.1.8.{index}` |
| Values | For enumerations: the numbers and their names. Use them for an `enum` transform |
| Bits | For BITS types: bit numbers and names, for a `bit` transform |
| Objects | For notifications: the varbinds the trap carries. Useful for trap rule conditions and *Take* |
| Children | The nodes below, with arc number, name, kind, syntax and module. `…` means the child has children itself |

## Example: upload a vendor MIB

1. Get the MIB files from the vendor, including the vendor's base MIBs
   (e.g. `CISCO-SMI`, `CISCO-TC`), which most vendor MIBs import.
2. *MIBs* → *Modules* → choose all files at once → *Upload*.
3. If a module shows `missing imports`, click *why?* to see which module is
   missing, and upload it. Dependent modules are compiled automatically.
4. In a profile, type a name from the MIB into an OID field, e.g.
   `ciscoEnvMonTemperatureStatusValue`, and click *use ...*.

## Example: build an enum transform from the MIB

1. *OID browser* → search `ifOperStatus` → open it.
2. *Values* lists `1 up`, `2 down`, `3 testing`, `4 unknown`, `5 dormant`,
   `6 notPresent`, `7 lowerLayerDown`.
3. For a single point "interface up": map `1` → `true`, *Default* `false`.
