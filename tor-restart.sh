#!/usr/bin/env bash

NEW_v4=$(curl -4 -s https://api.ipify.org)
NEW_v6=$(curl -6 -s https://api6.ipify.org)
if [[ -f ~/tor-relay-restarter/old_v4 && -f ~/tor-relay-restarter/old_v6 ]] ; then
        OLD_v4=$(< ~/tor-relay-restarter/old_v4)
        OLD_v6=$(< ~/tor-relay-restarter/old_v6)
else
        printf '%s' "$NEW_v4" > ~/tor-relay-restarter/old_v4
        printf '%s' "$NEW_v6" > ~/tor-relay-restarter/old_v6
        exit 0
fi

if [[ "$NEW_v4" == "$OLD_v4" && "$NEW_v6" == "$OLD_v6" || -z "$NEW_v4" || -z "$NEW_v6" ]] ; then
	exit 0
fi

echo "$(date +'%Y %b %d %a %T') IP changed from $OLD_v4-$OLD_v6 to $NEW_v4-$NEW_v6" >> ~/tor-relay-restarter/ip.log
sudo systemctl restart tor
printf '%s' "$NEW_v4" > ~/tor-relay-restarter/old_v4
printf '%s' "$NEW_v6" > ~/tor-relay-restarter/old_v6
