#!/bin/bash

set -e

# Configuration
SPECS_FILE=".ralph/specs.md"
TASKS_FILE=".ralph/tasks.md"
LOG_DIR=".ralph/logs"
PROMPT_CACHE=".ralph/.prompt_cache.md"
STATUS_FILE=".ralph/status.txt"

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

# Initialize
mkdir -p "$LOG_DIR"
loop_count=0

log() {
    local level=$1
    local message=$2
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    case $level in
        "INFO")  color=$BLUE ;;
        "WARN")  color=$YELLOW ;;
        "ERROR") color=$RED ;;
        "SUCCESS") color=$GREEN ;;
    esac

    printf "%b\n" "${color}[$timestamp] [$level] $message${NC}"
}

# Check if required files exist
check_prerequisites() {
    if [[ ! -f "$SPECS_FILE" ]]; then
        log "ERROR" "Missing $SPECS_FILE - create it first!"
        echo ""
        echo "Example $SPECS_FILE:"
        echo "---"
        echo "# Project Specifications"
        echo ""
        echo "## Goal"
        echo "Build a [your project]"
        echo ""
        echo "## Requirements"
        echo "1. Feature A"
        echo "2. Feature B"
        echo "---"
        exit 1
    fi

    if [[ ! -f "$TASKS_FILE" ]]; then
        log "ERROR" "Missing $TASKS_FILE - create it first!"
        echo ""
        echo "Example $TASKS_FILE:"
        echo "---"
        echo "# Tasks"
        echo ""
        echo "## High Priority"
        echo "- [ ] Task 1"
        echo "- [ ] Task 2"
        echo ""
        echo "## Completed"
        echo "- [x] Initial setup"
        echo "---"
        exit 1
    fi

    if ! command -v claude &> /dev/null; then
        log "ERROR" "Claude Code CLI not found. Install it first:"
        echo "  npm install -g @anthropic/claude-code"
        exit 1
    fi
}

# Initialize status file
initialize_status() {
    cat > "$STATUS_FILE" << 'EOF'
LOOP=0
TASK=Initializing
COMPLETED=false
EXIT=false
NEXT=Unknown
EOF
}

# Validate status file format
validate_status_format() {
    local file=$1

    # Check file exists and is not empty
    if [[ ! -s "$file" ]]; then
        log "ERROR" "Status file is empty or missing"
        return 1
    fi

    # Check for required fields
    for field in TASK EXIT; do
        if ! grep -q "^${field}=" "$file"; then
            log "ERROR" "Status file missing required field: $field"
            return 1
        fi
    done

    return 0
}

# Read and validate status file
read_status() {
    if [[ ! -f "$STATUS_FILE" ]]; then
        log "WARN" "Status file missing - Claude may have failed to write it"
        return 1
    fi

    # Validate format first
    if ! validate_status_format "$STATUS_FILE"; then
        log "ERROR" "Status file has invalid format:"
        cat "$STATUS_FILE" | sed 's/^/  /'
        return 1
    fi

    # Parse the file manually (don't use source to avoid command execution issues)
    # This handles values with spaces, colons, etc. safely
    while IFS='=' read -r key value || [[ -n "$key" ]]; do
        # Skip empty lines and comments
        [[ -z "$key" || "$key" =~ ^[[:space:]]*# ]] && continue

        # Remove leading/trailing whitespace from value
        value=$(echo "$value" | sed -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//')

        case "$key" in
            TASK) TASK="$value" ;;
            COMPLETED) COMPLETED="$value" ;;
            EXIT) EXIT="$value" ;;
            NEXT) NEXT="$value" ;;
        esac
    done < "$STATUS_FILE"

    return 0
}

# Build the prompt that Claude will read
build_prompt() {
    # Build prompt file directly without heredoc to avoid expansion issues
    {
        echo "You are an autonomous AI development agent working on this project. Use ultrathink."
        echo ""
        echo "# PROJECT SPECIFICATIONS"
        echo ""
        cat "$SPECS_FILE"
        echo ""
        echo "# CURRENT TASKS"
        echo ""
        cat "$TASKS_FILE"
        echo ""
        echo "# YOUR INSTRUCTIONS"
        echo ""
        echo "1. **Pick ONE task**: Choose the highest priority unchecked task from the TASKS list above"
        echo "2. **Implement it completely**: Write all necessary code, tests, and documentation"
        echo "3. **Mark it complete**: Update .ralph/tasks.md by changing [ ] to [x] for the completed task"
        echo "4. **Report status**: At the end of your work, write a status file to \`.ralph/status.txt\`"
        echo ""
        echo "CRITICAL: You MUST use the Write tool to create/overwrite \`.ralph/status.txt\` with this exact format:"
        echo ""
        echo '```bash'
        echo "TASK=<one-line task description>"
        echo "COMPLETED=true"
        echo "EXIT=true/false"
        echo 'NEXT=<next task name or "ALL_DONE">'
        echo '```'
        echo ""
        echo "Example using Write tool:"
        echo '```'
        echo "TASK=Phase 1.2: Database Migrations - Configuration Tables"
        echo "COMPLETED=true"
        echo "EXIT=false"
        echo "NEXT=Phase 1.3: Database Migrations - Core Tables"
        echo '```'
        echo ""
        echo "## When to set EXIT: true"
        echo ""
        echo "Set EXIT to **true** ONLY when:"
        echo "- All tasks in .ralph/tasks.md are marked [x]"
        echo "- No more work remains"
        echo "- Project meets all specifications"
        echo ""
        echo "## Guidelines"
        echo ""
        echo "- ONE task per loop - focus and finish it completely"
        echo "- Search codebase before assuming something doesn't exist"
        echo "- Write tests for new functionality"
        echo "- Commit and push working changes with clear messages"
        echo "- Update .ralph/tasks.md with new learnings"
        echo "- Be honest about blockers - set EXIT: false if stuck"
        echo ""
        echo "## What NOT to do"
        echo ""
        echo "- Don't create busy work when done"
        echo "- Don't refactor working code unnecessarily"
        echo "- Don't add features not in specs"
        echo "- Don't run tests repeatedly without implementing"
        echo ""
        echo "Remember: Quality over speed. Know when you're done."
    } > "$PROMPT_CACHE"

    # Output the prompt
    cat "$PROMPT_CACHE"
}

# Check if all tasks are complete
all_tasks_complete() {
    local total=$(grep -c "^- \[" "$TASKS_FILE" 2>/dev/null || echo "0")
    local completed=$(grep -c "^- \[x\]" "$TASKS_FILE" 2>/dev/null || echo "0")

    if [[ $total -gt 0 ]] && [[ $completed -eq $total ]]; then
        return 0  # All complete
    fi
    return 1  # Not all complete
}

# Main loop
main() {
    log "SUCCESS" "🚀 Ralph starting..."

    check_prerequisites
    initialize_status

    log "INFO" "Specs: $SPECS_FILE"
    log "INFO" "Tasks: $TASKS_FILE"
    log "INFO" "Status: $STATUS_FILE"
    log "INFO" "Logs: $LOG_DIR/"
    echo ""

    while true; do
        ((loop_count++))
        timestamp=$(date '+%Y-%m-%d_%H-%M-%S')
        output_file="$LOG_DIR/output_${timestamp}.log"

        log "INFO" "=== Loop #$loop_count ==="

        # Check if already complete
        if all_tasks_complete; then
            log "SUCCESS" "🎉 All tasks complete! Exiting..."
            break
        fi

        # Clear previous status
        rm -f "$STATUS_FILE"

        # Build and execute prompt
        log "INFO" "Building prompt..."
        prompt=$(build_prompt)

        log "INFO" "⏳ Executing Claude Code..."

        # Execute Claude Code with the prompt
        if echo "$prompt" | claude -p --dangerously-skip-permissions > "$output_file" 2>&1; then
            log "SUCCESS" "✅ Claude Code completed"

            # Read and validate status
            if read_status; then
                log "INFO" "Task: $TASK"
                log "INFO" "Completed: $COMPLETED"
                log "INFO" "Next: $NEXT"

                # Check for exit signal
                if [[ "$EXIT" == "true" ]]; then
                    log "SUCCESS" "🏁 Exit signal received - project complete!"
                    break
                fi

                log "INFO" "Waiting 5 seconds before next loop..."
                sleep 5
            else
                log "WARN" "Could not read status file - checking .ralph/tasks.md directly"

                # Fallback: check if all tasks complete
                if all_tasks_complete; then
                    log "SUCCESS" "🎉 All tasks marked complete! Exiting..."
                    break
                fi

                log "WARN" "Status missing but tasks remain - retrying after 30 seconds..."
                log "INFO" "Check log for details: $output_file"
                sleep 30
            fi
        else
            log "ERROR" "❌ Claude Code failed, check: $output_file"
            log "WARN" "Waiting 30 seconds before retry..."
            sleep 30
        fi

        echo ""
    done

    log "SUCCESS" "✨ Minimal Ralph completed!"
    log "INFO" "Total loops: $loop_count"
    log "INFO" "Logs saved in: $LOG_DIR/"
}

# Handle Ctrl+C gracefully
cleanup() {
    echo ""
    log "WARN" "Interrupted by user"
    log "INFO" "Total loops completed: $loop_count"
    exit 0
}

trap cleanup SIGINT SIGTERM

# Run it
main
