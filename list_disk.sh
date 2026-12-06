#!/bin/bash

function list_disk(){
	local disk_str=""
	local lsblk_out=$(lsblk -lp | awk 'BEGIN {OFS="-"} {print $1, $4}' | grep -iE "/dev/sd[a-e][0-9]*")
	disks=($lsblk_out)
	for d in ${!disks[@]}; do
		disk_str="${disk_str}\n${d}) ${disks[d]}"
	done
	echo -e "${disk_str}\n"
}

function get_disk(){
	local disk=${disks[$1]}
	echo ${disk%%-*}
}
