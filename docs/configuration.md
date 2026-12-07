# Configuration

Edits on the Devices, Profiles and IEC servers pages go to the **staged**
configuration. This page turns the staged configuration into the **active**
one, keeps the history of versions, and handles backups.

## Staged changes

Shows which entities differ from the active configuration: `added`,
`changed` (with the changed fields in brackets) or `removed`. Click a name to
open it.

| Control | Meaning |
|---|---|
| Validate | Checks the whole staged configuration without activating it: references (profiles, servers, common addresses, resolvers, target labels), IOA collisions across all devices, IOAs within the server's *Ioa size*, port conflicts. Errors are listed with their path, e.g. `devices.core-sw1.targets.default[0].coa: unknown coa` |
| Comment | Optional text stored with the new version, e.g. `added core-sw1` |
| Activate | Validates again and, if valid, stores the staged configuration as a new version and applies it. Only changed devices are restarted; IEC servers only when their own settings changed (see below). Everything else keeps running (admins only) |
| Discard staged changes | Replaces the staged configuration with the active one (admins only) |

If the activation restarts IEC servers, a warning names them and *Activate*
asks for confirmation: their SCADA connections are dropped and the masters
must reconnect. See [iec-servers.md](iec-servers.md#restarts) for what causes
a restart.

## Versions

Each activation creates a new version.

| Column | Meaning |
|---|---|
| Version | Version number; the highest is active |
| Activated | Time of activation |
| By | User who activated it |
| Comment | Comment given at activation |
| download | Saves this version as a JSON file |
| restore | Copies this version into the staged configuration (admins only). Activate it to roll back |

## Backup

| Control | Meaning |
|---|---|
| Export staged / Export active | Downloads the configuration as JSON |
| Import | Choose a JSON file, then *Import ...*: replaces the **staged** configuration. Nothing changes until you activate it (admins only) |

Communities and SNMPv3 passwords are exported encrypted. A file can only be
imported on a gateway with the same key file (`etc/secret.key`, in Docker
the volume `etc`). To move a configuration to another gateway, either copy
the key file, or replace the `enc:v1:...` values in the JSON with the
plaintext secrets before importing.

Users and uploaded MIBs are not part of the configuration and not exported.

## Audit log

Every change with time, user, action (`put`, `delete`, `activate`, `revert`,
`restore`, `import`, `user put`, `user delete`, `password change`, `mib put`,
`mib delete`) and object. *show more* loads older entries.

## Example: activate a change

1. Edit and save a device.
2. The yellow banner says there are staged changes; open *Configuration*.
3. *Staged changes* lists `changed device core-sw1 (instances)`.
4. Click *Validate*. If errors are listed, fix them and validate again.
5. Enter a comment, click *Activate*. The new version number is shown.

## Example: roll back

1. In *Versions*, click *restore* on the last good version and confirm.
2. *Staged changes* now shows the differences to the active configuration.
3. *Activate*.

## Example: load the demo configuration

In the Docker test setup, import `docker/demo/config.json` under *Backup* →
*Import*, then *Activate*. It contains an IEC server, a profile and the demo
agent; see the main README.
