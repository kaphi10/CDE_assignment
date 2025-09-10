#!/bin/bash

# Downloading file from a github link, trasforming the downloaded csv

# Set up logging
LOG_DIR="$FILE_DIR/logs"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/script_$(date +%Y%m%d_%H%M%S).log"
exec > >(tee -a "$LOG_FILE") 2>&1

echo "=========================================="
echo "Script started at: $(date)"
echo "=========================================="

# check if the enviroment variable is set
if [ -z "$DOWNLOAD_URL" ]; then
    echo "Error: DOWNLOAD_URL enviroment variable is not set!"
    exit 1
fi
if [ -z "$FILE_DIR" ]; then
    echo "Error: Destination FILE_DIR enviroment variable is not set!"
    exit 1
fi
if [ -z "$TRANSFORM_FOLDER" ]; then
    echo "Error:  Transform_dir  enviroment variable is not set!"
    exit 1

fi
#Create directory if it doesn't exist
mkdir -p "$FILE_DIR"
mkdir -p "$TRANSFORM_FOLDER"
#Create Gold directory
mkdir -p "$GOLD_DIR"

#Extract filename from URL

FILENAME=$(basename "$DOWNLOAD_URL")
FILE_DIR_PATH="$FILE_DIR/$FILENAME"
TRANSFORM_DATA_PATH="$TRANSFORM_FOLDER/$OUTPUT_FILE"
GOLD_FILE_PATH="$GOLD_DIR/$OUTPUT_FILE"

#Download file using curl
echo "Downloading $FILENAME from $DOWNLOAD_URL ...."
curl -L -o "$FILE_DIR/$FILENAME" "$DOWNLOAD_URL"

#Check if download was successful

if [ $? -eq 0 ]; then
    echo "File download successful"
    echo "file saved to $FILE_DIR/$FILENAME"

    
else
    echo "Download failed"
    exit 1

fi


#Transform csv file 


#CHECK IF THE FILE EXIST AND ITS IS NOT EMPTY

if [ ! -s "$FILE_DIR_PATH" ]; then
    echo "Error: Download file is empty or doesn't exist"
    exit 1
fi

echo "Transforming csv ....."
  # First select the columns, then rename Variable_code to variable_code
    csvcut -c "Year,Value,Units,Variable_code" "$FILE_DIR_PATH" | \
    awk 'BEGIN {FS=OFS=","} NR==1 {gsub(/Variable_code/, "variable_code"); print} NR>1 {print}' > "$TRANSFORM_DATA_PATH"

if [ $? -eq 0 ] && [ -s "$TRANSFORM_DATA_PATH" ]; then
    echo "Transformation completed successfully"
    echo "Transform data file: $TRANSFORM_DATA_PATH"

    # Show first few lines of the transformed file
    echo -e "\nFirst 5 lines of transformed file:"
    head -n 5 "$TRANSFORM_DATA_PATH"
else
     echo "Transformation failed"
     exit 1
     
fi
# Load transformed data into Gold directory
echo "Loading transformed data into Gold directory..."
GOLD_FILE_PATH="$GOLD_DIR/$OUTPUT_FILE"

# Copy the transformed file to Gold directory
cp "$TRANSFORM_DATA_PATH" "$GOLD_FILE_PATH"

# Verify the file was copied successfully
if [ $? -eq 0 ] && [ -s "$GOLD_FILE_PATH" ]; then
    echo "Data successfully loaded into Gold directory"
    echo "Gold file: $GOLD_FILE_PATH"
    
    # # Confirm file details
    # echo -e "\nFile details in Gold directory:"
    # ls -la "$GOLD_DIR/"
     # Clean up old log files (keep last 7 days)
    find "$LOG_DIR" -name "script_*.log" -mtime +7 -delete
    
    echo "=========================================="
    echo "Script completed successfully at: $(date)"
    echo "=========================================="
else
    echo "Failed to load data into Gold directory"
    exit 1
fi
