#!/bin/bash
set -e

# Create a temporary directory
mkdir -p ./tmp
cd ./tmp

# Delete any previous package if it exists
rm -f budget-to-slack.zip

# Create a Python virtual environment
python3 -m venv .venv
source .venv/bin/activate

# Create package directory
mkdir -p package
cp ../budget-to-slack.py package/

# Install dependencies into package directory
pip install -r ../requirements.txt -t package/

# Create zip file
cd package
zip -r ../budget-to-slack.zip .

# Clean up
cd ..
rm -rf package

echo "Lambda package created at ./tmp/budget-to-slack.zip" 