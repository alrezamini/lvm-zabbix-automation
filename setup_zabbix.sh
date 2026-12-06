#!/bin/bash

[[ $EUID -ne 0 ]] && { echo "run this as a root" >&2; exit 1; }

source menu_divider.sh

function install_basic_packages(){
	apt update && apt install wget
}

function install_zabbix(){
	local base_url="https://repo.zabbix.com/zabbix/"
	local repo_url="7.0/ubuntu/pool/main/z/zabbix-release/zabbix-release_latest_7.0+ubuntu24.04_all.deb"
	local final_url=${base_url}${repo_url}

	wget $final_url

	dpkg -i zabbix-release_latest_7.0+ubuntu24.04_all.deb
	apt update
	apt install -y $(cat zabbix_packages.txt)
}

function init_db(){
	sudo -u postgres createuser --pwprompt zabbix
	sudo -u postgres createdb -O zabbix zabbix
	zcat /usr/share/zabbix-sql-scripts/postgresql/server.sql.gz | sudo -u zabbix psql zabbix

	echo "now change the DBPassword in /etc/zabbix/zabbix_server.conf with your own password"
}

function install_postgresql(){
	apt update && apt install postgresql postgresql-contrib
}

function init_postgresql(){
	local vg_name
	local lv_name

	while true; do
		read -p "enter the name of volume group: " vg_name
		read -p "enter the name of logical volume for postgresql data: " lv_name
		if ! vgs | grep -qw "$vg_name"; then
			echo "incorrect vg" >&2
			continue
		fi

		if ! lvs | grep -qw "$lv_name"; then
			echo "incorrect lv" >&2
			continue
		fi
		break
	done

	systemctl stop postgresql

	mv /var/lib/postgresql /var/lib/postgresql_backup
	mkdir -p /var/lib/postgresql
	mount /dev/"$vg_name"/"$lv_name" /var/lib/postgresql
	cp -a /var/lib/postgresql_backup/* /var/lib/postgresql/
	chown -R postgres:postgres /var/lib/postgresql
	chmod 700 /var/lib/postgresql

	systemctl start postgresql
}

function restart_service(){
	local srvc=("postgresql" "apache2" "zabbix-server" "zabbix-agent")

	print_divider 50
	for s in ${!srvc[@]}; do
		echo "${s}) ${srvc[$s]}"
	done
	echo "4) restart all services"
	echo "-1) exit"
	print_divider 50

	local item
	read -p "which service do you want to restart? enter the number: " item
	[[ "$item" == "-1" ]] && return 0
	if [[ "$item" == "4" ]]; then
		systemctl restart ${srvc[@]}
		systemctl enable ${srvc[@]}
		echo "all services restarted"
	else
		systemctl restart ${srvc["$item"]}
		systemctl enable ${srvc["$item"]}
		echo "${srvc["$item"]} service restarted"
	fi
}

function service_status(){
	local srvc=("postgresql" "apache2" "zabbix-server" "zabbix-agent")
	for s in ${srvc[@]}; do
		systemctl status "$s" | head -n8
	done
}

function fstab_postgresql(){
	local vg_name
	local lv_name

	while true; do
		read -p "enter the name of volume group that postgresql lvm exists in: " vg_name
		read -p "enter the name of lv that postgresql data exists in: " lv_name
		if ! vgs | grep -qw "$vg_name"; then
			echo "incorrect vg" >&2
			continue
		fi

		if ! lvs | grep -qw "$lv_name"; then
			echo "incorrect lv" >&2
			continue
		fi
		break
	done

	if grep -qw "/var/lib/postgresql" /etc/fstab; then
		echo "it was added before in /etc/fstab" >&2
		return 1
	fi

	local uuid=$(blkid /dev/"$vg_name"/"$lv_name" | grep UUID | awk '{print $2}')
	echo "$uuid /var/lib/postgresql ext4 defaults 0 0" >> /etc/fstab
	echo "/dev/$vg_name/$lv_name mounted to /var/lib/postgresql added in /etc/fstab"
}

function main(){
	install_postgresql
	init_postgresql
	install_basic_packages
	install_zabbix
	init_db
	restart_service
}

function menu(){
	print_divider 50
	echo "1) setup and install all"
	echo "2) restart services"
	echo "3) see the status of all services"
	echo "4) add /var/lib/postgresql in fstab to mount automatically"
	echo "-1) exit"
	print_divider 50
}

function menu_action(){
	case "$1" in
		1)
			main
			;;
		2)
			restart_service
			;;
		3)
			service_status
			;;
		4)
			fstab_postgresql
			;;
		-1)
			exit 0
			;;
		*)
			echo "invalid item"
			;;
	esac
}

while true; do
	menu
	read -p "enter one of the items: " item
	menu_action "$item"
done