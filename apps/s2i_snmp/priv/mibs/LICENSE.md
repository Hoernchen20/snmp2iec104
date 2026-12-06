# License of the bundled MIBs

The MIB modules in this directory are not covered by the snmp2iec104
license. They are Code Components extracted from IETF documents (RFCs) or
maintained by IANA, and are licensed by the IETF Trust under the BSD
License, as described in Section 4 of the IETF Trust's Legal Provisions
Relating to IETF Documents (https://trustee.ietf.org/license-info):

    Copyright (c) the IETF Trust and the persons identified as authors of
    the code (see the CONTACT-INFO and DESCRIPTION clauses of each
    module). All rights reserved.

    Redistribution and use in source and binary forms, with or without
    modification, are permitted provided that the following conditions
    are met:

    - Redistributions of source code must retain the above copyright
      notice, this list of conditions and the following disclaimer.

    - Redistributions in binary form must reproduce the above copyright
      notice, this list of conditions and the following disclaimer in the
      documentation and/or other materials provided with the
      distribution.

    - Neither the name of Internet Society, IETF or IETF Trust, nor the
      names of specific contributors, may be used to endorse or promote
      products derived from this software without specific prior written
      permission.

    THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS
    "AS IS" AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT
    LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR
    A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
    OWNER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL,
    SPECIAL, EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT
    LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR SERVICES; LOSS OF USE,
    DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER CAUSED AND ON ANY
    THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY, OR TORT
    (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
    OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.

Modules from RFCs published before November 2008 carry the copyright
notice of the Internet Society, or no notice at all. They are covered by
the Legal Provisions to the extent the IETF Trust holds the rights; their
original notices permit derivative works that assist in the
implementation of the RFC.

The modules taken from https://www.iana.org/assignments are IANA
registry files. IANA and the IETF Trust dedicate their rights in the
protocol registries to the public domain (CC0 1.0,
https://www.iana.org/help/licensing-terms); modules that carry the IETF
Trust's notice are also available under the BSD License above.

## Modifications

The IETF modules come from Debian's snmp-mibs-downloader, which corrects
some of them (rfcmibs.diff). `tools/update-mibs.escript` changes the
following modules further so that OTP's MIB compiler accepts them; each
of these files says so in its first line:

- `DISMAN-EVENT-MIB`: sysUpTimeInstance defined between the columns of a table
- `DISMAN-EXPRESSION-MIB`: sysUpTimeInstance defined between the columns of a table
- `INTEGRATED-SERVICES-MIB`: TestAndIncr not imported
- `SMUX-MIB`: imports from RFC1212 instead of RFC-1212
- `TOKEN-RING-RMON-MIB`: imports from RFC1271-MIB, now RMON-MIB
- `UPS-MIB`: TEXTUAL-CONVENTION not imported

## Sources

| Module | Source |
|---|---|
| `ACCOUNTING-CONTROL-MIB` | RFC 2513 (https://www.rfc-editor.org/rfc/rfc2513) |
| `ADSL-LINE-EXT-MIB` | RFC 3440 (https://www.rfc-editor.org/rfc/rfc3440) |
| `ADSL-LINE-MIB` | RFC 2662 (https://www.rfc-editor.org/rfc/rfc2662) |
| `ADSL-TC-MIB` | RFC 2662 (https://www.rfc-editor.org/rfc/rfc2662) |
| `ADSL2-LINE-MIB` | RFC 4706 (https://www.rfc-editor.org/rfc/rfc4706) |
| `ADSL2-LINE-TC-MIB` | RFC 4706 (https://www.rfc-editor.org/rfc/rfc4706) |
| `AGENTX-MIB` | RFC 2742 (https://www.rfc-editor.org/rfc/rfc2742) |
| `AGGREGATE-MIB` | RFC 4498 (https://www.rfc-editor.org/rfc/rfc4498) |
| `ALARM-MIB` | RFC 3877 (https://www.rfc-editor.org/rfc/rfc3877) |
| `APM-MIB` | RFC 3729 (https://www.rfc-editor.org/rfc/rfc3729) |
| `APPC-MIB` | RFC 2051 (https://www.rfc-editor.org/rfc/rfc2051) |
| `APPLETALK-MIB` | RFC 1742 (https://www.rfc-editor.org/rfc/rfc1742) |
| `APPLICATION-MIB` | RFC 2564 (https://www.rfc-editor.org/rfc/rfc2564) |
| `APPN-DLUR-MIB` | RFC 2232 (https://www.rfc-editor.org/rfc/rfc2232) |
| `APPN-MIB` | RFC 2455 (https://www.rfc-editor.org/rfc/rfc2455) |
| `APPN-TRAP-MIB` | RFC 2456 (https://www.rfc-editor.org/rfc/rfc2456) |
| `APS-MIB` | RFC 3498 (https://www.rfc-editor.org/rfc/rfc3498) |
| `ARC-MIB` | RFC 3878 (https://www.rfc-editor.org/rfc/rfc3878) |
| `ATM-ACCOUNTING-INFORMATION-MIB` | RFC 2512 (https://www.rfc-editor.org/rfc/rfc2512) |
| `ATM-MIB` | RFC 2515 (https://www.rfc-editor.org/rfc/rfc2515) |
| `ATM-TC-MIB` | RFC 2514 (https://www.rfc-editor.org/rfc/rfc2514) |
| `ATM2-MIB` | RFC 3606 (https://www.rfc-editor.org/rfc/rfc3606) |
| `BATTERY-MIB` | RFC 7577 (https://www.rfc-editor.org/rfc/rfc7577) |
| `BFD-STD-MIB` | RFC 7331 (https://www.rfc-editor.org/rfc/rfc7331) |
| `BFD-TC-STD-MIB` | RFC 7330 (https://www.rfc-editor.org/rfc/rfc7330) |
| `BGP-MPLS-LAYER3-VPN-MULTICAST-MIB` | RFC 8503 (https://www.rfc-editor.org/rfc/rfc8503) |
| `BGP4-MIB` | RFC 4273 (https://www.rfc-editor.org/rfc/rfc4273) |
| `BRIDGE-MIB` | RFC 4188 (https://www.rfc-editor.org/rfc/rfc4188) |
| `CAPWAP-BASE-MIB` | RFC 5833 (https://www.rfc-editor.org/rfc/rfc5833) |
| `CAPWAP-DOT11-MIB` | RFC 5834 (https://www.rfc-editor.org/rfc/rfc5834) |
| `CIRCUIT-IF-MIB` | RFC 3201 (https://www.rfc-editor.org/rfc/rfc3201) |
| `COPS-CLIENT-MIB` | RFC 2940 (https://www.rfc-editor.org/rfc/rfc2940) |
| `DIAL-CONTROL-MIB` | RFC 2128 (https://www.rfc-editor.org/rfc/rfc2128) |
| `DIFFSERV-CONFIG-MIB` | RFC 3747 (https://www.rfc-editor.org/rfc/rfc3747) |
| `DIFFSERV-DSCP-TC` | RFC 3289 (https://www.rfc-editor.org/rfc/rfc3289) |
| `DIFFSERV-MIB` | RFC 3289 (https://www.rfc-editor.org/rfc/rfc3289) |
| `DIRECTORY-SERVER-MIB` | RFC 2605 (https://www.rfc-editor.org/rfc/rfc2605) |
| `DISMAN-EVENT-MIB` | RFC 2981 (https://www.rfc-editor.org/rfc/rfc2981) |
| `DISMAN-EXPRESSION-MIB` | RFC 2982 (https://www.rfc-editor.org/rfc/rfc2982) |
| `DISMAN-NSLOOKUP-MIB` | RFC 4560 (https://www.rfc-editor.org/rfc/rfc4560) |
| `DISMAN-PING-MIB` | RFC 4560 (https://www.rfc-editor.org/rfc/rfc4560) |
| `DISMAN-SCHEDULE-MIB` | RFC 3231 (https://www.rfc-editor.org/rfc/rfc3231) |
| `DISMAN-SCRIPT-MIB` | RFC 3165 (https://www.rfc-editor.org/rfc/rfc3165) |
| `DISMAN-TRACEROUTE-MIB` | RFC 4560 (https://www.rfc-editor.org/rfc/rfc4560) |
| `DOCS-BPI-MIB` | RFC 3083 (https://www.rfc-editor.org/rfc/rfc3083) |
| `DOCS-CABLE-DEVICE-MIB` | RFC 4639 (https://www.rfc-editor.org/rfc/rfc4639) |
| `DOCS-IETF-BPI2-MIB` | RFC 4131 (https://www.rfc-editor.org/rfc/rfc4131) |
| `DOCS-IETF-CABLE-DEVICE-NOTIFICATION-MIB` | RFC 4547 (https://www.rfc-editor.org/rfc/rfc4547) |
| `DOCS-IETF-QOS-MIB` | RFC 4323 (https://www.rfc-editor.org/rfc/rfc4323) |
| `DOCS-IETF-SUBMGT-MIB` | RFC 4036 (https://www.rfc-editor.org/rfc/rfc4036) |
| `DOCS-IF-MIB` | RFC 4546 (https://www.rfc-editor.org/rfc/rfc4546) |
| `DOT12-IF-MIB` | RFC 2020 (https://www.rfc-editor.org/rfc/rfc2020) |
| `DOT12-RPTR-MIB` | RFC 2266 (https://www.rfc-editor.org/rfc/rfc2266) |
| `DOT3-EPON-MIB` | RFC 4837 (https://www.rfc-editor.org/rfc/rfc4837) |
| `DOT3-OAM-MIB` | RFC 4878 (https://www.rfc-editor.org/rfc/rfc4878) |
| `DS0-MIB` | RFC 2494 (https://www.rfc-editor.org/rfc/rfc2494) |
| `DS0BUNDLE-MIB` | RFC 2494 (https://www.rfc-editor.org/rfc/rfc2494) |
| `DS1-MIB` | RFC 4805 (https://www.rfc-editor.org/rfc/rfc4805) |
| `DS3-MIB` | RFC 3896 (https://www.rfc-editor.org/rfc/rfc3896) |
| `DSLite-MIB` | RFC 7870 (https://www.rfc-editor.org/rfc/rfc7870) |
| `DSMON-MIB` | RFC 3287 (https://www.rfc-editor.org/rfc/rfc3287) |
| `DVB-RCS-MIB` | RFC 5728 (https://www.rfc-editor.org/rfc/rfc5728) |
| `EBN-MIB` | RFC 2457 (https://www.rfc-editor.org/rfc/rfc2457) |
| `EFM-CU-MIB` | RFC 5066 (https://www.rfc-editor.org/rfc/rfc5066) |
| `ENERGY-OBJECT-CONTEXT-MIB` | RFC 7461 (https://www.rfc-editor.org/rfc/rfc7461) |
| `ENERGY-OBJECT-MIB` | RFC 7460 (https://www.rfc-editor.org/rfc/rfc7460) |
| `ENTITY-MIB` | RFC 6933 (https://www.rfc-editor.org/rfc/rfc6933) |
| `ENTITY-SENSOR-MIB` | RFC 3433 (https://www.rfc-editor.org/rfc/rfc3433) |
| `ENTITY-STATE-MIB` | RFC 4268 (https://www.rfc-editor.org/rfc/rfc4268) |
| `ENTITY-STATE-TC-MIB` | RFC 4268 (https://www.rfc-editor.org/rfc/rfc4268) |
| `ETHER-CHIPSET-MIB` | RFC 2666 (https://www.rfc-editor.org/rfc/rfc2666) |
| `ETHER-WIS` | RFC 3637 (https://www.rfc-editor.org/rfc/rfc3637) |
| `EtherLike-MIB` | RFC 3635 (https://www.rfc-editor.org/rfc/rfc3635) |
| `FC-MGMT-MIB` | RFC 4044 (https://www.rfc-editor.org/rfc/rfc4044) |
| `FCIP-MGMT-MIB` | RFC 4404 (https://www.rfc-editor.org/rfc/rfc4404) |
| `FDDI-SMT73-MIB` | RFC 1512 (https://www.rfc-editor.org/rfc/rfc1512) |
| `FIBRE-CHANNEL-FE-MIB` | RFC 2837 (https://www.rfc-editor.org/rfc/rfc2837) |
| `FLOAT-TC-MIB` | RFC 6340 (https://www.rfc-editor.org/rfc/rfc6340) |
| `FLOW-METER-MIB` | RFC 2720 (https://www.rfc-editor.org/rfc/rfc2720) |
| `FORCES-MIB` | RFC 5813 (https://www.rfc-editor.org/rfc/rfc5813) |
| `FR-ATM-PVC-SERVICE-IWF-MIB` | RFC 2955 (https://www.rfc-editor.org/rfc/rfc2955) |
| `FR-MFR-MIB` | RFC 3020 (https://www.rfc-editor.org/rfc/rfc3020) |
| `FRAME-RELAY-DTE-MIB` | RFC 2115 (https://www.rfc-editor.org/rfc/rfc2115) |
| `FRNETSERV-MIB` | RFC 2954 (https://www.rfc-editor.org/rfc/rfc2954) |
| `FRSLD-MIB` | RFC 3202 (https://www.rfc-editor.org/rfc/rfc3202) |
| `Finisher-MIB` | RFC 3806 (https://www.rfc-editor.org/rfc/rfc3806) |
| `G9981-MIB` | RFC 6768 (https://www.rfc-editor.org/rfc/rfc6768) |
| `G9982-MIB` | RFC 6767 (https://www.rfc-editor.org/rfc/rfc6767) |
| `G9983-MIB` | RFC 6766 (https://www.rfc-editor.org/rfc/rfc6766) |
| `GBOND-MIB` | RFC 6765 (https://www.rfc-editor.org/rfc/rfc6765) |
| `GMPLS-LABEL-STD-MIB` | RFC 4803 (https://www.rfc-editor.org/rfc/rfc4803) |
| `GMPLS-LSR-STD-MIB` | RFC 4803 (https://www.rfc-editor.org/rfc/rfc4803) |
| `GMPLS-TC-STD-MIB` | RFC 4801 (https://www.rfc-editor.org/rfc/rfc4801) |
| `GMPLS-TE-STD-MIB` | RFC 4802 (https://www.rfc-editor.org/rfc/rfc4802) |
| `GSMP-MIB` | RFC 3295 (https://www.rfc-editor.org/rfc/rfc3295) |
| `HC-ALARM-MIB` | RFC 3434 (https://www.rfc-editor.org/rfc/rfc3434) |
| `HC-PerfHist-TC-MIB` | RFC 3705 (https://www.rfc-editor.org/rfc/rfc3705) |
| `HC-RMON-MIB` | RFC 3273 (https://www.rfc-editor.org/rfc/rfc3273) |
| `HCNUM-TC` | RFC 2856 (https://www.rfc-editor.org/rfc/rfc2856) |
| `HDSL2-SHDSL-LINE-MIB` | RFC 4319 (https://www.rfc-editor.org/rfc/rfc4319) |
| `HOST-RESOURCES-MIB` | RFC 2790 (https://www.rfc-editor.org/rfc/rfc2790) |
| `HOST-RESOURCES-TYPES` | RFC 2790 (https://www.rfc-editor.org/rfc/rfc2790) |
| `IANA-ADDRESS-FAMILY-NUMBERS-MIB` | IANA, https://www.iana.org/assignments/ianaaddressfamilynumbers-mib/ianaaddressfamilynumbers-mib |
| `IANA-BFD-TC-STD-MIB` | IANA, https://www.iana.org/assignments/ianabfdtcstd-mib/ianabfdtcstd-mib |
| `IANA-CHARSET-MIB` | IANA, https://www.iana.org/assignments/ianacharset-mib/ianacharset-mib |
| `IANA-ENERGY-RELATION-MIB` | IANA, https://www.iana.org/assignments/ianaenergyrelation-mib/ianaenergyrelation-mib |
| `IANA-ENTITY-MIB` | IANA, https://www.iana.org/assignments/ianaentity-mib/ianaentity-mib |
| `IANA-FINISHER-MIB` | IANA, https://www.iana.org/assignments/ianafinisher-mib/ianafinisher-mib |
| `IANA-GBOND-TC-MIB` | IANA, https://www.iana.org/assignments/ianagbondtc-mib/ianagbondtc-mib |
| `IANA-GMPLS-TC-MIB` | IANA, https://www.iana.org/assignments/ianagmplstc-mib/ianagmplstc-mib |
| `IANA-IPPM-METRICS-REGISTRY-MIB` | IANA, https://www.iana.org/assignments/ianaippmmetricsregistry-mib/ianaippmmetricsregistry-mib |
| `IANA-ITU-ALARM-TC-MIB` | IANA, https://www.iana.org/assignments/ianaitualarmtc-mib/ianaitualarmtc-mib |
| `IANA-LANGUAGE-MIB` | IANA, https://www.iana.org/assignments/ianalanguage-mib/ianalanguage-mib |
| `IANA-MALLOC-MIB` | IANA, https://www.iana.org/assignments/ianamalloc-mib/ianamalloc-mib |
| `IANA-MAU-MIB` | IANA, https://www.iana.org/assignments/ianamau-mib/ianamau-mib |
| `IANA-OLSRv2-LINK-METRIC-TYPE-MIB` | IANA, https://www.iana.org/assignments/ianaolsrv2linkmetrictype-mib/ianaolsrv2linkmetrictype-mib |
| `IANA-PRINTER-MIB` | IANA, https://www.iana.org/assignments/ianaprinter-mib/ianaprinter-mib |
| `IANA-PWE3-MIB` | RFC 5601 (https://www.rfc-editor.org/rfc/rfc5601) |
| `IANA-RTPROTO-MIB` | IANA, https://www.iana.org/assignments/ianaiprouteprotocol-mib/ianaiprouteprotocol-mib |
| `IANA-SMF-MIB` | IANA, https://www.iana.org/assignments/ianasmf-mib/ianasmf-mib |
| `IANA-STORAGE-MEDIA-TYPE-MIB` | IANA, https://www.iana.org/assignments/ianastoragemediatype-mib/ianastoragemediatype-mib |
| `IANAPowerStateSet-MIB` | IANA, https://www.iana.org/assignments/ianapowerstateset-mib/ianapowerstateset-mib |
| `IANATn3270eTC-MIB` | IANA, https://www.iana.org/assignments/ianatn3270etc-mib/ianatn3270etc-mib |
| `IANAifType-MIB` | IANA, https://www.iana.org/assignments/ianaiftype-mib/ianaiftype-mib |
| `IBM-6611-APPN-MIB` | RFC 1593 (https://www.rfc-editor.org/rfc/rfc1593) |
| `IF-CAP-STACK-MIB` | RFC 5066 (https://www.rfc-editor.org/rfc/rfc5066) |
| `IF-INVERTED-STACK-MIB` | RFC 2864 (https://www.rfc-editor.org/rfc/rfc2864) |
| `IF-MIB` | RFC 2863 (https://www.rfc-editor.org/rfc/rfc2863) |
| `IFCP-MGMT-MIB` | RFC 6173 (https://www.rfc-editor.org/rfc/rfc6173) |
| `IGMP-STD-MIB` | RFC 2933 (https://www.rfc-editor.org/rfc/rfc2933) |
| `INTEGRATED-SERVICES-GUARANTEED-MIB` | RFC 2214 (https://www.rfc-editor.org/rfc/rfc2214) |
| `INTEGRATED-SERVICES-MIB` | RFC 2213 (https://www.rfc-editor.org/rfc/rfc2213) |
| `INTERFACETOPN-MIB` | RFC 3144 (https://www.rfc-editor.org/rfc/rfc3144) |
| `IP-FORWARD-MIB` | RFC 4292 (https://www.rfc-editor.org/rfc/rfc4292) |
| `IP-MIB` | RFC 4293 (https://www.rfc-editor.org/rfc/rfc4293) |
| `IPFIX-MIB` | RFC 6615 (https://www.rfc-editor.org/rfc/rfc6615) |
| `IPFIX-SELECTOR-MIB` | RFC 5815 (https://www.rfc-editor.org/rfc/rfc5815) |
| `IPMCAST-MIB` | RFC 5132 (https://www.rfc-editor.org/rfc/rfc5132) |
| `IPMROUTE-STD-MIB` | RFC 2932 (https://www.rfc-editor.org/rfc/rfc2932) |
| `IPOA-MIB` | RFC 2320 (https://www.rfc-editor.org/rfc/rfc2320) |
| `IPS-AUTH-MIB` | RFC 4545 (https://www.rfc-editor.org/rfc/rfc4545) |
| `IPSEC-SPD-MIB` | RFC 4807 (https://www.rfc-editor.org/rfc/rfc4807) |
| `IPV6-FLOW-LABEL-MIB` | RFC 3595 (https://www.rfc-editor.org/rfc/rfc3595) |
| `IPV6-MLD-MIB` | RFC 3019 (https://www.rfc-editor.org/rfc/rfc3019) |
| `ISCSI-MIB` | RFC 7147 (https://www.rfc-editor.org/rfc/rfc7147) |
| `ISIS-MIB` | RFC 4444 (https://www.rfc-editor.org/rfc/rfc4444) |
| `ISNS-MIB` | RFC 4939 (https://www.rfc-editor.org/rfc/rfc4939) |
| `ITU-ALARM-MIB` | RFC 3877 (https://www.rfc-editor.org/rfc/rfc3877) |
| `ITU-ALARM-TC-MIB` | RFC 3877 (https://www.rfc-editor.org/rfc/rfc3877) |
| `Job-Monitoring-MIB` | RFC 2707 (https://www.rfc-editor.org/rfc/rfc2707) |
| `L2L3-VPN-MULTICAST-MIB` | RFC 8502 (https://www.rfc-editor.org/rfc/rfc8502) |
| `L2L3-VPN-MULTICAST-TC-MIB` | RFC 8502 (https://www.rfc-editor.org/rfc/rfc8502) |
| `L2TP-MIB` | RFC 3371 (https://www.rfc-editor.org/rfc/rfc3371) |
| `LANGTAG-TC-MIB` | RFC 5131 (https://www.rfc-editor.org/rfc/rfc5131) |
| `LISP-MIB` | RFC 7052 (https://www.rfc-editor.org/rfc/rfc7052) |
| `LMP-MIB` | RFC 4631 (https://www.rfc-editor.org/rfc/rfc4631) |
| `LOWPAN-MIB` | RFC 7388 (https://www.rfc-editor.org/rfc/rfc7388) |
| `MALLOC-MIB` | RFC 3559 (https://www.rfc-editor.org/rfc/rfc3559) |
| `MAP-E-MIB` | RFC 8389 (https://www.rfc-editor.org/rfc/rfc8389) |
| `MAU-MIB` | RFC 4836 (https://www.rfc-editor.org/rfc/rfc4836) |
| `MGMD-STD-MIB` | RFC 5519 (https://www.rfc-editor.org/rfc/rfc5519) |
| `MIDCOM-MIB` | RFC 5190 (https://www.rfc-editor.org/rfc/rfc5190) |
| `MOBILEIPV6-MIB` | RFC 4295 (https://www.rfc-editor.org/rfc/rfc4295) |
| `MPLS-FRR-FACILITY-STD-MIB` | RFC 6445 (https://www.rfc-editor.org/rfc/rfc6445) |
| `MPLS-FRR-GENERAL-STD-MIB` | RFC 6445 (https://www.rfc-editor.org/rfc/rfc6445) |
| `MPLS-FRR-ONE2ONE-STD-MIB` | RFC 6445 (https://www.rfc-editor.org/rfc/rfc6445) |
| `MPLS-FTN-STD-MIB` | RFC 3814 (https://www.rfc-editor.org/rfc/rfc3814) |
| `MPLS-ID-STD-MIB` | RFC 7453 (https://www.rfc-editor.org/rfc/rfc7453) |
| `MPLS-L3VPN-STD-MIB` | RFC 4382 (https://www.rfc-editor.org/rfc/rfc4382) |
| `MPLS-LC-ATM-STD-MIB` | RFC 4368 (https://www.rfc-editor.org/rfc/rfc4368) |
| `MPLS-LC-FR-STD-MIB` | RFC 4368 (https://www.rfc-editor.org/rfc/rfc4368) |
| `MPLS-LPS-MIB` | RFC 8150 (https://www.rfc-editor.org/rfc/rfc8150) |
| `MPLS-LSR-EXT-STD-MIB` | RFC 7453 (https://www.rfc-editor.org/rfc/rfc7453) |
| `MPLS-LSR-STD-MIB` | RFC 3813 (https://www.rfc-editor.org/rfc/rfc3813) |
| `MPLS-OAM-ID-STD-MIB` | RFC 7697 (https://www.rfc-editor.org/rfc/rfc7697) |
| `MPLS-TC-EXT-STD-MIB` | RFC 7453 (https://www.rfc-editor.org/rfc/rfc7453) |
| `MPLS-TC-STD-MIB` | RFC 3811 (https://www.rfc-editor.org/rfc/rfc3811) |
| `MPLS-TE-EXT-STD-MIB` | RFC 7453 (https://www.rfc-editor.org/rfc/rfc7453) |
| `MPLS-TE-STD-MIB` | RFC 3812 (https://www.rfc-editor.org/rfc/rfc3812) |
| `MSDP-MIB` | RFC 4624 (https://www.rfc-editor.org/rfc/rfc4624) |
| `Modem-MIB` | RFC 1696 (https://www.rfc-editor.org/rfc/rfc1696) |
| `NAT-MIB` | RFC 7658 (https://www.rfc-editor.org/rfc/rfc7658) |
| `NATV2-MIB` | RFC 7659 (https://www.rfc-editor.org/rfc/rfc7659) |
| `NEMO-MIB` | RFC 5488 (https://www.rfc-editor.org/rfc/rfc5488) |
| `NETWORK-SERVICES-MIB` | RFC 2788 (https://www.rfc-editor.org/rfc/rfc2788) |
| `NHDP-MIB` | RFC 7939 (https://www.rfc-editor.org/rfc/rfc7939) |
| `NHRP-MIB` | RFC 2677 (https://www.rfc-editor.org/rfc/rfc2677) |
| `NOTIFICATION-LOG-MIB` | RFC 3014 (https://www.rfc-editor.org/rfc/rfc3014) |
| `NTPv4-MIB` | RFC 5907 (https://www.rfc-editor.org/rfc/rfc5907) |
| `OLSRv2-MIB` | RFC 7184 (https://www.rfc-editor.org/rfc/rfc7184) |
| `OPT-IF-MIB` | RFC 3591 (https://www.rfc-editor.org/rfc/rfc3591) |
| `OSPF-MIB` | RFC 4750 (https://www.rfc-editor.org/rfc/rfc4750) |
| `OSPF-TRAP-MIB` | RFC 4750 (https://www.rfc-editor.org/rfc/rfc4750) |
| `OSPFV3-MIB` | RFC 5643 (https://www.rfc-editor.org/rfc/rfc5643) |
| `P-BRIDGE-MIB` | RFC 4363 (https://www.rfc-editor.org/rfc/rfc4363) |
| `PARALLEL-MIB` | RFC 1660 (https://www.rfc-editor.org/rfc/rfc1660) |
| `PCE-PCEP-MIB` | RFC 7420 (https://www.rfc-editor.org/rfc/rfc7420) |
| `PIM-BSR-MIB` | RFC 5240 (https://www.rfc-editor.org/rfc/rfc5240) |
| `PIM-MIB` | RFC 2934 (https://www.rfc-editor.org/rfc/rfc2934) |
| `PIM-STD-MIB` | RFC 5060 (https://www.rfc-editor.org/rfc/rfc5060) |
| `PINT-MIB` | RFC 3055 (https://www.rfc-editor.org/rfc/rfc3055) |
| `PKTC-IETF-EVENT-MIB` | RFC 5428 (https://www.rfc-editor.org/rfc/rfc5428) |
| `PKTC-IETF-MTA-MIB` | RFC 4682 (https://www.rfc-editor.org/rfc/rfc4682) |
| `PKTC-IETF-SIG-MIB` | RFC 5098 (https://www.rfc-editor.org/rfc/rfc5098) |
| `PMIPV6-MIB` | RFC 6475 (https://www.rfc-editor.org/rfc/rfc6475) |
| `PMIPV6-TC-MIB` | RFC 6475 (https://www.rfc-editor.org/rfc/rfc6475) |
| `POLICY-BASED-MANAGEMENT-MIB` | RFC 4011 (https://www.rfc-editor.org/rfc/rfc4011) |
| `POWER-ATTRIBUTES-MIB` | RFC 7460 (https://www.rfc-editor.org/rfc/rfc7460) |
| `POWER-ETHERNET-MIB` | RFC 3621 (https://www.rfc-editor.org/rfc/rfc3621) |
| `PPP-BRIDGE-NCP-MIB` | RFC 1474 (https://www.rfc-editor.org/rfc/rfc1474) |
| `PPP-IP-NCP-MIB` | RFC 1473 (https://www.rfc-editor.org/rfc/rfc1473) |
| `PPP-LCP-MIB` | RFC 1471 (https://www.rfc-editor.org/rfc/rfc1471) |
| `PPP-SEC-MIB` | RFC 1472 (https://www.rfc-editor.org/rfc/rfc1472) |
| `PSAMP-MIB` | RFC 6727 (https://www.rfc-editor.org/rfc/rfc6727) |
| `PTOPO-MIB` | RFC 2922 (https://www.rfc-editor.org/rfc/rfc2922) |
| `PW-ATM-MIB` | RFC 5605 (https://www.rfc-editor.org/rfc/rfc5605) |
| `PW-CEP-STD-MIB` | RFC 6240 (https://www.rfc-editor.org/rfc/rfc6240) |
| `PW-ENET-STD-MIB` | RFC 5603 (https://www.rfc-editor.org/rfc/rfc5603) |
| `PW-MPLS-STD-MIB` | RFC 5602 (https://www.rfc-editor.org/rfc/rfc5602) |
| `PW-STD-MIB` | RFC 5601 (https://www.rfc-editor.org/rfc/rfc5601) |
| `PW-TC-STD-MIB` | RFC 5542 (https://www.rfc-editor.org/rfc/rfc5542) |
| `PW-TDM-MIB` | RFC 5604 (https://www.rfc-editor.org/rfc/rfc5604) |
| `PerfHist-TC-MIB` | RFC 3593 (https://www.rfc-editor.org/rfc/rfc3593) |
| `Printer-MIB` | RFC 3805 (https://www.rfc-editor.org/rfc/rfc3805) |
| `Q-BRIDGE-MIB` | RFC 4363 (https://www.rfc-editor.org/rfc/rfc4363) |
| `RADIUS-ACC-CLIENT-MIB` | RFC 4670 (https://www.rfc-editor.org/rfc/rfc4670) |
| `RADIUS-ACC-SERVER-MIB` | RFC 4671 (https://www.rfc-editor.org/rfc/rfc4671) |
| `RADIUS-AUTH-CLIENT-MIB` | RFC 4668 (https://www.rfc-editor.org/rfc/rfc4668) |
| `RADIUS-AUTH-SERVER-MIB` | RFC 4669 (https://www.rfc-editor.org/rfc/rfc4669) |
| `RADIUS-DYNAUTH-CLIENT-MIB` | RFC 4672 (https://www.rfc-editor.org/rfc/rfc4672) |
| `RADIUS-DYNAUTH-SERVER-MIB` | RFC 4673 (https://www.rfc-editor.org/rfc/rfc4673) |
| `RAQMON-MIB` | RFC 4711 (https://www.rfc-editor.org/rfc/rfc4711) |
| `RBRIDGE-MIB` | RFC 6850 (https://www.rfc-editor.org/rfc/rfc6850) |
| `RFC1381-MIB` | RFC 1381 (https://www.rfc-editor.org/rfc/rfc1381) |
| `RFC1414-MIB` | RFC 1414 (https://www.rfc-editor.org/rfc/rfc1414) |
| `RIPv2-MIB` | RFC 1724 (https://www.rfc-editor.org/rfc/rfc1724) |
| `RMON-MIB` | RFC 2819 (https://www.rfc-editor.org/rfc/rfc2819) |
| `RMON2-MIB` | RFC 4502 (https://www.rfc-editor.org/rfc/rfc4502) |
| `ROHC-MIB` | RFC 3816 (https://www.rfc-editor.org/rfc/rfc3816) |
| `ROHC-RTP-MIB` | RFC 3816 (https://www.rfc-editor.org/rfc/rfc3816) |
| `ROHC-UNCOMPRESSED-MIB` | RFC 3816 (https://www.rfc-editor.org/rfc/rfc3816) |
| `RPKI-ROUTER-MIB` | RFC 6945 (https://www.rfc-editor.org/rfc/rfc6945) |
| `RS-232-MIB` | RFC 1659 (https://www.rfc-editor.org/rfc/rfc1659) |
| `RSERPOOL-MIB` | RFC 5525 (https://www.rfc-editor.org/rfc/rfc5525) |
| `RSTP-MIB` | RFC 4318 (https://www.rfc-editor.org/rfc/rfc4318) |
| `RTP-MIB` | RFC 2959 (https://www.rfc-editor.org/rfc/rfc2959) |
| `SCSI-MIB` | RFC 4455 (https://www.rfc-editor.org/rfc/rfc4455) |
| `SCTP-MIB` | RFC 3873 (https://www.rfc-editor.org/rfc/rfc3873) |
| `SFLOW-MIB` | RFC 3176 (https://www.rfc-editor.org/rfc/rfc3176) |
| `SIP-COMMON-MIB` | RFC 4780 (https://www.rfc-editor.org/rfc/rfc4780) |
| `SIP-MIB` | RFC 1694 (https://www.rfc-editor.org/rfc/rfc1694) |
| `SIP-SERVER-MIB` | RFC 4780 (https://www.rfc-editor.org/rfc/rfc4780) |
| `SIP-TC-MIB` | RFC 4780 (https://www.rfc-editor.org/rfc/rfc4780) |
| `SIP-UA-MIB` | RFC 4780 (https://www.rfc-editor.org/rfc/rfc4780) |
| `SLAPM-MIB` | RFC 2758 (https://www.rfc-editor.org/rfc/rfc2758) |
| `SMF-MIB` | RFC 7367 (https://www.rfc-editor.org/rfc/rfc7367) |
| `SMON-MIB` | RFC 2613 (https://www.rfc-editor.org/rfc/rfc2613) |
| `SMUX-MIB` | RFC 1227 (https://www.rfc-editor.org/rfc/rfc1227) |
| `SNA-NAU-MIB` | RFC 1666 (https://www.rfc-editor.org/rfc/rfc1666) |
| `SNMP-IEEE802-TM-MIB` | RFC 4789 (https://www.rfc-editor.org/rfc/rfc4789) |
| `SNMP-PROXY-MIB` | RFC 3413 (https://www.rfc-editor.org/rfc/rfc3413) |
| `SNMP-REPEATER-MIB` | RFC 2108 (https://www.rfc-editor.org/rfc/rfc2108) |
| `SNMP-SSH-TM-MIB` | RFC 5592 (https://www.rfc-editor.org/rfc/rfc5592) |
| `SNMP-TLS-TM-MIB` | RFC 6353 (https://www.rfc-editor.org/rfc/rfc6353) |
| `SNMP-TSM-MIB` | RFC 5591 (https://www.rfc-editor.org/rfc/rfc5591) |
| `SNMP-USM-DH-OBJECTS-MIB` | RFC 2786 (https://www.rfc-editor.org/rfc/rfc2786) |
| `SNMP-VACM-AAA-MIB` | RFC 6065 (https://www.rfc-editor.org/rfc/rfc6065) |
| `SOFTWIRE-MESH-MIB` | RFC 7856 (https://www.rfc-editor.org/rfc/rfc7856) |
| `SONET-MIB` | RFC 3592 (https://www.rfc-editor.org/rfc/rfc3592) |
| `SOURCE-ROUTING-MIB` | RFC 1525 (https://www.rfc-editor.org/rfc/rfc1525) |
| `SSPM-MIB` | RFC 4149 (https://www.rfc-editor.org/rfc/rfc4149) |
| `SYSAPPL-MIB` | RFC 2287 (https://www.rfc-editor.org/rfc/rfc2287) |
| `SYSLOG-MSG-MIB` | RFC 5676 (https://www.rfc-editor.org/rfc/rfc5676) |
| `SYSLOG-TC-MIB` | RFC 5427 (https://www.rfc-editor.org/rfc/rfc5427) |
| `T11-FC-FABRIC-ADDR-MGR-MIB` | RFC 4439 (https://www.rfc-editor.org/rfc/rfc4439) |
| `T11-FC-FABRIC-CONFIG-SERVER-MIB` | RFC 4935 (https://www.rfc-editor.org/rfc/rfc4935) |
| `T11-FC-FABRIC-LOCK-MIB` | RFC 4936 (https://www.rfc-editor.org/rfc/rfc4936) |
| `T11-FC-FSPF-MIB` | RFC 4626 (https://www.rfc-editor.org/rfc/rfc4626) |
| `T11-FC-NAME-SERVER-MIB` | RFC 4438 (https://www.rfc-editor.org/rfc/rfc4438) |
| `T11-FC-ROUTE-MIB` | RFC 4625 (https://www.rfc-editor.org/rfc/rfc4625) |
| `T11-FC-RSCN-MIB` | RFC 4983 (https://www.rfc-editor.org/rfc/rfc4983) |
| `T11-FC-SP-AUTHENTICATION-MIB` | RFC 5324 (https://www.rfc-editor.org/rfc/rfc5324) |
| `T11-FC-SP-POLICY-MIB` | RFC 5324 (https://www.rfc-editor.org/rfc/rfc5324) |
| `T11-FC-SP-SA-MIB` | RFC 5324 (https://www.rfc-editor.org/rfc/rfc5324) |
| `T11-FC-SP-TC-MIB` | RFC 5324 (https://www.rfc-editor.org/rfc/rfc5324) |
| `T11-FC-SP-ZONING-MIB` | RFC 5324 (https://www.rfc-editor.org/rfc/rfc5324) |
| `T11-FC-VIRTUAL-FABRIC-MIB` | RFC 4747 (https://www.rfc-editor.org/rfc/rfc4747) |
| `T11-FC-ZONE-SERVER-MIB` | RFC 4936 (https://www.rfc-editor.org/rfc/rfc4936) |
| `T11-TC-MIB` | RFC 4439 (https://www.rfc-editor.org/rfc/rfc4439) |
| `TCP-ESTATS-MIB` | RFC 4898 (https://www.rfc-editor.org/rfc/rfc4898) |
| `TCP-MIB` | RFC 4022 (https://www.rfc-editor.org/rfc/rfc4022) |
| `TE-LINK-STD-MIB` | RFC 4220 (https://www.rfc-editor.org/rfc/rfc4220) |
| `TE-MIB` | RFC 3970 (https://www.rfc-editor.org/rfc/rfc3970) |
| `TED-MIB` | RFC 6825 (https://www.rfc-editor.org/rfc/rfc6825) |
| `TIME-AGGREGATE-MIB` | RFC 4498 (https://www.rfc-editor.org/rfc/rfc4498) |
| `TN3270E-MIB` | RFC 2561 (https://www.rfc-editor.org/rfc/rfc2561) |
| `TN3270E-RT-MIB` | RFC 2562 (https://www.rfc-editor.org/rfc/rfc2562) |
| `TOKEN-RING-RMON-MIB` | RFC 1513 (https://www.rfc-editor.org/rfc/rfc1513) |
| `TOKENRING-MIB` | RFC 1748 (https://www.rfc-editor.org/rfc/rfc1748) |
| `TOKENRING-STATION-SR-MIB` | RFC 1749 (https://www.rfc-editor.org/rfc/rfc1749) |
| `TPM-MIB` | RFC 4150 (https://www.rfc-editor.org/rfc/rfc4150) |
| `TRIP-MIB` | RFC 3872 (https://www.rfc-editor.org/rfc/rfc3872) |
| `TRIP-TC-MIB` | RFC 3872 (https://www.rfc-editor.org/rfc/rfc3872) |
| `TUNNEL-MIB` | RFC 4087 (https://www.rfc-editor.org/rfc/rfc4087) |
| `UDP-MIB` | RFC 4113 (https://www.rfc-editor.org/rfc/rfc4113) |
| `UDPLITE-MIB` | RFC 5097 (https://www.rfc-editor.org/rfc/rfc5097) |
| `UPS-MIB` | RFC 1628 (https://www.rfc-editor.org/rfc/rfc1628) |
| `URI-TC-MIB` | RFC 5017 (https://www.rfc-editor.org/rfc/rfc5017) |
| `UUID-TC-MIB` | RFC 6933 (https://www.rfc-editor.org/rfc/rfc6933) |
| `VDSL-LINE-EXT-MCM-MIB` | RFC 4070 (https://www.rfc-editor.org/rfc/rfc4070) |
| `VDSL-LINE-EXT-SCM-MIB` | RFC 4069 (https://www.rfc-editor.org/rfc/rfc4069) |
| `VDSL-LINE-MIB` | RFC 3728 (https://www.rfc-editor.org/rfc/rfc3728) |
| `VDSL2-LINE-MIB` | RFC 5650 (https://www.rfc-editor.org/rfc/rfc5650) |
| `VDSL2-LINE-TC-MIB` | RFC 5650 (https://www.rfc-editor.org/rfc/rfc5650) |
| `VM-MIB` | RFC 7666 (https://www.rfc-editor.org/rfc/rfc7666) |
| `VPLS-BGP-MIB` | RFC 7257 (https://www.rfc-editor.org/rfc/rfc7257) |
| `VPLS-GENERIC-MIB` | RFC 7257 (https://www.rfc-editor.org/rfc/rfc7257) |
| `VPLS-LDP-MIB` | RFC 7257 (https://www.rfc-editor.org/rfc/rfc7257) |
| `VPN-TC-STD-MIB` | RFC 4265 (https://www.rfc-editor.org/rfc/rfc4265) |
| `VRRP-MIB` | RFC 2787 (https://www.rfc-editor.org/rfc/rfc2787) |
| `VRRPV3-MIB` | RFC 6527 (https://www.rfc-editor.org/rfc/rfc6527) |
| `WWW-MIB` | RFC 2594 (https://www.rfc-editor.org/rfc/rfc2594) |
