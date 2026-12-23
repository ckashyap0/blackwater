# go.sh <job.luau>: run one measuring job and print the results
R="python tools/studio/r61/run.py"
$R tools/studio/r61/measure_client.luau Client; $R "$1" Server; $R tools/studio/r61/measure_server.luau Server
sleep 5; $R tools/studio/r61/results.luau Client > /tmp/r.txt; if head -1 /tmp/r.txt | grep -q running; then $R tools/studio/r61/results.luau Client > /tmp/r.txt; fi; cat /tmp/r.txt
