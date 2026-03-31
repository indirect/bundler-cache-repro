#!/bin/bash
set -euo pipefail
set -x

export GEM_HOME="$PWD/gem_home"

echo "Set up our known state cache"
rm -rf ~/.bundle/cache/compact_index/beta.gem.coop.443.9a30e7dc7e17c962d70d012c79583d6c
mkdir -p ~/.bundle/cache/compact_index/beta.gem.coop.443.9a30e7dc7e17c962d70d012c79583d6c
cp -r compact_index/beta.gem.coop.443.9a30e7dc7e17c962d70d012c79583d6c/* ~/.bundle/cache/compact_index/beta.gem.coop.443.9a30e7dc7e17c962d70d012c79583d6c/

echo "Demonstrate the md5 of versions cache matches etag file content"
md5sum ~/.bundle/cache/compact_index/beta.gem.coop.443.9a30e7dc7e17c962d70d012c79583d6c/versions | cut -d ' ' -f 1
echo "$(cat ~/.bundle/cache/compact_index/beta.gem.coop.443.9a30e7dc7e17c962d70d012c79583d6c/versions.etag)"

echo "Demonstrate that the last ruby-shell in cache is 3.6.19"
cat ~/.bundle/cache/compact_index/beta.gem.coop.443.9a30e7dc7e17c962d70d012c79583d6c/versions | grep ruby-shell | tail -n1

echo "Run Bundler expecting the cache to update"
DEBUG_COMPACT_INDEX=true bundle install --verbose

echo "Show that the last ruby-shell in cache is (still) 3.6.19"
cat ~/.bundle/cache/compact_index/beta.gem.coop.443.9a30e7dc7e17c962d70d012c79583d6c/versions | grep ruby-shell | tail -n1

echo "Show Bundler wrote the new etag without updating the cached versions???"
md5sum ~/.bundle/cache/compact_index/beta.gem.coop.443.9a30e7dc7e17c962d70d012c79583d6c/versions | cut -d ' ' -f 1
echo "$(cat ~/.bundle/cache/compact_index/beta.gem.coop.443.9a30e7dc7e17c962d70d012c79583d6c/versions.etag)"

echo "Show that the new etag matches what the server is now providing"
curl -sI https://beta.gem.coop/cooldown/versions | grep "etag"

echo "Show that the gem version is present on the server"
curl -s https://beta.gem.coop/cooldown/versions | grep "ruby-shell 3.6.20"

echo "Show that Bundler cannot find the version because it did not write the new versions"
bundle install
