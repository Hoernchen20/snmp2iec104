# Live debug

Live views of what the gateway does, updated through a WebSocket. Only the
**active** configuration is shown. The badge next to the title shows the
connection state: `live`, `connecting`, `reconnecting…`, or
`session ended` (log in again). *N dropped (rate limit)* means more than
500 events per second arrived and some were not shown.

The views are tabs; most need a device or server chosen in the drop-down.
The URL contains the view and the name, so you can bookmark or share it,
e.g. `/debug?view=device&name=core-sw1`.

The list views (SNMP trace, Traps, IEC connections, Log) have:

| Control | Meaning |
|---|---|
| Filter | Show only events containing this text |
| Pause / Resume | Freeze the list while you read it; events keep being collected |
| Clear | Empty the list |

Events are shown newest first. The traps, IEC connection and log views also
show recent events from before you opened them (the last 200, log: 500).

OIDs are shown with their MIB names where known (see [mibs.md](mibs.md)), and
enum values with their labels, e.g. `down (2)`.

## Device values

Choose a device.

**IEC points of the device:** every IEC point the device feeds.

| Column | Meaning |
|---|---|
| Server, COA, IOA | IEC address |
| Datapoint | Datapoint name, e.g. `core-sw1/if3/operStatus` |
| Type | IEC type, e.g. `M_SP_TB_1` |
| Value | Current value |
| Quality | Quality flags, e.g. *invalid*, *overflow*; empty = good |
| Updated | When the value was last sent |

**SNMP values received:** every SNMP value as it arrives.

| Column | Meaning |
|---|---|
| OID | OID and MIB name |
| Datapoint | Datapoints fed by this OID |
| Value | The SNMP value |
| Via | `poll`, `trap`, `auto reset`, ... |
| Sent | How many IEC updates it caused. 0 = value unchanged or within the deadband |
| At | Time received |

A red box *Device went down at ...* means the device reached *Down after*
and its points were set to invalid.

## Server values

Choose an IEC server. Shows every point of the server as the master sees it:
COA, IOA, type, value, quality, time tag and when it was last updated. Use
*Filter IOA* to find a point, e.g. `20010`, or `1/20010` for COA 1.

## SNMP trace

Choose a device. Every SNMP request of that device and what came back:
polls, instance resolution, one-off GETs (confirm after trap) and requests
from [SNMP tools](snmp-tools.md).

| Column | Meaning |
|---|---|
| Time | Time of the event |
| Dir | `request`, `response`, `timeout`, `error`, `report` |
| Req | Request ID; matches requests to responses |
| What | Request: operation and purpose, e.g. `get poll fast`, `get_bulk resolve if_name`, `(retry 1)`. Response: error status, e.g. `noError`, `noSuchName @2`; `(late)` = arrived after the timeout |
| Details | Request: the OIDs. Response: the varbinds |

## Traps

All received traps and informs from all devices.

| Column | Meaning |
|---|---|
| Time | Time received |
| Device | Device the trap was assigned to, or *unknown* with the sender address if no device has that host address |
| Trap OID | Notification OID and name |
| Matched | *datapoint varbind*: a varbind updated a datapoint directly. *rule NAME*: a trap rule matched. *unmatched*: nothing used the trap. Yellow badges show trap rules whose trap OID and conditions matched but that could not be applied, and why: *no instance* (the instance varbind is missing), *no datapoint* (the index is not one of the device's configured or resolved instances), *no value* (the *Take* varbind is missing). A rule whose conditions do not match is not shown |
| Varbinds | The trap's varbinds |

## IEC connections

Choose an IEC server.

**Redundancy groups:** each group with its active connection (the one the
group sends its data to), the number of connections, the number of
unacknowledged ASDUs, and its clients. In `connection` mode each connection
is its own group. In `multiple` mode an extra group `default` is shown: it
takes the connections whose address matches none of the configured groups
(see [IEC servers](iec-servers.md#redundancy)).

*Clients* lists every connection of the group by the master's address and
port, e.g. `10.0.1.5:51234`:

| State | Meaning |
|---|---|
| STARTDT | Connected, data transfer started |
| STOPDT | Connected, data transfer stopped (e.g. a standby master) |
| disconnected | Not connected. Only for `multiple` mode: every single-host *Match* address of the group (`10.0.1.5/32`) is shown, connected or not; masters matched by a wider prefix such as `10.0.1.0/24` appear only while connected. An address is shown under the first group that matches it, as that is the group its connections join |

*active* marks the connection the group sends its data to. If a second
master of the group sends STARTDT, it becomes the active one; the first stays
in STARTDT but gets no more data.

**Connection events:** connections opened (`connected`), activated
(STARTDT), deactivated (STOPDT) and closed (`down`), with the reason (e.g.
`t1_timeout`, `peer_closed`). *Connection* is the master's address and port.
The same events are in the *Log* view.

## Log

The gateway's log messages. *Minimum level* selects `debug`, `info`,
`notice`, `warning` or `error`. Messages below the gateway's configured log
level (default `info`) are never produced, even with `debug` selected here.

## Example: a value does not arrive in SCADA

1. *Device values* for the device: is the datapoint listed under *SNMP
   values received*?
   - No: open *SNMP trace*. Is the OID requested? A `noSuchObject` /
     `noSuchInstance` response means the OID is wrong or the instance index
     does not exist. Not requested at all: the datapoint has no poll group,
     the instance is unresolved (see [Status](status.md)), or the device is
     not in the active configuration.
   - Yes, but *Sent* stays 0: the value did not change, or the deadband is too
     large.
2. Under *IEC points*: is the point there, with the expected IOA and quality?
   If not, check *Targets* of the device.
3. *Server values* for the server: the point should appear there with the
   same IOA. If it does but the master does not show it, compare COA, IOA
   and the master's *Ioa size* / *Coa size* settings.

## Example: test a trap rule

1. Open *Traps*, type the device name into *Filter*.
2. Trigger the event on the device (e.g. unplug a cable).
3. The trap appears with *rule link_down* (green). If it shows a yellow
   badge instead, its reason says what to fix, e.g. *no datapoint*: the
   instance index is not one of the device's configured instances. If the
   trap shows *unmatched* and no badge, check the rule's trap OID and
   conditions against the varbinds shown.
