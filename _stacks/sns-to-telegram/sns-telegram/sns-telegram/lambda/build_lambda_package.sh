#!/bin/bash
set -e

# Create a temporary directory
mkdir -p ./tmp
cd ./tmp

# Delete any previous package if it exists
rm -f sns-telegram.zip

# Create a Python virtual environment
python3 -m venv .venv
source .venv/bin/activate

# Create package directory
mkdir -p package
cp ../telegram-sns.py package/

# Install dependencies into package directory
pip install -r ../requirements.txt -t package/

# Create zip file
cd package
zip -r ../sns-telegram.zip .

# Clean up
cd ..
rm -rf package

echo "Lambda package created at ./tmp/sns-telegram.zip" 