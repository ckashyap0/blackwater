cd /home/claude/f5m/k
# bakes every name in /tmp/fin4/queue that has no info.json yet; one at a time; waits for new names until /tmp/fin4/stop exists
while true; do d=0; for n in $(cat /tmp/fin4/queue); do [ -f /tmp/fin4/$n/info.json ] || { cp props_w.py /tmp/fin4/props_used_$n.py; timeout 900 python3 run.py $n /tmp/fin4 --samples 3 >> /tmp/fin4/log 2>&1; [ -f /tmp/fin4/$n/info.json ] || echo "FAIL $n" >> /tmp/fin4/log; d=1; }; done; [ -f /tmp/fin4/stop ] && break; [ $d = 0 ] && sleep 10; done
