# Status

The start page. It shows the state of the **active** configuration; staged,
not yet activated changes do not appear here.

The line at the top shows the active configuration version (a link to the
[Configuration](configuration.md) page), the number of devices, and how many
devices are in each health state.

## IEC 104 servers

| Column | Meaning |
|---|---|
| Server | Name of the IEC server (link to its editor) |
| State | `running`: listening for connections. `start_failed`: could not start, usually because the port is in use; the gateway retries every 2 s. `not_running`: not started (yet) |
| Points | Number of IEC information objects the server provides |
| Redundancy groups | One chip per group: group name, whether a connection is *active* (has sent STARTDT), number of connections, and the number of unacknowledged ASDUs in the buffer. *no connection* if no master is connected |
| Links | *live values* (all points of the server) and *connections* (connection events), see [Live debug](live-debug.md) |

## Devices

| Column | Meaning |
|---|---|
| Device | Name (link to the editor). Errors (e.g. the host name does not resolve) are shown in red below it |
| Health | `up`: the last poll cycle worked. `degraded`: some recent cycles failed, but fewer than *Down after*; values are kept. `down`: *Down after* cycles in a row failed; all points of the device are sent with quality *invalid*. `unknown`: no poll result yet. `disabled`: *Enabled* is off. `not_running`: the device process is not running. A *not registered* badge means the device is not registered with the SNMP manager yet, e.g. while the SNMPv3 engine ID is being discovered; check the *Log* in Live debug if it stays |
| Poll cycles | Number of poll cycles since the device started |
| Failures | Number of failed poll cycles |
| Overruns | Poll cycles that were skipped because the previous one was still running. If this grows, raise the poll interval, *Max varbinds* or lower *Timeout* |
| Last good poll | Time of the last successful poll cycle |
| Traps (unmatched) | Traps received from this device; in brackets the ones that matched no datapoint and no trap rule |
| Instances | `ok`, or *N unresolved*: instances whose key (e.g. interface name) was not found on the device. Hover over the badge to see which. Points of unresolved instances are *invalid* |
| Links | *live values*, *trace* (SNMP requests and responses), *tools* (SNMP GET/walk) |

The page refreshes on its own.

## Example: a device is down

1. Status shows `down` for `core-sw1`, *Failures* is rising.
2. Click *trace*. If you see `request` rows followed by `timeout`, the device
   does not answer: check host, port, community/credentials and firewalls.
   With SNMPv3, `report` rows usually mean wrong user or passwords.
3. Use *tools* to send a single GET of `1.3.6.1.2.1.1.3.0` (sysUpTime). If
   that works, the problem is with specific OIDs of the profile
   (`noSuchObject` in the trace).
