[[ $EUID -ne 0 ]] && { echo "must run as a root" >&2; exit 1; }

source ./list_disk.sh
source ./menu_divider.sh


function show_menu(){
	print_divider 40
	echo "1) setup LVM"
	echo "2) install lvm"
	echo "3) show disk or partitions"
	echo "4) show all physical volumes"
	echo "5) show all volume groups"
	echo "6) show all logical volumes"
	echo "7) extend the size of logical volume"
	echo "-1) exit"
	print_divider 40
}

function extend_lv(){
	local lv_name
	local vg_name
	local lv_size
	read -p "enter the name of volume group: " vg_name
	read -p "enter the name of logical volume: " lv_name

	if ! vgs | grep -qw "$vg_name"; then
		echo "incorrect vg" >&2
		return 1
	fi

	if ! lvs | grep -qw "$lv_name"; then
		echo "incorrect lv" >&2
		return 1
	fi 

	local vg_free_size=$(vgs | grep -w "$vg_name" | awk '{print $7}')
        echo "available size of $vg_name is ${vg_free_size//</""}"
	read -p "enter the size of logical volume to extend in GB: " lv_size

	lvextend -L +${lv_size}G /dev/"$vg_name"/"$lv_name"
	resize2fs /dev/"$vg_name"/"$lv_name"
}

function setup_lvm(){
	list_disk
	read -p "choose from 0 to $((${#disks[@]} - 1)): " disk_item
	disk_name=$(get_disk "$disk_item")
	if findmnt "$disk_name" &>/dev/null; then
		echo "first umount your disk"
		return 1
	fi
	
	if pvs | grep -qw "$disk_name"; then
		echo "LVM has created $disk_name as a physical volume before" >&2
		return 1
	fi

	pvcreate "$disk_name"
	[[ $? -ne 0 ]] && { echo "physical volume did not created" >&2; return 1; }

	local vg_name
	read -p "enter the name of volume group: " vg_name
	vgcreate "$vg_name" "$disk_name"
	local vg_size=$(vgs | grep -w "$vg_name" | awk '{print $6}')
	vg_size=${vg_size//</""}

	echo "the total size of volume group is $vg_size"
	read -p "enter the name of logical volume: " lv_name
	read -p "enter the size of logical volume in GB: " lv_size
	lvcreate -L ${lv_size}G -n $lv_name $vg_name

	mkfs.ext4 /dev/"$vg_name"/"$lv_name"
}

function install_lvm(){
	apt update && apt install lvm2
}

function menu_action(){
	case $1 in
		1)
			setup_lvm
			;;
		2)
			install_lvm
			;;
		3)
			list_disk
			;;
		4)
			pvdisplay
			;;
		5)
			vgs
			;;
		6)
			lvs
			;;
		7)
			extend_lv
			;;
		-1)
			exit 0
			;;
		*)
			echo "incorrect menu item !"
			;;
	esac
}

while true; do
	show_menu
	read -p "choose one of the items from above: " item
	menu_action $item
done
