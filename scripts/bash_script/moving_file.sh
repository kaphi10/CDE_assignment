#!/bin/bash

# Configuration
SOURCE_DIR="data"
DESTINATION_DIR="moved_data"

# Create destination directory if it doesn't exist
mkdir -p "$DESTINATION_DIR"

# Move all JSON and CSV files
echo "Moving JSON and CSV files from $SOURCE_DIR to $DESTINATION_DIR..."

# Move JSON files
if find "$SOURCE_DIR" -maxdepth 1 -name "*.json" -print -quit | grep -q .; then
    mv "$SOURCE_DIR"/*.json "$DESTINATION_DIR/" 2>/dev/null
    echo "JSON files moved successfully"
else
    echo "No JSON files found in source directory"
fi

# Move CSV files
if find "$SOURCE_DIR" -maxdepth 1 -name "*.csv" -print -quit | grep -q .; then
    mv "$SOURCE_DIR"/*.csv "$DESTINATION_DIR/" 2>/dev/null
    echo "CSV files moved successfully"
else
    echo "No CSV files found in source directory"
fi

echo "Operation completed!"