# TCP/IP Attack Lab: The Mitnick Attack

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](https://opensource.org/licenses/MIT)
[![License: CC BY 4.0](https://img.shields.io/badge/License-CC%20BY%204.0-orange.svg)](https://creativecommons.org/licenses/by/4.0/)

A CyberRangeCZ Platform sandbox + training definition for the SEED Labs
**"TCP/IP Attack Lab - Mitnick Attack"** practical session (PDF:
https://seedsecuritylabs.org/Labs_20.04/Files/Mitnick_Attack/Mitnick_Attack.pdf),
built using the structure of
[`library-junior-hacker`](https://github.com/cyberrangecz/library-junior-hacker)
as a template.

Students recreate the 1994 Kevin Mitnick TCP session-hijacking attack:
abuse an IP-address-based trust relationship (`rsh` / `.rhosts`) between
two hosts by sniffing a legitimate session, forging both TCP connections
`rsh` requires, and planting a passwordless backdoor.

## Game levels summary (20 points)

- recon with `nmap` to find the `rsh` service
- capture/analyze a legitimate `rsh` session with `tcpdump`/Wireshark
- set up and verify the `.rhosts` trust relationship
- simulate the SYN flood (ARP pin + take the trusted host offline)
- spoof both TCP connections `rsh` needs, with a provided scapy skeleton
- plant a `+ +` backdoor and loot the fully-owned host
- short closing question on mitigations

Every flag that could plausibly be shared between students (file
contents, a port number, a password) is generated per-sandbox - see
"Anti-cheating design" in `game_design.md`.

## Topology summary

| Host | Image | Flavor |
|---|---|---|
| attacker | seed-ubuntu-20.04 | m1.medium |
| x-terminal | seed-ubuntu-20.04 | m1.medium |
| trusted-server | seed-ubuntu-20.04 | m1.medium |
| router | debian-12-x86_64 | m1.medium |

All three hosts sit on one flat network, `mitnick-lan` (10.9.0.0/24),
matching the single Docker bridge network used in the original lab. This
is required for the sniffing/spoofing steps to work - do not split it.

## Repository layout

```
topology.yml           Sandbox topology (hosts, router, networks)
variables.yml          APG variables -> per-sandbox unique flags
training.json          CyberRangeCZ Linear Training Definition (10 levels)
game_design.md         Design notes, level table, anti-cheat design
provisioning/
  playbook.yml         Main Ansible playbook
  requirements.yml     Ansible Galaxy role dependencies
  roles/
    hosts/              common packages + sysctl needed on every host
    attacker/           tools, student login, scapy skeleton script
    x-terminal/         rshd, seed user, planted secrets
    trusted-server/     rsh client, seed user
```

## Before you run this with 30 students

1. **Verify spoofing/sniffing actually works on your platform.** See the
   "Known platform-dependent risk" section of `game_design.md` - this is
   the single biggest risk to the whole exercise and is specific to how
   your OpenStack/Neutron networking is configured, not something this
   repository can guarantee from the outside.
2. **Set the real image name.** `topology.yml` uses the placeholder image
   name `seed-ubuntu-20.04` for all three hosts (per your request to use a
   SEED image instead of Kali for the attacker). Change it to whatever
   name your platform's image catalog actually uses for the SEED Labs
   Ubuntu 20.04 base image (or any plain Ubuntu/Debian 20.04+ image - the
   provisioning installs everything else needed: `rsh-redone-server`,
   `rsh-redone-client`, `scapy`, `nmap`, `wireshark`/`tshark`).
3. **Confirm the `answer_variable_name` wiring.** This package assumes
   CyberRangeCZ's "APG Variables" feature exposes each `variables.yml`
   entry to Ansible under the exact same name, and that
   `training.json`'s `answer_variable_name` + `variant_answers: true`
   fields are the correct way to bind a level's correct answer to one of
   those generated values. This matches the current public documentation
   (`docs.crp.kypo.muni.cz` -> Sandboxes -> APG Variables), but that page
   itself does not show the exact Ansible variable name or confirm the
   training-definition field name byte-for-byte, so please do one test
   deploy and check that Level 4, 6 and 7 actually produce different,
   correct-looking flags on two separate sandboxes before rolling out to
   the whole class.
4. **Review `incorrect_answer_limit` and `estimated_duration`** against
   your class's actual time slot (currently ~110 minutes total across all
   levels) and adjust if needed.

## What I'd still want from you, if you can provide it

- Confirmation of the exact image name/ID for a SEED-Labs-style Ubuntu
  20.04 image (or any Ubuntu 20.04 image) in your platform's catalog, so
  `topology.yml` can be updated with the real value instead of the
  placeholder.
- Confirmation (or a pointer to internal docs) of how `answer_variable_name`
  in `training.json` is actually supposed to reference a `variables.yml`
  entry on your specific platform version, since the public docs page I
  could reach does not spell out the exact Ansible/JSON field names.
- Your class size assumption was 30 students - if you want the pool size,
  pool management or the `incorrect_answer_limit`/time budget tuned
  differently, let me know and I'll adjust `training.json`.

## License

Dual licensed, matching the template this repository is based on:

- Code (topology, Ansible, scripts): MIT License - see `LICENSE`.
- Game design / training content (`training.json`, `game_design.md`):
  Creative Commons Attribution 4.0 International (CC BY 4.0).

Based on:
- Game design and level structure adapted from the SEED Labs "TCP/IP
  Attack Lab - Mitnick Attack" by Wenliang Du, Syracuse University
  (https://seedsecuritylabs.org).
- Repository structure adapted from `library-junior-hacker`
  (https://github.com/cyberrangecz/library-junior-hacker), itself based on
  the game design from `junior-hacker`
  (https://gitlab.ics.muni.cz/muni-kypo-trainings/games/junior-hacker) by
  Miriam Gáliková, Cybersecurity Laboratory, Faculty of Informatics,
  Masaryk University.

See `ATTRIBUTION.txt`.
