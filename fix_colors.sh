#!/bin/bash

# This script replaces all instances of .withAlpha(0.X) with .withAlphaValue(0.X)
# to fix the 'double can't be assigned to int' errors

echo "Updating color usage across the codebase..."

# Replace all instances of .withAlpha(0.X) with .withAlphaValue(0.X) in all dart files
find lib -name "*.dart" -exec sed -i '' 's/\.withAlpha(\([0-9]*\.[0-9]*\))/\.withAlphaValue(\1)/g' {} \;

echo "Now manually adding the import to key files..."
for file in $(find lib/features/driver/screens -name "*.dart"); do
  if ! grep -q "import.*color_extensions.dart" "$file"; then
    echo "Adding import to $file"
    sed -i '' '1 a\\
import "../../../utils/color_extensions.dart";
' "$file"
  fi
done

for file in $(find lib/features/rider/screens -name "*.dart"); do
  if ! grep -q "import.*color_extensions.dart" "$file"; then
    echo "Adding import to $file"
    sed -i '' '1 a\\
import "../../../utils/color_extensions.dart";
' "$file"
  fi
done

for file in $(find lib/features/auth/screens -name "*.dart"); do
  if ! grep -q "import.*color_extensions.dart" "$file"; then
    echo "Adding import to $file"
    sed -i '' '1 a\\
import "../../../utils/color_extensions.dart";
' "$file"
  fi
done

for file in $(find lib/features/driver/widgets -name "*.dart"); do
  if ! grep -q "import.*color_extensions.dart" "$file"; then
    echo "Adding import to $file"
    sed -i '' '1 a\\
import "../../../utils/color_extensions.dart";
' "$file"
  fi
done

echo "Color updates complete!"
