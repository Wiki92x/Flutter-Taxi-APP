#!/bin/bash

# This script searches for all .dart files in the lib directory that contain withOpacity
# and replaces the withOpacity calls with withAlpha calls

# Find all .dart files with withOpacity
FILES=$(grep -l "withOpacity" $(find lib -name "*.dart"))

# Log what we're updating
echo "Updating withOpacity to withAlpha in the following files:"
echo "$FILES"

# Import the color extension in each file
for file in $FILES; do
  # Check if the file already has the import - skip this step for now
  # We'll manually add the imports where needed
  echo "Updating withOpacity to withAlpha in $file"
  
  # Replace all withOpacity calls with withAlphaValue
  sed -i '' 's/\.withOpacity(/\.withAlphaValue(/g' "$file"
done

echo "Update complete. Please check the files and run flutter analyze to verify."
