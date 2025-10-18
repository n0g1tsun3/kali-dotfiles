#!/bin/bash

# Comprehensive Reconnaissance Script
# For authorized ethical hacking and penetration testing

echo "=== COMPREHENSIVE SELF-RECONNAISSANCE SCRIPT ==="
echo "WARNING: Only run this on systems you own or have explicit permission to test"
echo ""

# Get target information
if [ $# -eq 0 ]; then
    echo "Usage: $0 <target_domain_or_IP>"
    echo "Example: $0 example.com"
    exit 1
fi

TARGET=$1
OUTPUT_DIR="recon_$TARGET_$(date +%Y%m%d_%H%M%S)"
mkdir -p $OUTPUT_DIR

echo "Target: $TARGET"
echo "Output directory: $OUTPUT_DIR"
echo ""

# Passive Reconnaissance
echo "[+] Starting Passive Reconnaissance..."
echo "Passive Recon Results" > $OUTPUT_DIR/passive_recon.txt

# WHOIS lookup
echo "[*] Performing WHOIS lookup..."
whois $TARGET >> $OUTPUT_DIR/passive_recon.txt 2>/dev/null

# DNS enumeration
echo "[*] Performing DNS enumeration..."
dnsrecon -d $TARGET -t std >> $OUTPUT_DIR/passive_recon.txt 2>/dev/null

# Subdomain enumeration with sublist3r
echo "[*] Finding subdomains..."
sublist3r -d $TARGET -o $OUTPUT_DIR/subdomains.txt 2>/dev/null

# Reverse DNS lookup for IP ranges
echo "[*] Checking reverse DNS..."
for ip in $(host $TARGET | grep "has address" | awk '{print $4}'); do
    echo "Checking IP: $ip"
    whois $ip >> $OUTPUT_DIR/passive_recon.txt 2>/dev/null
done

# Active Reconnaissance
echo "[+] Starting Active Reconnaissance..."
echo "Active Recon Results" > $OUTPUT_DIR/active_recon.txt

# Nmap scanning (basic ports)
echo "[*] Performing basic Nmap scan..."
nmap -sS -sV -O -F $TARGET -oN $OUTPUT_DIR/nmap_basic.txt 2>/dev/null

# Nmap scanning (full ports)
echo "[*] Performing full port Nmap scan..."
nmap -sS -sV -p- $TARGET -oN $OUTPUT_DIR/nmap_full.txt 2>/dev/null

# Nmap scanning (scripts)
echo "[*] Performing Nmap script scan..."
nmap -sC -sV $TARGET -oN $OUTPUT_DIR/nmap_scripts.txt 2>/dev/null

# Web enumeration
echo "[*] Performing web enumeration..."
whatweb $TARGET --log-brief=$OUTPUT_DIR/whatweb.txt 2>/dev/null

# Directory busting
echo "[*] Finding directories..."
dirb http://$TARGET -o $OUTPUT_DIR/dirb.txt 2>/dev/null

# Nikto scan
echo "[*] Running Nikto scan..."
nikto -h $TARGET -output $OUTPUT_DIR/nikto.txt 2>/dev/null

# SMB enumeration
echo "[*] Checking SMB services..."
enum4linux $TARGET >> $OUTPUT_DIR/smb_enum.txt 2>/dev/null

# SNMP enumeration
echo "[*] Checking SNMP services..."
snmp-check $TARGET >> $OUTPUT_DIR/snmp_check.txt 2>/dev/null

# Service-specific scans
echo "[+] Starting Service-specific Scans..."

# FTP check
echo "[*] Checking FTP..."
nmap -p 21 --script ftp-anon,ftp-bounce,ftp-libopie,ftp-proftpd-backdoor,ftp-vsftpd-backdoor,ftp-vuln-cve2010-4221 $TARGET -oN $OUTPUT_DIR/ftp_scan.txt 2>/dev/null

# SSH check
echo "[*] Checking SSH..."
nmap -p 22 --script ssh2-enum-algos,ssh-hostkey,ssh-auth-methods $TARGET -oN $OUTPUT_DIR/ssh_scan.txt 2>/dev/null

# HTTP additional checks
echo "[*] Additional HTTP checks..."
nmap -p 80,443 --script http-headers,http-title,http-methods,http-robots.txt,http-server-header $TARGET -oN $OUTPUT_DIR/http_scan.txt 2>/dev/null

# Vulnerability Scanning
echo "[+] Starting Vulnerability Scanning..."
echo "Vulnerability Scan Results" > $OUTPUT_DIR/vuln_scans.txt

# Nmap vulnerability scripts
echo "[*] Running Nmap vulnerability scripts..."
nmap -p- --script vuln $TARGET -oN $OUTPUT_DIR/nmap_vuln.txt 2>/dev/null

# Final Summary
echo "[+] Reconnaissance Complete!"
echo "Results saved in: $OUTPUT_DIR"
echo ""
echo "Files created:"
echo "- passive_recon.txt: WHOIS, DNS info"
echo "- subdomains.txt: Found subdomains"
echo "- nmap_basic.txt: Basic port scan"
echo "- nmap_full.txt: Full port scan"
echo "- nmap_scripts.txt: Service detection"
echo "- whatweb.txt: Web technologies"
echo "- dirb.txt: Directory findings"
echo "- nikto.txt: Web server vulnerabilities"
echo "- smb_enum.txt: SMB enumeration"
echo "- snmp_check.txt: SNMP information"
echo "- ftp_scan.txt: FTP service checks"
echo "- ssh_scan.txt: SSH service checks"
echo "- http_scan.txt: HTTP service checks"
echo "- nmap_vuln.txt: Vulnerability scans"
echo ""
echo "IMPORTANT: This script is for educational purposes only."
echo "Ensure you have explicit permission before scanning any system."
