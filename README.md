# Automated Project Bootstrapping

This project provides a shell script `setup_project.sh` to automate the setup of the Student Attendance Tracker environment.

## Overview
The script creates a standardized directory structure, copies necessary source files, allows for dynamic configuration of attendance thresholds, and performs environment validation. It also includes a safety feature to archive the project if the setup is interrupted.

## Usage

### Prerequisites
- Bash shell (Linux/macOS)
- Python 3 installed
- Source files in `source_code/` directory (included)

### Running the Script
Run the script from the repository root. You can optionally provide a project suffix as an argument.

```bash
./setup_project.sh [suffix]
```

Example:
```bash
./setup_project.sh v1
```
This will create a directory named `attendance_tracker_v1`.

If no suffix is provided, the script will prompt you for one.

### interactive Configuration
During execution, you will be asked if you want to update the attendance thresholds.
- Enter `y` to update.
- Enter the new Warning Threshold (default 75).
- Enter the new Failure Threshold (default 50).

The script will update `Helpers/config.json` with these values.

### Safety Feature (Signal Trap)
If you interrupt the script (e.g., by pressing `Ctrl+C`) while it is running, the script will:
1.  Compress the incomplete project directory into a tarball (e.g., `attendance_tracker_v1_archive.tar.gz`).
2.  Delete the incomplete directory to keep your workspace clean.

## Directory Structure
The script generates the following structure:

```
attendance_tracker_{suffix}/
├── attendance_checker.py
├── Helpers/
│   ├── assets.csv
│   └── config.json
└── reports/
    └── reports.log
```
