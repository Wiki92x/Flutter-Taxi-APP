#!/bin/bash

# This script updates all withOpacity and withAlpha calls to withAlphaValue

# Find all .dart files with withOpacity
echo "Updating withOpacity calls to withAlphaValue..."
find lib -name "*.dart" -type f -exec sed -i '' 's/\.withOpacity(/\.withAlphaValue(/g' {} \;

# Find all .dart files with withAlpha that might have been incorrectly updated
echo "Updating withAlpha calls with float values to withAlphaValue..."
find lib -name "*.dart" -type f -exec sed -i '' 's/\.withAlpha(\([0]\.[0-9]*\))/\.withAlphaValue(\1)/g' {} \;

# Make sure utils/color_extensions.dart is imported in all files that use withAlphaValue
echo "Adding import for color_extensions.dart where needed..."
FILES=$(grep -l "withAlphaValue" $(find lib -name "*.dart" | grep -v "color_extensions.dart"))

for file in $FILES; do
  if ! grep -q "import.*color_extensions.dart" "$file"; then
    # Determine the relative path to utils/color_extensions.dart
    current_dir=$(dirname "$file")
    rel_path=$(realpath --relative-to="$current_dir" "lib/utils")
    
    # Insert import after the last import statement
    awk '/^import/ {last_line=NR} 
         {print} 
         END {if(last_line>0) system("sed -i \"\" \""last_line"a\\
import '\''$rel_path/color_extensions.dart'\'';\\" "'$file'")}' "$file" > "${file}.tmp" && mv "${file}.tmp" "$file"
  fi
done

echo "Update complete. Please run flutter analyze to verify."
