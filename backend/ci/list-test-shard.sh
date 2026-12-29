#!/bin/sh
set -eu

shard="$1"
total="$2"

cd "$(dirname "$0")/../src/test/java"
find . -type f \( -name 'Test*.java' -o -name '*Test.java' -o -name '*Tests.java' -o -name '*TestCase.java' \) \
  | sed 's|^\./||' \
  | LC_ALL=C sort \
  | awk -v shard="$shard" -v total="$total" 'NR % total == shard % total'
