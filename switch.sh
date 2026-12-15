#!/bin/bash

dir=$( cd "$(dirname "${BASH_SOURCE[0]}")" ; pwd -P )
clientlist="$dir/characters.txt"
data="$dir/data"
clientdata="$data/clients.txt"
cycledata="$data/cycle.txt"
allclientdata="$data/allclients.txt"
allcycledata="$data/allcycle.txt"
flags="$1"
windowclass="steam_app_8500" # for lutris use "steam_app_default"

mkdir -p "$data"

# Function for filling client array
load_clients() {
	[ -s "$1" ] || exit
	mapfile -t clients < "$1"
	clientcount="${#clients[@]}"
}

# Function for cycle commands
step_cycle() {
	cyclefile="${2:-$cycledata}"
	currentcycle=$(cat "$cyclefile" 2>/dev/null)
	[[ "$currentcycle" =~ ^[0-9]+$ ]] || currentcycle=-1
	currentcycle=$(( (currentcycle + $1 + clientcount) % clientcount ))
	echo "$currentcycle" > "$cyclefile"
}

# Refresh active client list ("r")
if [[ "$flags" == r* ]]; then

	# Clean up existing client files
	rm -f "$clientdata"

	# Store client IDs of active characters
	cat "$clientlist" | while read -r line || [ -n "$line" ]; do

		# Use kdotool to check if a specific client is active
		if [[ "$(kdotool search --name "^$line$")" ]]; then
		
			# Save client's "kwin identifier" to clientdata
			echo $(kdotool search --name "^$line$") >> "$clientdata"
		fi
	done

	# If this was just a refresh (e.g., "r", not "rf"), stop now
	if [ "$flags" == r ]; then
		exit

	# Trim "r" from two-digit flags (e.g., "r1" -> "1", etc.)
	else
		flags=$(echo "$1" | cut -c 2-)
	fi
fi

# Kill all clients ("k")
if [ "$flags" == k ]; then
	pkill "exefile.exe"
	exit

# Minimize all clients ("m")
elif [ "$flags" == m ]; then

	# Use kdotool to find EVE clients
	for client in $(kdotool search --classname "$windowclass")
	do
		kdotool windowminimize "$client"
	done
	exit
fi
# Forward/backward cycling ("f") ("b")
if [[ "$flags" == f || "$flags" == b ]]; then

	# Get client list
	load_clients "$clientdata"

	# Advance cycle
	if [ "$flags" == f ]; then
		step_cycle 1
	elif [ "$flags" == b ]; then
		step_cycle -1
	fi

	# Set target to current cycle
	target="${clients["$currentcycle"]}"

# Cycle inactive clients
elif [[ "$flags" == c ]]; then

	# Grab inactive clients
	rm -f "$allclientdata"
	for client in $(kdotool search --classname "$windowclass")
	do
		echo "$client" >> "$allclientdata"
	done

	# Get client list
	load_clients "$allclientdata"

	# Advance cycle
	step_cycle 1 "$allcycledata"
	
	# Set target
	target="${clients["$currentcycle"]}"
	
# Specific index target selection ("1") ("2")..
else

	# Only accept whole numbers from 1 up
	[[ "$flags" =~ ^[1-9][0-9]*$ ]] || exit

	# Get client list
	load_clients "$clientdata"

	# Prevent out-of-bounds selection
	if [ "$flags" -gt "$clientcount" ]; then
		exit
	fi

	# Set target to specified position
	target="${clients["$flags-1"]}"
fi

# Bail if no target was found
[ -n "$target" ] || exit

# Create a temporary kwin script & load it into qdbus
script=$(mktemp)
sed -e "s/\$TARGET/$target/" -e "s/\$CLASS/$windowclass/" "$dir/switch.js" > "$script"
script_id=$(qdbus org.kde.KWin /Scripting loadScript "$script")

# Run script
qdbus org.kde.KWin /Scripting/Script$script_id run
qdbus org.kde.KWin /Scripting/Script$script_id stop

# Clean up temp script
rm "$script"