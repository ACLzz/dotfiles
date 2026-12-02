#!/bin/bash
case $1 in
	startup)
		echo -n "Enter vault password: "
		read -rs secret
		printf '%s\n' "$secret" | ssh rpi startup
		;;
	reboot)
		ssh rpi reboot
		;;
	*)
		echo "available commands: [startup, reboot]"
		exit 1
		;;
esac
