# TCP/IP Attack Lab: The Mitnick Attack

Adapted for CyberRangeCZ Platform from the SEED Labs "TCP/IP Attack Lab -
Mitnick Attack" (https://seedsecuritylabs.org/Labs_20.04/Files/Mitnick_Attack/Mitnick_Attack.pdf),
using `library-junior-hacker` (https://github.com/cyberrangecz/library-junior-hacker)
as the structural template for this repository.

## Storyline

Reproduce the 1994 Kevin Mitnick TCP session-hijacking attack: exploit an
IP-address-based trust relationship (`rsh`/`.rhosts`) between two hosts by
sniffing a legitimate session, forging both TCP connections rsh requires,
and planting a passwordless backdoor.

## Level summary (20 points total)

| # | Level | Learning outcome | Points |
|---|-------|-------------------|--------|
| 1 | Recon | `nmap` service discovery, recognize `rshd` | 2 |
| 2 | Watch a legitimate session | tcpdump/Wireshark, understand rsh's 2-connection design | 2 |
| 3 | Set up the trust relationship | `.rhosts` semantics, file permissions | 2 |
| 4 | Verify trust & recover a secret | `rsh` as a client, IP-based auth in practice | 2 |
| 5 | Simulate the SYN flood | ARP caching/pinning, why the attacker silences the trusted host | 3 |
| 6 | Hijack the session & backdoor | raw TCP crafting with scapy, sequence/ack tracking, rsh wire format | 5 |
| 7 | Loot | post-exploitation, why trust relationships are dangerous | 3 |
| 8 | Why did this work? | mitigations: SSH over rsh, SYN cookies, ISN randomization | 1 |

## Anti-cheating design

All students share the same topology and task text, but the following
values are generated per sandbox by CyberRangeCZ's APG mechanism
(`variables.yml`) or are naturally unique per cloud VM, so a flag copied
from another student's screen will not be accepted:

- `trust_secret` (Level 4) - random text planted on `x-terminal`.
- the MAC address of `trusted-server` (Level 5) - naturally unique per VM.
- `stealth_port` (Level 6) - random port each student must use for their
  own forged stderr connection; delivered via
  `/home/trainee/mitnick/your_port.txt`, never shown in the task text.
- `hijack_proof` (Level 6) - random text the student's own forged command
  must write to `x-terminal`, then read back through their own backdoor.
- `loot_credentials` (Level 7) - random password planted on `x-terminal`.

See the comments at the top of `variables.yml` for exactly how these are
wired into provisioning and into `training.json`.

## Topology changes from the template

- `attacker`'s Kali image is replaced with the SEED Labs Ubuntu 20.04
  image (`image: seed-ubuntu-20.04`), per the request this repo was built
  for. Update that image name in `topology.yml` to whatever your image
  catalog actually calls it.
- All hosts and the router use flavor `m1.medium`.
- Unlike `library-junior-hacker`'s segmented topology, all three hosts
  (`attacker`, `x-terminal`, `trusted-server`) sit on a single flat
  network (`mitnick-lan`, 10.9.0.0/24). This is required: the attack
  depends on sniffing and spoofing on the same L2 segment, exactly like
  the single Docker bridge network (10.9.0.0/24) used by the original
  lab's `docker-compose.yml`.

## Known platform-dependent risk - please verify before running with students

This exercise needs the student's `attacker` VM to be able to **send
packets with a spoofed source IP/MAC** on `mitnick-lan`, and (depending on
how your OpenStack/Neutron networking is configured) to **receive**
traffic not addressed to its own IP while sniffing. Many cloud networking
stacks enable anti-spoofing port security by default, which would silently
break Level 6 for everyone.

Before deploying to 30 students, deploy one test sandbox from this
definition and confirm end-to-end that a spoofed packet sent from
`attacker` actually reaches `x-terminal` (a simple `scapy` `send(IP(src="10.9.0.6", dst="10.9.0.5")/ICMP())`
followed by a `tcpdump` check on `x-terminal` is enough). If it is
filtered, you will need your platform administrator to disable port
security / anti-spoof filtering (or add the equivalent "allowed address
pairs") for the `mitnick-lan` network, since this is not something
`topology.yml` alone appears to control at the time of writing - see the
note in `README.md`.
