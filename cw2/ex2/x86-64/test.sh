make all > /dev/null

if diff <(./prog) <(cat /etc/os-release) > /dev/null; then
    echo "[+] - Test passed"
else
    echo "[-] - Test failed"
fi

rm prog prog.o
