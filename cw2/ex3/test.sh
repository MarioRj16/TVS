#!/bin/bash

# Set the PID (replace with the actual PID of the process you want to monitor)
PID=38823

mkdir tests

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
diff test1.txt test2.txt > tests/diff1.txt
diff test2.txt test3.txt > tests/diff2.txt
diff test3.txt test4.txt > tests/diff3.txt
diff test4.txt test5.txt > tests/diff4.txt
diff test5.txt test6.txt > tests/diff5.txt

echo "Memory info captured and differences computed!"
