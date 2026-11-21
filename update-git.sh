#!/bin/sh

set -eu

script_directory=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)

if ! command -v git >/dev/null 2>&1; then
    echo "error: git is not installed or is not in PATH" >&2
    exit 1
fi

if ! command -v hum >/dev/null 2>&1; then
    echo "error: hum is not installed or is not in PATH" >&2
    echo "Install Hum, then run this script again." >&2
    exit 1
fi

if [ "$(git -C "$script_directory" rev-parse --is-inside-work-tree 2>/dev/null)" != "true" ]; then
    echo "error: $script_directory is not a Git working tree" >&2
    exit 1
fi

hum style --bold --foreground 185 "Updating Kiru's Git repository"

# Stage every addition, modification, and deletion in this repository.
git -C "$script_directory" add -A

if git -C "$script_directory" diff --cached --quiet; then
    hum style --foreground 110 "There are no changes to commit."
    exit 0
fi

hum style --bold "Staged changes"
git -C "$script_directory" status --short
printf '\n'

commit_title=$(hum input \
    --prompt "Commit title: " \
    --placeholder "Briefly describe the change")

if [ -z "$commit_title" ]; then
    hum style --foreground 103 "A commit title is required. The changes remain staged."
    exit 1
fi

commit_details=$(hum write \
    --header "Commit details (optional; Ctrl+D when finished)" \
    --placeholder "Explain what changed and why")

if [ -n "$commit_details" ]; then
    git -C "$script_directory" commit -m "$commit_title" -m "$commit_details"
else
    git -C "$script_directory" commit -m "$commit_title"
fi

branch=$(git -C "$script_directory" branch --show-current)
if [ -z "$branch" ]; then
    hum style --foreground 110 "Commit created in detached HEAD state; it was not pushed."
    exit 0
fi

if ! hum confirm --default no "Push '$branch' now?"; then
    hum style --foreground 110 "Commit created locally and not pushed."
    exit 0
fi

if git -C "$script_directory" rev-parse --abbrev-ref '@{upstream}' >/dev/null 2>&1; then
    git -C "$script_directory" push
elif git -C "$script_directory" remote get-url origin >/dev/null 2>&1; then
    git -C "$script_directory" push --set-upstream origin "$branch"
else
    hum style --foreground 103 "No upstream branch or 'origin' remote is configured."
    exit 1
fi
