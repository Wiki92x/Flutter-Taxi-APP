#!/bin/bash

# This script simply replaces withAlpha with withAlphaValue for double values
find lib -name "*.dart" -exec sed -i '' 's/\.withAlpha(\([0-9]*\.[0-9]*\))/\.withAlphaValue(\1)/g' {} \;
