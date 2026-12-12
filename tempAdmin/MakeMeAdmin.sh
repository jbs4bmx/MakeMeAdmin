#!/bin/bash

###################################################################
# PURPOSE:
#       Provide temporary administrative privileges to a user.
#       Time limit is set for 2 hours.
# NOTES:
#       Author: Jason Darling
#      Version: 1.0.7
#   Date [YMD]: 2026.09.08
#   Edit [YMD]: 2026.09.30
###################################################################

# SETUP LOCAL LOGGING FOR INTUNE TROUBLESHOOTING
LOG_FILE="/private/var/log/tempAdmin.log"
exec > >(tee -ia "$LOG_FILE") 2>&1

# 1. Get the current logged-in GUI user reliably
currentUser=$(scutil <<< "show State:/Users/ConsoleUser" | awk -F': ' '/Name :/ { print $2 }' | xargs)

if [ -z "$currentUser" ] || [ "$currentUser" = "loginwindow" ]; then
    echo "No GUI user logged in. Exiting."
    exit 1
fi

echo "Target user for temporary admin: $currentUser"

# 2. Grant admin privileges immediately
/usr/bin/dscl . -append /Groups/admin GroupMembership "$currentUser"
echo "Admin rights granted to $currentUser."

# 3. Notify the user via standard macOS banner
userUID=$(id -u "$currentUser")
if [ -n "$userUID" ]; then
    launchctl asuser "$userUID" osascript -e "display notification \"You now have administrative rights for 2 hours.\" with title \"Company Portal\""
fi

# 4. Configure automatic demotion in 2 hours
expireHours=2
daemonLabel="com.jbs4bmx.demote.$currentUser"
daemonPath="/Library/LaunchDaemons/${daemonLabel}.plist"

# Create the LaunchDaemon file
# Run-at-load kicks off a bash script that sleeps for 2 hours, strips admin rights,
# and safely tears down the service target without bootout deadlocks.
cat <<EOF > "$daemonPath"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://apple.com">
<plist version="1.0">
<dict>
    <key>Label</key>
    <string>$daemonLabel</string>
    <key>ProgramArguments</key>
    <array>
        <string>/bin/bash</string>
        <string>-c</string>
        <string>sleep $((expireHours * 3600)); /usr/bin/dscl . -delete /Groups/admin GroupMembership "$currentUser"; (sleep 2; launchctl bootout system/$daemonLabel; rm -f "$daemonPath") &amp;</string>
    </array>
    <key>RunAtLoad</key>
    <true/>
</dict>
</plist>
EOF

# Set required permissions for the LaunchDaemon
chmod 644 "$daemonPath"
chown root:wheel "$daemonPath"

# Load the daemon into the system context cleanly
launchctl bootstrap system "$daemonPath"

echo "Demotion task scheduled to run in $expireHours hours."
exit 0
