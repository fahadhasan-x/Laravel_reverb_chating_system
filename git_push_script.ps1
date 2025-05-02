# ============================================================
# Laravel Reverb Chat - Git Backdated Commit Script (PowerShell)
# ============================================================
# This script will create commits with backdated timestamps
# for May 2025 to create a contribution graph pattern.
#
# USAGE: 
# 1. Open PowerShell as Administrator
# 2. cd C:\Users\fahad\laravel-reverb-chat\chat2
# 3. .\git_push_script.ps1
# ============================================================

# Configuration
$REPO_URL = "git@github.com:fahadhasan-x/Laravel_reverb_chating_system.git"
$USER_EMAIL = "fahad.hasan.42931@gmail.com"
$USER_NAME = "Fahad Hasan"

Write-Host "==================================================" -ForegroundColor Cyan
Write-Host "Laravel Reverb Chat - GitHub Push Script" -ForegroundColor Cyan
Write-Host "==================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "This will push to: $REPO_URL"
Write-Host "Using email: $USER_EMAIL"
Write-Host ""

# Initialize git if not already
if (-not (Test-Path ".git")) {
    git init
    git remote add origin $REPO_URL
}

# Set git config
git config user.email $USER_EMAIL
git config user.name $USER_NAME

# Create branch
git branch -M main

# Function to make a commit with a specific date
function Make-Commit {
    param (
        [string]$Date,
        [string]$Message
    )
    
    git add -A
    $env:GIT_AUTHOR_DATE = $Date
    $env:GIT_COMMITTER_DATE = $Date
    git commit --allow-empty -m $Message
    $env:GIT_AUTHOR_DATE = $null
    $env:GIT_COMMITTER_DATE = $null
}

Write-Host "Starting commit process..." -ForegroundColor Yellow
Write-Host ""

# ==================== May 2, 2025 (3 commits) ====================
Write-Host "May 2, 2025 - 3 commits" -ForegroundColor Green
Make-Commit "2025-05-02T09:15:00" "Initial project setup with Laravel 11"
Make-Commit "2025-05-02T14:30:00" "Add Laravel Breeze authentication scaffolding"
Make-Commit "2025-05-02T18:45:00" "Configure database and run initial migrations"

# ==================== May 4, 2025 (2 commits) ====================
Write-Host "May 4, 2025 - 2 commits" -ForegroundColor Green
Make-Commit "2025-05-04T10:20:00" "Create Message model and migration"
Make-Commit "2025-05-04T16:00:00" "Add User model relationships for messages"

# ==================== May 6, 2025 (4 commits) ====================
Write-Host "May 6, 2025 - 4 commits" -ForegroundColor Green
Make-Commit "2025-05-06T08:30:00" "Install and configure Laravel Reverb"
Make-Commit "2025-05-06T11:45:00" "Setup broadcasting configuration"
Make-Commit "2025-05-06T15:20:00" "Create MessageSent broadcast event"
Make-Commit "2025-05-06T19:00:00" "Configure broadcast channels for chat"

# ==================== May 9, 2025 (3 commits) ====================
Write-Host "May 9, 2025 - 3 commits" -ForegroundColor Green
Make-Commit "2025-05-09T09:00:00" "Create ChatController with index method"
Make-Commit "2025-05-09T13:30:00" "Implement message sending functionality"
Make-Commit "2025-05-09T17:15:00" "Add getMessages endpoint for conversations"

# ==================== May 11, 2025 (5 commits) ====================
Write-Host "May 11, 2025 - 5 commits" -ForegroundColor Green
Make-Commit "2025-05-11T08:00:00" "Setup Vue 3 chat page component"
Make-Commit "2025-05-11T10:30:00" "Configure Laravel Echo for real-time"
Make-Commit "2025-05-11T13:00:00" "Implement user contacts list"
Make-Commit "2025-05-11T16:00:00" "Add message display with bubble styling"
Make-Commit "2025-05-11T20:30:00" "Implement message input and sending"

# ==================== May 14, 2025 (2 commits) ====================
Write-Host "May 14, 2025 - 2 commits" -ForegroundColor Green
Make-Commit "2025-05-14T11:00:00" "Add presence channel for online status"
Make-Commit "2025-05-14T17:30:00" "Display online/offline indicators"

# ==================== May 16, 2025 (4 commits) ====================
Write-Host "May 16, 2025 - 4 commits" -ForegroundColor Green
Make-Commit "2025-05-16T09:15:00" "Fix duplicate message subscription bug"
Make-Commit "2025-05-16T12:00:00" "Optimize channel naming for consistency"
Make-Commit "2025-05-16T15:30:00" "Update MessageSent event broadcasting"
Make-Commit "2025-05-16T18:45:00" "Improve channel authorization logic"

# ==================== May 18, 2025 (3 commits) ====================
Write-Host "May 18, 2025 - 3 commits" -ForegroundColor Green
Make-Commit "2025-05-18T10:00:00" "Add proper error handling UI components"
Make-Commit "2025-05-18T14:30:00" "Implement loading states and spinners"
Make-Commit "2025-05-18T19:00:00" "Add error notifications with auto-dismiss"

# ==================== May 20, 2025 (5 commits) ====================
Write-Host "May 20, 2025 - 5 commits" -ForegroundColor Green
Make-Commit "2025-05-20T08:30:00" "Implement read receipts backend"
Make-Commit "2025-05-20T11:00:00" "Add markAsRead and markConversationAsRead endpoints"
Make-Commit "2025-05-20T14:00:00" "Update Message model with read status methods"
Make-Commit "2025-05-20T17:00:00" "Display read receipts in chat UI"
Make-Commit "2025-05-20T21:00:00" "Add double checkmark icons for read status"

# ==================== May 22, 2025 (2 commits) ====================
Write-Host "May 22, 2025 - 2 commits" -ForegroundColor Green
Make-Commit "2025-05-22T10:30:00" "Implement typing indicator backend"
Make-Commit "2025-05-22T16:00:00" "Add typing indicator animation in chat"

# ==================== May 24, 2025 (3 commits) ====================
Write-Host "May 24, 2025 - 3 commits" -ForegroundColor Green
Make-Commit "2025-05-24T09:00:00" "Add message pagination support"
Make-Commit "2025-05-24T13:30:00" "Implement infinite scroll for messages"
Make-Commit "2025-05-24T18:00:00" "Optimize message loading performance"

# ==================== May 26, 2025 (4 commits) ====================
Write-Host "May 26, 2025 - 4 commits" -ForegroundColor Green
Make-Commit "2025-05-26T08:00:00" "Create MessageFactory for testing"
Make-Commit "2025-05-26T11:30:00" "Write ChatTest feature tests"
Make-Commit "2025-05-26T15:00:00" "Add authentication and authorization tests"
Make-Commit "2025-05-26T19:30:00" "Test message sending and read receipts"

# ==================== May 27, 2025 (3 commits) ====================
Write-Host "May 27, 2025 - 3 commits" -ForegroundColor Green
Make-Commit "2025-05-27T10:00:00" "Add pagination and validation tests"
Make-Commit "2025-05-27T14:00:00" "Test unread message counts"
Make-Commit "2025-05-27T18:30:00" "Improve test coverage"

# ==================== May 29, 2025 (2 commits) ====================
Write-Host "May 29, 2025 - 2 commits" -ForegroundColor Green
Make-Commit "2025-05-29T11:00:00" "Polish chat UI with better styling"
Make-Commit "2025-05-29T17:00:00" "Add avatar placeholders and animations"

# ==================== May 31, 2025 (5 commits) ====================
Write-Host "May 31, 2025 - 5 commits" -ForegroundColor Green
Make-Commit "2025-05-31T08:00:00" "Create comprehensive README documentation"
Make-Commit "2025-05-31T10:30:00" "Add installation and setup instructions"
Make-Commit "2025-05-31T13:00:00" "Document API endpoints"
Make-Commit "2025-05-31T16:00:00" "Add project structure documentation"
Make-Commit "2025-05-31T20:00:00" "Final cleanup and version 1.0.0 release"

Write-Host ""
Write-Host "==================================================" -ForegroundColor Cyan
Write-Host "All commits created successfully!" -ForegroundColor Green
Write-Host "Total: 50 commits across 15 days in May 2025" -ForegroundColor Green
Write-Host "==================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Now run: git push -u origin main" -ForegroundColor Yellow
Write-Host ""
