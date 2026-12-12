# tor-relay-restarter
Bash Script to restart a Tor Relay after an IP change

You have to create a file like "/etc/sudoers.d/tor-restart" with the line
"youruser ALL=NOPASSWD: /usr/bin/systemctl restart tor.service"
in it to grant sudo access without password for this single command
