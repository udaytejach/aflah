#!/bin/sh
# Builds the app and publishes it to Firebase Hosting (site: aflahecom).
# Live at https://aflahecom.web.app, and on its custom domain once that is connected.
# deploy.sh still publishes the GitHub Pages copy.
set -e
cd "$(dirname "$0")"
flutter build web --release --base-href /
firebase deploy --only hosting:aflahecom --project aflahecom
echo "Deployed — live at https://aflahecom.web.app"
