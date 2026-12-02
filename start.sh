#!/bin/sh
# Starts the Community Hunger Mapping System (Mac and Linux).
cd "$(dirname "$0")" || exit 1
if [ ! -d node_modules ]; then
  echo "Installing the packages - this is needed only once..."
  npm install || { echo "Installation failed. Install Node.js from nodejs.org and try again."; exit 1; }
fi
echo "Open http://localhost:5000 in your browser. Press Ctrl+C to stop."
npm start
