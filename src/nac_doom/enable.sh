#!/bin/sh
set -eu
mkdir -p state
# Publish activation only after apply has copied the validated settings.
touch state/requested
