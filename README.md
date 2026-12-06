# Linux Storage Automation & Zabbix Setup

A Bash scripting project that provides interactive command-line menus for Linux Logical Volume Manager (LVM) operations and for installing and managing a Zabbix monitoring server with PostgreSQL on Ubuntu.

The project brings together two related tasks: managing flexible block storage with LVM, then using a logical volume as the storage location for PostgreSQL data used by Zabbix.

## Features

### LVM management

The `lvm_setup.sh` script provides an interactive menu to:

- List available disks and partitions.
- Initialize a selected disk or partition as a Physical Volume (PV).
- Create a Volume Group (VG) from a PV.
- Create a named Logical Volume (LV) with a requested size.
- Format the logical volume with the `ext4` filesystem.
- Display existing PVs, VGs, and LVs.
- Extend an existing logical volume and resize its filesystem.
- Install the `lvm2` package when required.

The LVM script uses helper scripts loaded with `source`:

- `list_disk.sh` contains the function for listing available disks and partitions.
- `menu_divider.sh` contains a helper function for formatting the menu display.

### Zabbix and PostgreSQL setup

The `setup_zabbix.sh` script provides an interactive menu to:

- Install PostgreSQL and the required Zabbix packages.
- Create the PostgreSQL `zabbix` user and database.
- Import the Zabbix PostgreSQL server schema.
- Move the PostgreSQL data directory to a selected LVM logical volume.
- Restart and enable PostgreSQL, Apache, Zabbix Server, and Zabbix Agent services.
- Display the status of the related services.
- Add the PostgreSQL logical volume to `/etc/fstab` using its UUID for automatic mounting at boot.

The required Zabbix package names are listed in `zabbix_packages.txt`. The repository configuration in the script targets Zabbix 7.0 on Ubuntu 24.04.

## Screenshots

The following screenshots are taken from the project demonstration and show the interactive menus and selected operations.

### LVM menu

The LVM script presents a menu for setting up storage, installing LVM tools, listing disks, viewing PV/VG/LV information, and extending a logical volume.

<img width="759" height="444" alt="image" src="https://github.com/user-attachments/assets/34e4c658-d70b-453b-9769-bd6ef81302ed" />


### Disk and partition selection

During LVM setup, the script lists available block devices and allows the user to select a device to initialize as a Physical Volume.

<img width="747" height="558" alt="image" src="https://github.com/user-attachments/assets/744762dc-70e1-487e-9fdb-f4b0296cfb04" />

### Creating LVM storage

This terminal output shows the selected device being initialized and the PV, VG, and LV creation workflow, followed by formatting the logical volume with `ext4`.

![LVM creation output](images/lvm-pv-created.png)

### Zabbix setup menu

The Zabbix script provides menu options for the full installation workflow, service management, service status checks, and persistent mounting of PostgreSQL storage.

<img width="726" height="228" alt="image" src="https://github.com/user-attachments/assets/5358836b-0c13-45f0-8dbd-ab9c217a09f0" />


### Service management

The service-management menu allows an individual service or all listed services to be restarted and enabled. The example shows PostgreSQL being managed through the script.

![Zabbix service management](images/zabbix-service-management.png)

### Mounting PostgreSQL data on LVM

The script accepts the Volume Group and Logical Volume names, mounts the selected logical volume at `/var/lib/postgresql`, and reports the result.

![PostgreSQL logical volume mount](images/postgresql-lvm-mount.png)

### Persistent mount configuration

The final example shows the filesystem entry added to `/etc/fstab` using the logical volume's UUID so it can be mounted automatically during system startup.

![Persistent PostgreSQL mount in fstab](images/fstab-persistent-mount.png)

## Project structure

```text
.
├── lvm_setup.sh
├── list_disk.sh
├── menu_divider.sh
├── setup_zabbix.sh
├── zabbix_packages.txt
├── images/
│   ├── lvm-menu.png
│   ├── lvm-disk-selection.png
│   ├── lvm-pv-created.png
│   ├── zabbix-menu.png
│   ├── zabbix-service-management.png
│   ├── postgresql-lvm-mount.png
│   └── fstab-persistent-mount.png
└── README.md
```

## Requirements

- Ubuntu 24.04 (the Zabbix repository URL configured in the script targets this release).
- Bash and root privileges (`sudo`).
- APT package manager and internet access.
- A separate, unmounted disk or partition for LVM setup.
- Sufficient free storage for the PostgreSQL data volume.

The scripts use system utilities and packages including `lvm2`, `wget`, `PostgreSQL`, Zabbix, Apache, and PHP.

## Usage

Clone the repository and enter the project directory:

```bash
git clone <repository-url>
cd <repository-directory>
```

Run the LVM menu:

```bash
sudo bash lvm_setup.sh
```

Run the Zabbix and PostgreSQL setup menu:

```bash
sudo bash setup_zabbix.sh
```

Run the scripts from the project directory because they load helper files and the package list using relative paths.

## Important safety notes

These scripts perform privileged storage and system-configuration operations. Review the code and test it in a disposable virtual machine before using it on a real system.

- `pvcreate` initializes the selected disk or partition for LVM. Make sure the device does not contain data you need.
- `mkfs.ext4` formats the new logical volume and erases existing data on that volume.
- Extending a logical volume changes the storage layout. Confirm that the Volume Group has enough free space first.
- The PostgreSQL setup routine stops the service, renames `/var/lib/postgresql` to `/var/lib/postgresql_backup`, mounts the selected logical volume at `/var/lib/postgresql`, and copies the data back. Back up important data before running this operation.
- The `fstab` option appends a mount entry to `/etc/fstab`. Check the resulting entry and test it before rebooting; an incorrect entry can cause boot or mount problems.
- The scripts require root privileges and should not be run against production storage without additional validation and safeguards.

## Skills demonstrated

- Bash scripting: functions, loops, `case` statements, input handling, and script modularization with `source`.
- Linux system administration and command-line automation.
- LVM concepts and operations: PV, VG, and LV management.
- Filesystem creation and resizing with `ext4` utilities.
- PostgreSQL installation, database/user creation, and schema import.
- Zabbix package installation and service management.
- Linux service control with `systemctl`.
- Persistent filesystem mounting with UUIDs and `/etc/fstab`.

## Project status

This is a hands-on learning project and a demonstration of Bash-based Linux administration. It is not intended to be a production-ready installer; review and adapt it for the target environment before use.
