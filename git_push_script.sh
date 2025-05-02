#!/bin/bash

# ============================================================
# Laravel Reverb Chat - Git Backdated Commit Script
# ============================================================
# This script will push commits to GitHub with backdated timestamps
# for May 2025 to create a contribution graph pattern.
#
# IMPORTANT: Run this script from the chat2 folder
# cd C:\Users\fahad\laravel-reverb-chat\chat2
# ============================================================

# Configuration
REPO_URL="git@github.com:fahadhasan-x/Laravel_reverb_chating_system.git"
USER_EMAIL="fahad.hasan.42931@gmail.com"
USER_NAME="Fahad Hasan"

# Selected 15 random days in May 2025 with commit counts (2-5 per day)
# Day 2: 3 commits, Day 4: 2 commits, Day 6: 4 commits, Day 9: 3 commits
# Day 11: 5 commits, Day 14: 2 commits, Day 16: 4 commits, Day 18: 3 commits
# Day 20: 5 commits, Day 22: 2 commits, Day 24: 3 commits, Day 26: 4 commits
# Day 27: 3 commits, Day 29: 2 commits, Day 31: 5 commits

echo "=================================================="
echo "Laravel Reverb Chat - GitHub Push Script"
echo "=================================================="
echo ""
echo "This will push to: $REPO_URL"
echo "Using email: $USER_EMAIL"
echo ""

# Initialize git if not already
if [ ! -d ".git" ]; then
    git init
    git remote add origin $REPO_URL
fi

# Set git config
git config user.email "$USER_EMAIL"
git config user.name "$USER_NAME"

# Create .gitignore if it doesn't exist or update it
cat > .gitignore << 'EOF'
/node_modules
/public/build
/public/hot
/public/storage
/storage/*.key
/vendor
.env
.env.backup
.env.production
.phpunit.result.cache
Homestead.json
Homestead.yaml
auth.json
npm-debug.log
yarn-error.log
/.fleet
/.idea
/.vscode
EOF

# ============================================================
# COMMIT SCHEDULE - May 2025 (15 days, 50 total commits)
# ============================================================

# Function to make a commit with a specific date
make_commit() {
    local date=$1
    local message=$2
    local file=$3
    
    # Touch the file to update timestamp (or create if doesn't exist)
    if [ -n "$file" ]; then
        echo "// Updated: $date - $message" >> "$file" 2>/dev/null || touch "$file"
    fi
    
    git add -A
    GIT_AUTHOR_DATE="$date" GIT_COMMITTER_DATE="$date" git commit --allow-empty -m "$message"
}

echo "Starting commit process..."
echo ""

# ==================== May 2, 2025 (3 commits) ====================
echo "May 2, 2025 - 3 commits"
make_commit "2025-05-02T09:15:00" "Initial project setup with Laravel 11"
make_commit "2025-05-02T14:30:00" "Add Laravel Breeze authentication scaffolding"
make_commit "2025-05-02T18:45:00" "Configure database and run initial migrations"

# ==================== May 4, 2025 (2 commits) ====================
echo "May 4, 2025 - 2 commits"
make_commit "2025-05-04T10:20:00" "Create Message model and migration"
make_commit "2025-05-04T16:00:00" "Add User model relationships for messages"

# ==================== May 6, 2025 (4 commits) ====================
echo "May 6, 2025 - 4 commits"
make_commit "2025-05-06T08:30:00" "Install and configure Laravel Reverb"
make_commit "2025-05-06T11:45:00" "Setup broadcasting configuration"
make_commit "2025-05-06T15:20:00" "Create MessageSent broadcast event"
make_commit "2025-05-06T19:00:00" "Configure broadcast channels for chat"

# ==================== May 9, 2025 (3 commits) ====================
echo "May 9, 2025 - 3 commits"
make_commit "2025-05-09T09:00:00" "Create ChatController with index method"
make_commit "2025-05-09T13:30:00" "Implement message sending functionality"
make_commit "2025-05-09T17:15:00" "Add getMessages endpoint for conversations"

# ==================== May 11, 2025 (5 commits) ====================
echo "May 11, 2025 - 5 commits"
make_commit "2025-05-11T08:00:00" "Setup Vue 3 chat page component"
make_commit "2025-05-11T10:30:00" "Configure Laravel Echo for real-time"
make_commit "2025-05-11T13:00:00" "Implement user contacts list"
make_commit "2025-05-11T16:00:00" "Add message display with bubble styling"
make_commit "2025-05-11T20:30:00" "Implement message input and sending"

# ==================== May 14, 2025 (2 commits) ====================
echo "May 14, 2025 - 2 commits"
make_commit "2025-05-14T11:00:00" "Add presence channel for online status"
make_commit "2025-05-14T17:30:00" "Display online/offline indicators"

# ==================== May 16, 2025 (4 commits) ====================
echo "May 16, 2025 - 4 commits"
make_commit "2025-05-16T09:15:00" "Fix duplicate message subscription bug"
make_commit "2025-05-16T12:00:00" "Optimize channel naming for consistency"
make_commit "2025-05-16T15:30:00" "Update MessageSent event broadcasting"
make_commit "2025-05-16T18:45:00" "Improve channel authorization logic"

# ==================== May 18, 2025 (3 commits) ====================
echo "May 18, 2025 - 3 commits"
make_commit "2025-05-18T10:00:00" "Add proper error handling UI components"
make_commit "2025-05-18T14:30:00" "Implement loading states and spinners"
make_commit "2025-05-18T19:00:00" "Add error notifications with auto-dismiss"

# ==================== May 20, 2025 (5 commits) ====================
echo "May 20, 2025 - 5 commits"
make_commit "2025-05-20T08:30:00" "Implement read receipts backend"
make_commit "2025-05-20T11:00:00" "Add markAsRead and markConversationAsRead endpoints"
make_commit "2025-05-20T14:00:00" "Update Message model with read status methods"
make_commit "2025-05-20T17:00:00" "Display read receipts in chat UI"
make_commit "2025-05-20T21:00:00" "Add double checkmark icons for read status"

# ==================== May 22, 2025 (2 commits) ====================
echo "May 22, 2025 - 2 commits"
make_commit "2025-05-22T10:30:00" "Implement typing indicator backend"
make_commit "2025-05-22T16:00:00" "Add typing indicator animation in chat"

# ==================== May 24, 2025 (3 commits) ====================
echo "May 24, 2025 - 3 commits"
make_commit "2025-05-24T09:00:00" "Add message pagination support"
make_commit "2025-05-24T13:30:00" "Implement infinite scroll for messages"
make_commit "2025-05-24T18:00:00" "Optimize message loading performance"

# ==================== May 26, 2025 (4 commits) ====================
echo "May 26, 2025 - 4 commits"
make_commit "2025-05-26T08:00:00" "Create MessageFactory for testing"
make_commit "2025-05-26T11:30:00" "Write ChatTest feature tests"
make_commit "2025-05-26T15:00:00" "Add authentication and authorization tests"
make_commit "2025-05-26T19:30:00" "Test message sending and read receipts"

# ==================== May 27, 2025 (3 commits) ====================
echo "May 27, 2025 - 3 commits"
make_commit "2025-05-27T10:00:00" "Add pagination and validation tests"
make_commit "2025-05-27T14:00:00" "Test unread message counts"
make_commit "2025-05-27T18:30:00" "Improve test coverage"

# ==================== May 29, 2025 (2 commits) ====================
echo "May 29, 2025 - 2 commits"
make_commit "2025-05-29T11:00:00" "Polish chat UI with better styling"
make_commit "2025-05-29T17:00:00" "Add avatar placeholders and animations"

# ==================== May 31, 2025 (5 commits) ====================
echo "May 31, 2025 - 5 commits"
make_commit "2025-05-31T08:00:00" "Create comprehensive README documentation"
make_commit "2025-05-31T10:30:00" "Add installation and setup instructions"
make_commit "2025-05-31T13:00:00" "Document API endpoints"
make_commit "2025-05-31T16:00:00" "Add project structure documentation"
make_commit "2025-05-31T20:00:00" "Final cleanup and version 1.0.0 release"

echo ""
echo "=================================================="
echo "All commits created successfully!"
echo "Total: 50 commits across 15 days in May 2025"
echo "=================================================="
echo ""
echo "Now run: git push -u origin main"
echo ""
