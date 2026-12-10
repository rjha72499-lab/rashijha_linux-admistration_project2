# rashijha_linux-admistration_project2
# Project 2 — Network Troubleshooting and Diagnostics
An interactive Bash utility for Linux networking diagnostics. Based on the supplied requirements for connectivity, DNS, IP configuration, ports, logging and testing.

## Ubuntu setup
```bash
sudo apt update
sudo apt install -y iputils-ping traceroute dnsutils iproute2 net-tools
chmod +x network_troubleshooting.sh
./network_troubleshooting.sh
```
To create the file manually, run `nano network_troubleshooting.sh`, paste the supplied script, press Ctrl+O, Enter, Ctrl+X, then run the commands above.

## Practical tests
| Menu | Input | Expected observation |
|---|---|---|
| 1 | `127.0.0.1` | Local loopback replies when ICMP is available |
| 1 | `192.0.2.1` | No reply or unreachable on a typical network (documentation address) |
| 2 | `example.com` | Route hops or filtered hops |
| 3 | `example.com` | DNS response if resolver/network work |
| 3 | `does-not-exist.invalid` | NXDOMAIN or DNS failure |
| 4 | none | Interfaces, IP addresses and route table |
| 5 | none | Listening TCP/UDP sockets |
| 6 | `example.com` | Combined diagnostics |
| 7 | none | Session report |
| 8 | none | Exit |

To simulate disconnected networking, use a disposable VM and temporarily disconnect its virtual adapter using the hypervisor settings; reconnect after testing. Do not disconnect a shared or remotely administered system.

Reports are saved in `$HOME/network_reports/`. View them with `ls -l ~/network_reports` and `cat ~/network_reports/network_*.log`. Do not upload private IPs, hostnames or diagnostic logs to a public repository. A command can complete even when DNS or traceroute output indicates a problem; inspect the output.
