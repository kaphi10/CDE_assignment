#!/bin/bash

# Configuration
DOWNLOAD_DIR="data"
DB_NAME="posey"
DB_USER="postgres"
DB_HOST="localhost"
DB_PORT="5432"


# Find psql.exe path, this will be used to access the postgres db
PSQL_PATH=""
PSQL_PATHS=(
    "/c/Program Files/PostgreSQL/16/bin/psql.exe"
    )

for path in "${PSQL_PATHS[@]}"; do
    if [ -f "$path" ]; then
        PSQL_PATH="$path"
        break
    fi
done

if [ -z "$PSQL_PATH" ]; then
    echo "ERROR: psql.exe not found. Please install PostgreSQL or adjust the path."
    exit 1
fi

# Logging
LOG_DIR="logs"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/psql_import_$(date +%Y%m%d_%H%M%S).log"

exec > >(tee -a "$LOG_FILE") 2>&1

echo "========================================"
echo "PostgreSQL CSV Import Script for Windows"
echo "Started: $(date)"
echo "========================================"

# Function to execute SQL with psql library
execute_sql() {
    local database="$1"
    local sql_command="$2"
    "$PSQL_PATH" -h "$DB_HOST" -p "$DB_PORT" -U "$DB_USER" -d "$database" -c "$sql_command"
}

# Function to test connection
test_connection() {
    echo "Testing PostgreSQL connection..."
    if execute_sql "postgres" "SELECT 1;" >/dev/null 2>&1; then
        echo " PostgreSQL connection successful"
        return 0
    else
        echo " PostgreSQL connection failed"
        return 1
    fi
}

# Function to create database if not exists
create_database() {
    echo "Checking if database '$DB_NAME' exists..."
    DB_EXISTS=$(execute_sql "postgres" "SELECT 1 FROM pg_database WHERE datname = '$DB_NAME';" | grep -o 1)
    
    if [ "$DB_EXISTS" = "1" ]; then
        echo "✅ Database '$DB_NAME' already exists"
    else
        echo "Creating database '$DB_NAME'..."
        if execute_sql "postgres" "CREATE DATABASE $DB_NAME;"; then
            echo "✅ Database '$DB_NAME' created successfully"
        else
            echo "Failed to create database '$DB_NAME'"
            return 1
        fi
    fi
    return 0
}

# Function to import CSV
import_csv() {
    local csv_file="$1"
    local table_name="$2"
    
    # Create table from CSV header
    HEADER=$(head -1 "$csv_file")
    COLUMNS=$(echo "$HEADER" | tr ',' '\n' | sed 's/ /_/g' | sed 's/[^a-zA-Z0-9_]/_/g' | awk '{print $1 " TEXT"}' | tr '\n' ',' | sed 's/,$//')
    
    execute_sql "$DB_NAME" "CREATE TABLE IF NOT EXISTS $table_name ($COLUMNS);"
    
    # Import data using COPY
    execute_sql "$DB_NAME" "\COPY $table_name FROM '$csv_file' WITH (FORMAT csv, HEADER true, DELIMITER ',');"
}

# Main execution
if ! test_connection; then
    exit 1
fi

if ! create_database; then
    exit 1
 fi

# Process CSV files
echo "Looking for CSV files in: $DOWNLOAD_DIR"
if [ ! -d "$DOWNLOAD_DIR" ]; then
    echo "Download directory does not exist: $DOWNLOAD_DIR"
    exit 1
fi

CSV_FILES=("$DOWNLOAD_DIR"/*.csv)
if [ ${#CSV_FILES[@]} -eq 0 ] || [ ! -f "${CSV_FILES[0]}" ]; then
    echo "No CSV files found in $DOWNLOAD_DIR"
    exit 1
fi

echo "Found ${#CSV_FILES[@]} CSV files to import"

for CSV_FILE in "${CSV_FILES[@]}"; do
    FILENAME=$(basename "$CSV_FILE")
    TABLE_NAME="$(echo "${FILENAME%.*}" | tr '[:upper:]' '[:lower:]' | sed 's/[^a-zA-Z0-9]/_/g')"
    
    echo "Processing: $FILENAME → $TABLE_NAME"
    
    if import_csv "$CSV_FILE" "$TABLE_NAME"; then
        echo "Successfully imported $FILENAME"
        
        # Show row count
        ROW_COUNT=$(execute_sql "$DB_NAME" "SELECT COUNT(*) FROM $TABLE_NAME;" | grep -o '[0-9]\+')
        echo "   Rows imported: $ROW_COUNT"
    else
        echo "Failed to import $FILENAME"
    fi
    echo "---"
done

echo "========================================"
echo "Import completed!"
echo "Database: $DB_NAME"
echo "Tables created: ${#CSV_FILES[@]}"
echo "Completed: $(date)"
echo "========================================"