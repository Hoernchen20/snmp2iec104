# About

Shows the versions of the gateway and everything it is built from. Useful
for bug reports and for checking which release is installed.

The version of snmp2iec104 is also shown next to the name at the top left of
every page.

## Versions

| Row | Meaning |
|---|---|
| snmp2iec104 | Release version of the gateway |
| Web UI | Version of the web UI that is loaded in your browser. If it differs from the gateway version after an update, reload the page |
| Erlang/OTP | OTP release and ERTS (runtime) version |
| System | Operating system and version, and the system architecture, e.g. `unix/linux 6.8.0, x86_64-pc-linux-gnu` |

## Applications

Three tables list the Erlang applications of the running gateway, each with
name, version and description. *(loaded)* means the application is loaded
but not running.

| Section | Content |
|---|---|
| Gateway | The applications of snmp2iec104 itself (`s2i_core`, `s2i_snmp`, `s2i_iec`, `s2i_web`, `snmp2iec104`) |
| Erlang libraries | Third-party Erlang libraries built into the release, e.g. `iec60870` (erl60870), `cowboy`, `ranch` |
| Erlang/OTP | The OTP applications in use, e.g. `snmp`, `mnesia`, `ssl` |

## Web UI packages

| Section | Content |
|---|---|
| Web UI packages | npm packages bundled into the web UI, with version and license |
| Web UI build tools | npm packages used only to build and test the web UI; not part of what is served |

The licence texts of all third-party components are in `LICENSE` and
`THIRD-PARTY-NOTICES.md` of the release.
