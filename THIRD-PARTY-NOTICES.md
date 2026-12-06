# Third-party notices

snmp2iec104 is licensed under the Apache License 2.0 (`LICENSE`). The
release tarball and the Docker image also contain the following third-party
software, each under its own license.

| Component | License | License text in the release |
|---|---|---|
| Erlang/OTP and ERTS (`erts-*`, `lib/` of the OTP applications) | Apache-2.0 | `LICENSE` (same text) |
| cowboy | ISC | `licenses/cowboy/LICENSE` |
| cowlib | ISC | `licenses/cowlib/LICENSE` |
| ranch | ISC | `licenses/ranch/LICENSE` |
| erl60870 (`iec60870`) | Apache-2.0 | `licenses/iec60870/LICENSE`, `licenses/iec60870/NOTICE` |
| Web UI packages (React, React Router, TanStack Query and their dependencies) | MIT | `lib/s2i_web-*/priv/www/THIRD-PARTY-LICENSES.txt` |
| Standard IETF and IANA MIB modules | BSD License (IETF Trust Legal Provisions, section 4) | `lib/s2i_snmp-*/priv/mibs/LICENSE.md` |

In the source tree, the MIB notice is
`apps/s2i_snmp/priv/mibs/LICENSE.md`, written by
`tools/update-mibs.escript`; the web UI notice is written by
`npm run build` (`frontend/scripts/licenses.mjs`).

The Docker image is based on `debian:<release>-slim`; the copyright files of
its Debian packages are in `/usr/share/doc/*/copyright`.
