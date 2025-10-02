#!/bin/bash


# ==== Arch ====
arch=$(uname -smro)


# ==== CPU Phys ====
cpup=$(lscpu | grep "CPU(s)" | head -1 | awk '{ print $2 }')


# ==== vCPU ====
vcpu=$(nproc)


# ==== Mem Use ====
mem=$( free --mega | grep "Mem" )
memt=$(echo "$mem" | awk '{ printf("%dMb", $2) }' )
memu=$(echo "$mem" | awk '{ print $3 }' )
memp=$(free --mega | awk '/Mem:/ { printf("%d", $3*100/$2)}')


# ==== Disk Usage ====
disk=$(df -m | grep "/dev/" | grep -v "/boot")
disk_t=$(echo "$disk" | awk '{ total += $2 } END { printf("%.1fGb", total/1024) }')
disk_u=$(echo "$disk" | awk '{ used += $3 } END { printf("%d", used) }')
disk_p=$(echo "$disk" | awk '{ total += $2 } { used += $3 } END { printf("%d", (used*100)/total) }')


# ==== CPU load ====
cpul=$(vmstat 1 2 | tail -1 | awk '{ printf("%.1f%%", 100 - $15)}')


# ==== Last LOAD ====
load=$( who -b | awk '$1 == "system" { print $3, $4}')


# ==== LVM ====
lvm=$( lsblk -o TYPE | grep "lvm" | wc -l | awk '{ print ($1 > 0 ? "yes" : "no") }')


# ==== TCP ====
tcp=$( ss -s | grep "TCP" | tail -1 | awk '{ print ($4 > 0 ? $4 " ESTABLISHED" : $4)}')


# ==== USERS ====
who=$( who | awk '{ print $1 }' | sort -u | wc -l )


# ==== Network ====
ip=$(hostname -I)
mac=$( ip link | grep 'link/ether' | awk '{ print $2 }')


# ==== SUDO ====
sudo=$(journalctl -q _COMM=sudo | grep 'COMMAND' | wc -l)



ps -ef | grep -e " tty" -e " pts/" | awk '{ print $6 }' | sort -u | while read TTY; do echo "
		# Architecture : $arch
		# CPU Physical : $cpup
		# vCPU : $vcpu
		# Memory USAGE : $memu/$memt ($memp%)
		# Disk USAGE : $disk_u/$disk_t ($disk_p%)
		# CPU Load : $cpul
		# Last BOOT : $load
		# LVM use : $lvm
		# Connections TCP : $tcp
		# User LOG : $who
		# Network : $ip ($mac)
		# Sudo : $sudo cmd
		" | tee /dev/$TTY 1>/dev/null; done

