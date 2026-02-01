#!/bin/bash

echo -e "Choose an option:\n	1 - Create a new VM.\n	2 - Launch an existing VM.\n	3 - Remove a VM.\n	4 - Quit"
read cmd

if [ $cmd -eq 1 ]; then
	echo -e "Do you want to use the default settings?\n	Y - default (4G RAM/2 CPUs/20G disk)\n	N - custom"
	read dev
	if [[ "$dev" == "y" || "$dev" == "Y" ]]; then
		ram=4
		cpu=2
		size=20
	else
		echo "Enter the amount of RAM in GB:"
		read ram
		echo "Enter the number of CPUs:"
		read cpu
		echo "Enter the disk size in GB:"
		read size
	fi

	echo "Enter the VM name:"
	read vm

#	echo "Enter the amount of RAM in GB:"
#	read ram

#	echo "Enter the number of CPUs:"
#	read cpu

#	echo "Enter the disk size in GB:"
#	read size

	qemu-img create -f qcow2 ~/ArchVM/$vm.qcow2 $(echo $size)G
	qemu-system-x86_64 -enable-kvm -m $(echo $ram)G -smp $cpu -drive file=~/ArchVM/$vm.qcow2,format=qcow2 -cdrom ~/ArchVM/archlinux-x86_64.iso -boot d

elif [ $cmd -eq 2 ]; then

	for i in $(cd ~/ArchVM; ls -1 | grep .qcow2 | cut -d"." -f1| sort); do
		vms+=("$i")
	done

	declare -i num
	echo "Please choose a VM to launch:"
	echo $(cd ~/ArchVM; ls -1 | grep .qcow2 | cut -d"." -f1 | sort | cat -n)
	read num
	num=$num-1

	echo "Choose amount of RAM and CPUs to grant VM:"
	echo "1 - default (4G ram, 2 CPUs); 2 - custom"
	read dev

	if [ $dev -eq 1 ]; then
		ram="4G"
		cpu="2"
	else
		echo "Enter the amount of RAM:"
		read ram
		echo "Enter the number of CPUS:"
		read cpu
	fi

#	echo "${vms[$num]}"
#	vm=~/ArchVM/$(echo "${vms[$num]}").qcow2
	vm=$(echo "${vms[$num]}")
	qemu-system-x86_64 -enable-kvm -m $(echo $ram) -smp $(echo $cpu) -drive file=~/ArchVM/$vm.qcow2,format=qcow2
#	virsh start $vm && virt-viewer $vm

elif [ $cmd -eq 3 ]; then

	for i in $(cd ~/ArchVM; ls -1 | grep .qcow2 | cut -d"." -f1 | sort); do
		vms+=("$i")
	done

	declare -i num
	echo "Please choose a VM to delete:"
	echo $(cd ~/ArchVM; ls -1 | grep .qcow2 | cut -d"." -f1 | sort | cat -n)
	read num
	num=$num-1

	echo "Please confirm you want to delete VM ${vms[$num]} (y/N):"
	read ans

	if [[ "$ans" == "y" || "$ans" == "Y" ]]; then
		rm ~/ArchVM/$(echo "${vms[$num]}").qcow2
		echo "VM removed"
	else
		echo "VM untouched"
	fi

else
	:

fi
