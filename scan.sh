#!/bin/bash

# Script: network_port_scanner.sh
# Purpose: Scan for open ports on the network using multiple tools
# Note: Requires root privileges for some operations

echo "========== Network Port Scanner =========="
echo "Note: This script requires root privileges for some scans"
echo ""

# Check if running as root
if [[ $EUID -eq 0 ]]; then
   echo "Running with root privileges - Full scan capabilities enabled"
else
   echo "Not running as root - Limited scan capabilities"
fi
echo ""

# Get local IP address
LOCAL_IP=$(hostname -I | awk '{print $1}')
if [ -z "$LOCAL_IP" ]; then
    LOCAL_IP=$(ip route get 1.1.1.1 | grep -oP 'src \K\S+')
fi

if [ -z "$LOCAL_IP" ]; then
    echo "Could not determine local IP address. Please set manually."
    read -p "Enter your local IP (e.g., 192.168.1.10): " LOCAL_IP
else
    echo "Detected local IP: $LOCAL_IP"
fi

# Determine network range
NETWORK_RANGE=$(echo $LOCAL_IP | cut -d '.' -f1-3).0/24
echo "Network range set to: $NETWORK_RANGE"
echo ""

# Check for required tools
echo "Checking for required tools:"
for tool in nmap netstat ss; do
    if command -v $tool &> /dev/null; then
        echo "  ✓ $tool found"
    else
        echo "  ✗ $tool not found - Install with package manager"
    fi
done
echo ""

# Function to scan with nmap
scan_with_nmap() {
    if command -v nmap &> /dev/null; then
        echo "=== NMAP Scans ==="
        echo "[1/3] Performing quick scan of common ports..."
        nmap -T4 --max-retries 1 --host-timeout 15s $NETWORK_RANGE
        
        echo ""
        echo "[2/3] Performing comprehensive port scan (this may take several minutes)..."
        nmap -p- -T4 --max-retries 1 --host-timeout 30s $NETWORK_RANGE
        
        echo ""
        echo "[3/3] Performing service detection on open ports..."
        nmap -sV -T4 --max-retries 1 --host-timeout 30s $NETWORK_RANGE
    else
        echo "Nmap not installed. Skipping nmap scans."
    fi
}

# Function to scan with netstat
scan_with_netstat() {
    if command -v netstat &> /dev/null; then
        echo ""
        echo "=== Local Machine Port Scans (netstat) ==="
        echo "Active Internet connections (servers and established):"
        netstat -tuln
        
        echo ""
        echo "All connections:"
        if [[ $EUID -eq 0 ]]; then
            netstat -tulnp
        else
            echo "(Run as root to see process information)"
            netstat -tuln
        fi
    else
        echo "Netstat not installed. Skipping netstat scans."
    fi
}

# Function to scan with ss
scan_with_ss() {
    if command -v ss &> /dev/null; then
        echo ""
        echo "=== Local Machine Port Scans (ss) ==="
        echo "Listening sockets:"
        ss -tuln
        
        echo ""
        echo "All sockets:"
        if [[ $EUID -eq 0 ]]; then
            ss -tulnp
        else
            echo "(Run as root to see process information)"
            ss -tuln
        fi
    else
        echo "ss not installed. Skipping ss scans."
    fi
}

# Execute scans
echo "Starting network scan..."
echo "========================================="

scan_with_nmap
scan_with_netstat
scan_with_ss

echo ""
echo "========== Scan Complete =========="
echo "Summary:"
echo "- Nmap was used to scan the network range for open ports"
echo "- Netstat/ss were used to show locally open ports"
echo "- Different tools provide different perspectives on network connections"

# Offer additional suggestions
echo ""
echo "Additional manual checks you might consider:"
echo "- nmap -p 1-65535 <specific_ip> (full port scan on specific host)"
echo "- lsof -i -P (list open files related to network connections)"
