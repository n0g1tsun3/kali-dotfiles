#!/bin/bash

# Follow system log live:
sudo journalctl -f

# View last boot’s logs:
sudo journalctl --list-boots
sudo journalctl -b -1

# Browse syslog file manually:
sudo less /var/log/syslog

# Show last 20 log lines and follow updates:
sudo tail -n 20 -f /var/log/syslog

# View kernel boot messages:
dmesg | less
