#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<EOF
Usage: sudo $0 $HOME/path/to.iso /dev/sdX

Be sure /dev/sdX is the USB drive (no partition number, e.g. /dev/sdb, NOT /dev/sdb1).
EOF
  exit 1
}

# Check if running as root
if [ "$EUID" -ne 0 ]; then
  echo "Error: This script must be run as root (e.g. via sudo)." >&2
  exit 1
fi

if [ "$#" -ne 2 ]; then
  usage
fi

ISO_PATH="$1"
USB_DEV="$2"

# Validate ISO
if [ ! -f "$ISO_PATH" ]; then
  echo "Error: ISO file not found at '$ISO_PATH'." >&2
  exit 1
fi

# Validate device name (e.g. /dev/sdb)
if [[ ! "$USB_DEV" =~ ^/dev/sd[a-z]$ ]]; then
  echo "Error: Device '$USB_DEV' looks invalid. Must be something like /dev/sdb" >&2
  exit 1
fi

read -rp "WARNING: All data on $USB_DEV will be lost. Proceed? (yes/[no]) " confirm
if [ "$confirm" != "yes" ]; then
  echo "Aborting."
  exit 1
fi

echo "Unmounting any mounted partitions on $USB_DEV..."
# Find partitions (e.g. /dev/sdb1, /dev/sdb2, etc.)
for part in $(lsblk -ln -o NAME "${USB_DEV}" | grep -v "$(basename "$USB_DEV")"); do
  part="/dev/$part"
  # Check if mounted
  if mountpoint -q "$part"; then
    echo "  Unmounting $part"
    umount "$part" || {
      echo "  Warning: failed to unmount $part" >&2
      # continue; not fatal
    }
  fi
done

# Also check if any mount under /media/... referencing this device
# E.g. automounted by desktop environment
mnt_info=$(findmnt --source "${USB_DEV}"* || true)
if [ -n "$mnt_info" ]; then
  # The above may list lines like /dev/sdb1 on /media/username/USB ...
  while read -r line; do
    dev=$(echo "$line" | awk '{print $1}')
    mntpt=$(echo "$line" | awk '{print $2}')
    if [ -n "$mntpt" ]; then
      echo "  Also unmounting $dev from $mntpt"
      umount "$mntpt" || {
        echo "  Warning: failed to unmount $mntpt" >&2
      }
    fi
  done <<< "$mnt_info"
fi

echo "Wiping partition table on $USB_DEV..."
dd if=/dev/zero of="$USB_DEV" bs=1M count=10 status=progress

echo "Creating new partition..."
parted --script "$USB_DEV" mklabel msdos
parted --script "$USB_DEV" mkpart primary ntfs 1MiB 100%
parted --script "$USB_DEV" set 1 boot on

# Wait for the OS to re-detect the partition
sleep 2

USB_PART="${USB_DEV}1"

# Double-check partition exists
if [ ! -b "$USB_PART" ]; then
  echo "Error: Partition $USB_PART not detected. Did parted succeed?" >&2
  exit 1
fi

echo "Formatting partition with NTFS..."
mkfs.ntfs -f "$USB_PART"

echo "Mounting ISO and USB partition..."
MNT_ISO=$(mktemp -d)
MNT_USB=$(mktemp -d)

# Mount the ISO
mount -o loop "$ISO_PATH" "$MNT_ISO"
# Mount USB partition
mount "$USB_PART" "$MNT_USB"

# Copy contents
echo "Copying files from ISO to USB (this may take a while)..."
cp -a "$MNT_ISO/." "$MNT_USB/"

# Ensure data is flushed
sync
sync

echo "Cleaning up..."
umount "$MNT_USB"
umount "$MNT_ISO"

rm -rf "$MNT_USB" "$MNT_ISO"

echo "Done. USB drive $USB_DEV is now ready with Windows installation."

