#!/bin/bash

# Function to handle cleanup on interrupt
cleanup_and_exit() {
    echo -e "\n\n[!] Script interrupted by user."
    if [ -d "$PROJECT_DIR" ]; then
        echo "[*] Cleaning up..."
        ARCHIVE_NAME="${PROJECT_DIR}_archive.tar.gz"
        tar -czf "$ARCHIVE_NAME" "$PROJECT_DIR"
        rm -rf "$PROJECT_DIR"
        echo "[+] State archived to $ARCHIVE_NAME"
        echo "[-] Incomplete directory removed."
    fi
    exit 1
}

# Trap SIGINT (Ctrl+C)
trap cleanup_and_exit SIGINT

# Check if an argument is provided (Optional, but good practice. The prompt implies interactive input for directory name, but instructions say "where {input} is a string provided by the user". I'll prompt if not provided.)
if [ -z "$1" ]; then
    read -p "Enter project suffix (e.g., v1, beta): " SUFFIX
else
    SUFFIX=$1
fi

PROJECT_DIR="attendance_tracker_${SUFFIX}"

# 1. Directory Architecture
echo "[*] Creating project directory: $PROJECT_DIR"
if [ -d "$PROJECT_DIR" ]; then
    echo "[!] Directory already exists. Exiting to avoid overwriting."
    exit 1
fi

mkdir -p "$PROJECT_DIR/Helpers"
mkdir -p "$PROJECT_DIR/reports"

# 2. Copy Source Files
# Assuming source_code directory exists in the same directory as this script
SOURCE_DIR="./source_code"

if [ ! -d "$SOURCE_DIR" ]; then
    echo "[!] Source directory '$SOURCE_DIR' not found. Please run this script from the repository root."
    rm -rf "$PROJECT_DIR"
    exit 1
fi

echo "[*] Copying source files..."
cp "$SOURCE_DIR/attendance_checker.py" "$PROJECT_DIR/"
cp "$SOURCE_DIR/assets.csv" "$PROJECT_DIR/Helpers/"
cp "$SOURCE_DIR/config.json" "$PROJECT_DIR/Helpers/"
cp "$SOURCE_DIR/reports.log" "$PROJECT_DIR/reports/"

# 3. Dynamic Configuration
echo -e "\n[?] Do you want to check/update attendance thresholds? (y/n)"
read -r UPDATE_CONFIG

if [[ "$UPDATE_CONFIG" =~ ^[Yy]$ ]]; then
    read -p "Enter new Warning Threshold (default 75): " WARNING_VAL
    read -p "Enter new Failure Threshold (default 50): " FAILURE_VAL
    
    # Use default if empty
    WARNING_VAL=${WARNING_VAL:-75}
    FAILURE_VAL=${FAILURE_VAL:-50}

    # Validate numeric input
    if [[ ! "$WARNING_VAL" =~ ^[0-9]+$ ]] || [[ ! "$FAILURE_VAL" =~ ^[0-9]+$ ]]; then
        echo "[!] Invalid input. Using defaults."
    else
        echo "[*] Updating config.json..."
        CONFIG_FILE="$PROJECT_DIR/Helpers/config.json"
        # Using sed to update in-place. We use a temp file for compatibility or -i.
        # sed -i is not standard across all UNIX, but Linux usually supports it.
        # We'll use a temp file approach for robustness or just sed -i if we assume Linux (which user is on).
        sed -i "s/\"warning_threshold\": [0-9]*/\"warning_threshold\": $WARNING_VAL/" "$CONFIG_FILE"
        sed -i "s/\"failure_threshold\": [0-9]*/\"failure_threshold\": $FAILURE_VAL/" "$CONFIG_FILE"
        echo "[+] Configuration updated."
    fi
fi

# 4. Environment Validation
echo -e "\n[*] Performing Health Check..."

# Check Python version
if command -v python3 &> /dev/null; then
    PY_VERSION=$(python3 --version)
    echo "[+] Python 3 is installed: $PY_VERSION"
else
    echo "[!] WARNING: Python 3 is NOT installed."
fi

# Validate Directory Structure
if [ -f "$PROJECT_DIR/attendance_checker.py" ] && \
   [ -f "$PROJECT_DIR/Helpers/assets.csv" ] && \
   [ -f "$PROJECT_DIR/Helpers/config.json" ] && \
   [ -f "$PROJECT_DIR/reports/reports.log" ]; then
    echo "[+] Directory structure validated successfully."
else
    echo "[!] WARNING: One or more files are missing!"
fi

echo -e "\n[+] Deployment Complete! Project is ready in '$PROJECT_DIR'."
