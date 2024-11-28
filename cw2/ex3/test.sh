#!/bin/bash

# Set the PID (replace with the actual PID of the process you want to monitor)
PID=13116

# Capture the memory info from smaps into test files
cat /proc/$PID/smaps > tests/test1.txt
read -p "Press Enter to continue and capture memory info for test2..."

cat /proc/$PID/smaps > tests/test2.txt
read -p "Press Enter to continue and capture memory info for test3..."

cat /proc/$PID/smaps > tests/test3.txt
read -p "Press Enter to continue and capture memory info for test4..."

cat /proc/$PID/smaps > tests/test4.txt
read -p "Press Enter to continue and capture memory info for test5..."

cat /proc/$PID/smaps > tests/test5.txt
read -p "Press Enter to continue and capture memory info for test6..."

cat /proc/$PID/smaps > tests/test6.txt

# Compare the test files using diff
diff tests/test1.txt tests/test2.txt > tests/diff1.txt
diff tests/test2.txt tests/test3.txt > tests/diff2.txt
diff tests/test3.txt tests/test4.txt > tests/diff3.txt
diff tests/test4.txt tests/test5.txt > tests/diff4.txt
diff tests/test5.txt tests/test6.txt > tests/diff5.txt

echo "Memory info captured and differences computed!"
