#!/bin/bash

# Set this to the root directory containing all your project folders.
PROJECTS_ROOT="/Users/midwayne/Documents/projects/tenurin"

# Set these after you configure rclone.
# This is the name you gave your Google Drive remote in 'rclone config'
GDRIVE_REMOTE="gdrive"
# This is the folder path on Google Drive where you want to store backups
GDRIVE_PATH="Tenurin/Codebase"


# Exit immediately if a command exits with a non-zero status.
set -euo pipefail

# Define backup directories and files
TIMESTAMP=$(date +'%Y-%m-%d_%H%M%S')
STAGING_DIR="/tmp/git_backup_staging_$TIMESTAMP"
FINAL_ARCHIVE="$HOME/${TIMESTAMP}_git_project_bundles.tar.gz"

# Create a temporary staging directory
mkdir -p "$STAGING_DIR"

# trap to clean up the staging directory on script exit (even on failure)
trap 'echo "Cleaning up staging directory: $STAGING_DIR"; rm -rf "$STAGING_DIR"' EXIT

# Check if the PROJECTS_ROOT directory exists
if [ ! -d "$PROJECTS_ROOT" ]; then
    echo "Error: PROJECTS_ROOT directory does not exist: $PROJECTS_ROOT"
    echo "Please update the 'PROJECTS_ROOT' variable in this script."
    exit 1
fi

echo "Starting backup..."
echo "Staging bundles in: $STAGING_DIR"

# Find all .git directories and create bundles
find "$PROJECTS_ROOT" -type d -name ".git" | while read -r GIT_DIR; do
    REPO_ROOT=$(dirname "$GIT_DIR")
    
    REPO_REL_PATH=${REPO_ROOT#$PROJECTS_ROOT/}
    
    BUNDLE_NAME=$(echo "$REPO_REL_PATH" | tr '/' '_')
    BUNDLE_FILE="$STAGING_DIR/${BUNDLE_NAME}.bundle"

    echo "  -> Bundling: $REPO_REL_PATH"

    (
        cd "$REPO_ROOT"
        git bundle create "$BUNDLE_FILE" --all
    )
done

echo "All repositories have been bundled."

# Create the final compressed archive
echo "Creating final archive at: $FINAL_ARCHIVE"
tar -czf "$FINAL_ARCHIVE" -C "$STAGING_DIR" .

echo "Local backup completed"

# Upload to Google Drive using rclone
echo "---"
echo "Attempting to upload to Google Drive..."
echo "File: $FINAL_ARCHIVE"
echo "Destination: ${GDRIVE_REMOTE}:${GDRIVE_PATH}/"

# Check if rclone is installed
if ! command -v rclone &> /dev/null; then
    echo "rclone command not found."
    echo "Please install and configure rclone to enable Google Drive uploads."
    echo "See: https://rclone.org/"
    echo "Your local backup is safe at: $FINAL_ARCHIVE"
    exit 0
fi

# Run the rclone copy command
rclone copy "$FINAL_ARCHIVE" "${GDRIVE_REMOTE}:${GDRIVE_PATH}/" --progress

echo "Upload complete."
echo "Backup successful."

# Clean up the local archive after successful upload
rm "$FINAL_ARCHIVE"
echo "Cleaned up local archive."