@echo off
set DOWNLOAD_URL=https://www.stats.govt.nz/assets/Uploads/Annual-enterprise-survey/Annual-enterprise-survey-2023-financial-year-provisional/Download-data/annual-enterprise-survey-2023-financial-year-provisional.csv
set FILE_DIR=D:/CDE/raw
set TRANSFORM_FOLDER=D:/CDE/transform
set OUTPUT_FILE=2023_year_finance.csv

C:\Program Files\Git\bin\bash.exe -l -c "/d/CDE/download.sh"