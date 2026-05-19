#!/bin/bash
cd "$(dirname "$0")"

# Check if the folder is initialized with git
if [ ! -d ".git" ]; then
	zenity --error --title="Git Error" --text="No .git folder found here."
	exit 1
fi

# Open a GUI input box for the commit message
MSG=$(zenity --entry --title="Push to GitHub" --text="Enter your commit message:" --entry-text="Update config")

# If the user clicks cancel or leaves it blank, exit safely
if [ -z "$MSG" ]; then
	exit 0
fi

# Create a temporary file to hold the logs
LOG_FILE=$(mktemp)

# Run the git sequence and redirect both stdout and stderr into the log file
git add . > "$LOG_FILE" 2>&1 && \
git commit -m "$MSG" >> "$LOG_FILE" 2>&1 && \
git push origin main >> "$LOG_FILE" 2>&1

# NOW $? correctly holds the exit status of the Git chain
if [ $? -eq 0 ]; then
	zenity --info --title="Success" --text="Push complete!\n\n" --width=350
else
	# Display the contents of the log file on failure
	zenity --text-info --title="Git Output / Error Log" --text="$(cat "$LOG_FILE")" --width=600 --height=400
fi

# Clean up the temporary file
rm -f "$LOG_FILE"
