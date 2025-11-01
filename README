# Git Repository Backup to Google Drive

Bash script to back up all Git repositories within a specified directory.

The script finds all repositories, packages them into a .bundle format, compresses them into a single timestamped archive, and uploads the archive to Google Drive via rclone.

Note that you could use your desired cloud provider or a custom server by making minor changes.

## Why do I use this when there's github?

I don't want to lose months of effort in case there is an accidental deletion of a branch, repo or even my account. I'm guessing this might be the case for a few others too.

## Why this method?

This script uses `git bundle` to create a full, clone-able backup of all history and branchesunlike simple snapshots, which only save the current state.

## Setup instructions

### 1. Prerequisites

You must have the following tools installed:

- **Git**
- **rclone**: A command-line tool for cloud storage.

  To Install (macOS): `brew install rclone`

  To Install (Other): See the [rclone installation guide](https://rclone.org/install/).

### 2. Configure rclone (one time setup)

Before you can use the script, you must authorize rclone to access your Google Drive.

Run the rclone configuration tool in your terminal:

```
rclone config
```

Follow the interactive prompts:

- `n` (New remote)
- name: Enter a short name for your remote (e.g., `gdrive`). This name must match the script!
- Storage: Choose `drive` (for Google Drive).
- client_id: Press Enter (leave blank).
- client_secret: Press Enter (leave blank).
- scope: Choose `1` (Full access).
- ... (Press Enter for the next few prompts: root_folder_id, service_account_file, Edit advanced config?).
- Use auto config?: Choose `y` (Yes).

This will open a browser window. Log in to your Google account and grant rclone permission.

Back in your terminal, confirm the new remote and quit (`q`).

### 3. Configure the script

Open the `backup_projects.sh` script in a text editor and update the variables at the beginning of the file to match your setup.

```
#!/bin/bash


# Set this to the root directory containing all your project folders.
PROJECTS_ROOT="/Users/midwayne/Documents/projects/tenurin"

# Set these after you configure rclone.

# Set this to the name you gave your Google Drive remote in 'rclone config'
GDRIVE_REMOTE="gdrive"

# Set this to the folder path on Google Drive where you want to store backups
GDRIVE_PATH="Tenurin/Codebase"
```

- `PROJECTS_ROOT`: The absolute path to the parent folder containing all your project repositories (e.g., `~/projects`).
- `GDRIVE_REMOTE`: The name you gave your remote in `rclone config` (e.g., `gdrive`).
- `GDRIVE_PATH`: The folder on your Google Drive where you want backups to be saved (e.g., `Backups/Git`).

### 4. Make the script executable

Run this command once to give the script permission to execute:

```
chmod +x backup_projects.sh
```

## How to use

Simply run the script from your terminal:

```
./backup_projects.sh
```

The script will:

- Find all repositories and print their names as it bundles them.
- Create a single, timestamped `.tar.gz` file in your home directory.
- Use rclone to upload this file to your specified Google Drive path, showing a progress bar.
- Clean up the temporary staging directory.

### Automation with cron

You can use cron to run this script on a schedule.

Run `crontab -e` to edit your cron jobs.

Add a line to run the script. For example, to run it every day at 2:00 AM:

```
# Back up git projects every day at 6:00 PM and 12:00 AM
0 18,0 * * * /path/to/your/backup_projects.sh
```

(Remember to use the full absolute path to your script).

## How to restore from a backup

If you ever need to restore a project, the process is simple:

1. **Download**: Go to Google Drive and download the backup (e.g., `2025-11-01_183000_git_project_bundles.tar.gz`).

2. **Extract the archive**:

   ```
   tar -xzf 2025-11-01_183000_git_project_bundles.tar.gz
   ```

   This will create a folder full of your `.bundle` files (e.g., `my-app.bundle`, `my-api.bundle`).

3. **Clone a repository**: To restore a project, just `git clone` the bundle file as if it were a remote URL.

   ```
   # Clones the bundle into a new folder named 'my-app-restored'
   git clone my-app.bundle my-app-restored

   # Go into your fully-restored project
   cd my-app-restored

   # You will see all your branches!
   git branch -a
   ```
