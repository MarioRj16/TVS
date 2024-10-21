#!/bin/bash

BACH="./bach"
SOURCE_FILE="bach.c"  # Adjust if needed

# Test result
TEST_RESULT=0

# Compile the bach shell program
echo "Compiling bach shell program..."
gcc -o $BACH $SOURCE_FILE
if [ $? -ne 0 ]; then
    echo "Compilation failed!"
    exit 1
fi
echo "Compilation succeeded!"

# Function to run test cases
run_test() {
    local description=$1
    local command=$2

    echo -n "$description: "

    # Run the command using bach and check if it runs successfully
    echo "$command" | $BACH > /dev/null 2>&1

    if [ $? -eq 0 ]; then
        echo "OK"
    else
        echo "FAIL"
        TEST_RESULT=1
    fi
}

# Test cases
# Test 0: no input
run_test "Test 0: no input" ""

# Test 1: ls command (no arguments)
run_test "Test 1: ls command" "ls"

# Test 2: cat command with arguments
echo -e "content of text1.txt" > text1.txt
echo -e "content of text2.txt" > text2.txt
run_test "Test 2: cat text1.txt text2.txt" "cat text1.txt text2.txt"
rm text1.txt text2.txt

# Test 3: cat with redirection
run_test "Test 3: cat text.txt > copy.txt" "cat text.txt > copy.txt"
rm copy.txt

# Test 4: cat | grep abc
echo "abc" > text.txt
run_test "Test 4: cat text.txt | grep abc" "cat text.txt | grep abc"
rm text.txt

# Test 5: cat | grep abc > output.txt
run_test "Test 5: cat text.txt | grep abc > output.txt" "cat text.txt | grep abc > output.txt"
rm output.txt

# Test 6: cd command
run_test "Test 6: cd to /tmp" "cd /tmp; pwd"

# Test 7: exit command
run_test "Test 7: exit command" "exit"

# Summary of results
if [ $TEST_RESULT -eq 0 ]; then
    echo "All tests passed!"
else
    echo "Some tests failed!"
fi
