#!/usr/bin/env bash
# Quick pre-flight check: run this against ONE test sandbox before rolling
# the training out to 30 students. It confirms that the mitnick-lan
# network actually allows IP spoofing, which Level 6 of training.json
# depends on completely.
#
# Usage:
#   On a console on `trusted-server`: nothing to do, just leave it running
#   and idle.
#   On `x-terminal`:    sudo tcpdump -i any -n 'src host 10.9.0.6 and icmp' -c 1
#   On `attacker`, in a second terminal, run this script:
#       sudo ./verify_spoofing.sh
#
# If x-terminal's tcpdump prints a line, spoofing works end-to-end and
# Level 6 is deployable as-is. If it prints nothing within ~10s, spoofed
# packets are being filtered somewhere between attacker and x-terminal
# (most likely Neutron port security / anti-spoof filtering) and you need
# to fix that at the platform/network level before using this training.

set -euo pipefail

python3 - <<'PYEOF'
from scapy.all import IP, ICMP, send
print("Sending a spoofed ICMP echo request, src=10.9.0.6 (trusted-server), dst=10.9.0.5 (x-terminal)...")
send(IP(src="10.9.0.6", dst="10.9.0.5") / ICMP(), count=3, verbose=True)
print("Done. Check the tcpdump output on x-terminal now.")
PYEOF
