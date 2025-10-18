#!/bin/bash

# Advanced iptables Firewall Setup for Kali Linux
# This script provides a more comprehensive firewall configuration

echo "Starting Advanced iptables Setup for Kali Linux..."

# Install iptables if not already installed
echo "Installing iptables..."
sudo apt update
sudo apt install iptables iptables-persistent -y

# Flush existing rules
echo "Flushing existing iptables rules..."
sudo iptables -F
sudo iptables -X
sudo iptables -t nat -F
sudo iptables -t nat -X
sudo iptables -t mangle -F
sudo iptables -t mangle -X
sudo iptables -P INPUT DROP
sudo iptables -P FORWARD DROP
sudo iptables -P OUTPUT ACCEPT

# Allow loopback interface
echo "Allowing loopback interface..."
sudo iptables -A INPUT -i lo -j ACCEPT
sudo iptables -A OUTPUT -o lo -j ACCEPT

# Allow established and related connections
echo "Allowing established and related connections..."
sudo iptables -A INPUT -m conntrack --ctstate ESTABLISHED,RELATED -j ACCEPT

# Allow SSH (uncomment if needed)
# echo "Allowing SSH connections..."
# sudo iptables -A INPUT -p tcp --dport 22 -j ACCEPT

# Allow ICMP (ping)
echo "Allowing ICMP (ping)..."
sudo iptables -A INPUT -p icmp -j ACCEPT

# Allow specific ports (uncomment as needed)
# Web server ports
# sudo iptables -A INPUT -p tcp --dport 80 -j ACCEPT
# sudo iptables -A INPUT -p tcp --dport 443 -j ACCEPT

# Prevent DoS attacks with rate limiting
echo "Setting up rate limiting to prevent DoS attacks..."
sudo iptables -A INPUT -p tcp --dport 22 -m limit --limit 25/minute --limit-burst 100 -j ACCEPT

# Log dropped packets
echo "Setting up logging for dropped packets..."
sudo iptables -A INPUT -m limit --limit 5/min -j LOG --log-prefix "iptables denied: " --log-level 7

# Save iptables rules
echo "Saving iptables rules..."
sudo iptables-save > /etc/iptables/rules.v4

# Show current rules
echo "Current iptables rules:"
sudo iptables -L -v -n

echo "Advanced iptables setup completed!"
echo ""
echo "Additional Security Recommendations:"
echo "1. Customize port allowances based on your specific needs"
echo "2. Consider implementing fail2ban for additional security"
echo "3. Review and update rules regularly"
