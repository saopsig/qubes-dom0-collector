#! /bin/bash
set -e

clear # Clear da screen

# Detecting Stuff
DATENOW=$(date -I)
USERHOME="/home/$(logname)"
echo "The date is: $DATENOW"

# Deciding where to put the backup file
BACKUPLOC="$USERHOME/Backups/backup-$DATENOW"

QUBESRPC="/etc/qubes-rpc/"
QUBESETC="/etc/qubes/"

echo "The user-installed package detector only works if you use bash, as it looks in ~/.bash_history for package installation commands."
echo "You may also use autodetect, where the script will attempt to figure it out itself."
read -p "Are you using Bash? [A/Y/N/Q]: " ASKUSINGBASH


# Ask if user uses bash
case $ASKUSINGBASH in
    [Yy]* ) BASHUSER=1;;
    [Nn]* ) BASHUSER=0;;
    [Aa]* )
	if [ -f "$USERHOME/.bash_history" ]; then
	    echo "Bash history file found! The script WILL try to find user-installed packages."
	    BASHUSER=1
	else
	    echo "Bash history file not found! The script WILL NOT try to find user-installed packages."
	fi	
	;;
    [Qq]* ) echo "Quitting!";exit 0;;
    * ) echo "Please enter a valid answer.";;
esac

echo -e "\nGenerating archives at: $BACKUPLOC"

mkdir -p $USERHOME/Backups/
mkdir $BACKUPLOC # Create the folder where the backup files will be staged

tar czf $BACKUPLOC/etc-qubes-$DATENOW.tar.gz $QUBESETC $QUBESRPC # Create the /etc/ tarball

echo -e "\nDone generating archives."

# User-Installed Package Detector
if [ $BASHUSER = 1 ]; then
echo -e "\nExtracting user-installed packages from bash history"

USRPKGLIST="$BACKUPLOC/user-packages-$DATENOW.txt" #Create package list file path

echo "Saving package list to '$USRPKGLIST'"
echo "Packages found:"
cat $USERHOME/.bash_history | grep -E "^sudo qubes-dom0-update" | sed -E "s/sudo\ qubes\-dom0\-update\ *//g"| sed -E "s/-{2}.*//g" | sort -u  | tee -a $USRPKGLIST
cat $USERHOME/.bash_history | grep -E "^sudo dnf install" | sed -E "s/sudo\ dnf\ install\ *//g"| sed -E "s/-{2}.*//g" | sort -u  | tee -a $USRPKGLIST

sort -u -o $USRPKGLIST $USRPKGLIST
fi

# Generate Information File
INFOTEXT="$BACKUPLOC/info.txt"
echo -e "Backup created on $DATENOW\n" >> $INFOTEXT
qvm-ls >> $INFOTEXT

# Tarball the backup file
tar czf $BACKUPLOC.tar.gz $BACKUPLOC/*

echo -e "\nCollection Completed! Please delete '$BACKUPLOC' by yourself as deleting it from the script is kinda dangerous. Goodbye!"
