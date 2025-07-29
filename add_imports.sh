#!/bin/bash

# This script adds the color_extensions.dart import to files that need it

# Find all files that use withAlphaValue
FILES=$(grep -l "\.withAlphaValue" --include="*.dart" -r lib/)

echo "Adding color_extensions import to files using withAlphaValue..."
for file in $FILES; do
  if ! grep -q "import.*color_extensions.dart" "$file"; then
    echo "Adding import to $file"
    sed -i '' '1,/^import/ s/\(^import.*\)/\1\
import "..\/..\/..\/utils\/color_extensions.dart";/' "$file"
  fi
done

echo "Import additions complete!"
