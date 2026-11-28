#!/bin/sh
# Builds beta/index.html from index.html: the same app, served at /beta/ so a
# release can be tried in a Safari tab before it reaches the Home Screen app
# (which only ever loads ./index.html). The beta shows a BETA badge, uses the
# real list, and doesn't register a service worker.
set -e
cd "$(dirname "$0")/.."
mkdir -p beta
sed -e 's#var APP_CHANNEL = "live";#var APP_CHANNEL = "beta";#' \
    -e 's#<title>Two Hearts, One Cart</title>#<title>One Cart beta</title>#' \
    -e 's#href="\./manifest\.json"#href="../manifest.json"#' \
    -e 's#\./icons/#../icons/#g' \
    -e 's#navigator\.serviceWorker\.register("\./sw\.js", { updateViaCache: "none" })#Promise.reject(new Error("no service worker in beta"))#' \
    index.html > beta/index.html
for s in 'APP_CHANNEL = "beta"' 'no service worker in beta' '../icons/'; do
  grep -q "$s" beta/index.html || { echo "make-beta: expected change missing: $s" >&2; exit 1; }
done
echo "beta/index.html built from index.html"
