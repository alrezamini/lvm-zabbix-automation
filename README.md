# Linux Storage Automation & Zabbix Setup

A Bash-based system administration project for managing Linux Logical Volume Manager (LVM) storage and automating the installation and basic configuration of a Zabbix monitoring server with PostgreSQL on Ubuntu.

The project provides interactive terminal menus for common LVM operations, Zabbix/PostgreSQL setup, and service management. It also demonstrates how an LVM logical volume can be used as the storage location for PostgreSQL data.

## Features

### 1. LVM management

`lvm_setup.sh` provides an interactive menu for:

- Listing available disks and partitions.
- Creating a Physical Volume (PV).
- Creating a Volume Group (VG).
- Creating a Logical Volume (LV) with a user-defined name and size.
- Formatting the created logical volume with the `ext4` filesystem.
- Displaying existing PVs, VGs, and LVs.
- Extending the size of an existing logical volume and resizing its filesystem.
- Installing the `lvm2` package through APT.

The LVM functionality is split across small Bash scripts. `lvm_setup.sh` loads the helper scripts with `source`.

### 2. Zabbix and PostgreSQL setup

`setup_zabbix.sh` provides an interactive menu for:

- Installing PostgreSQL.
- Installing Zabbix Server (PostgreSQL), the Zabbix frontend, and the Zabbix agent.
- Creating the PostgreSQL `zabbix` user and database.
- Importing the Zabbix PostgreSQL server schema.
- Moving PostgreSQL's data directory to a selected LVM logical volume.
- Restarting and enabling PostgreSQL, Apache, Zabbix Server, and Zabbix Agent services.
- Displaying service status.
- Adding the PostgreSQL logical volume to `/etc/fstab` by UUID for automatic mounting at boot.

The Zabbix package names are stored in `zabbix_packages.txt`.

## Project structure

```text
.
├── lvm_setup.sh
├── list_disk.sh
├── menu_divider.sh
├── setup_zabbix.sh
└── zabbix_packages.txt
```

## Requirements

- Ubuntu 24.04 (the Zabbix repository URL in the setup script targets Ubuntu 24.04).
- Bash.
- Root privileges (`sudo` or a root shell).
- APT package manager.
- Internet access to download packages.
- A separate, unmounted disk or partition for LVM setup.
- Sufficient free disk space for the PostgreSQL data volume.

The scripts use tools/packages such as `lvm2`, `wget`, `PostgreSQL`, `Zabbix 7.0`, `Apache`, and `PHP`.

## Usage

Clone the repository:

```bash
git clone <repository-url>
cd <repository-directory>
```

Run the LVM management menu:

```bash
sudo bash lvm_setup.sh
```

Run the Zabbix and PostgreSQL setup menu:

```bash
sudo bash setup_zabbix.sh
```

Run the scripts from the project directory so that their relative `source` statements and `zabbix_packages.txt` reference resolve correctly.

## Important safety notes

**These scripts perform privileged storage and system-configuration operations. Use them carefully.**

- `pvcreate` initializes the selected disk or partition for LVM and can overwrite existing storage metadata.
- `mkfs.ext4` formats a logical volume and destroys existing data on that volume.
- `lvextend` changes logical-volume size. Ensure the volume group has enough free space before extending.
- The Zabbix setup script stops PostgreSQL and moves `/var/lib/postgresql` to `/var/lib/postgresql_backup` before mounting the selected logical volume. Review the procedure and make a backup before running it on a system containing important data.
- The script can append an entry to `/etc/fstab`. Incorrect mount configuration can affect boot, so verify the entry before rebooting.
- Test the scripts in a disposable virtual machine with non-production disks before using them on a real server.

Do not run the scripts on a production machine without reviewing the commands and adapting them to your environment.

## Learning objectives

This project was built to practice:

- Bash scripting, functions, loops, `case` statements, and user input.
- Reusing code across scripts with `source`.
- Linux disk and storage administration with LVM.
- Filesystem creation and resizing.
- Linux service management with `systemctl`.
- PostgreSQL installation and basic database initialization.
- Zabbix server and agent installation.
- Persistent filesystem mounting with `/etc/fstab` and UUIDs.

## Notes

This is a learning and automation project, not a fully hardened production installer. Review the scripts for your operating system version and environment before execution. Some operations require manual follow-up, including setting the PostgreSQL password in the Zabbix server configuration as prompted by the script.
