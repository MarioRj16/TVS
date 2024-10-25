### Exercise 2

**a) List and explain the sequence of calls performed by the program in x86-64/prog.s**

----

From all the sequence call we can presume this works as print.
First there is the call to ```openat``` where we open the file ```/etc/os-release``` in read-only mode.

Then there is a call to ```Lseek``` where we reposition the file offset of the open file description associated with the file descriptor fd to the argument offset according  to
the directive. In this case we are repositioning it to the beginning with a 0 for offset. Returning the new file offset

After that there is a call to ```nmap```  that maps the file``` (/etc/os-release)``` into memory using the mmap system call (number 9). The protection is set to read-only (```PROT_READ```)

Next we simply have a call to ```write```writes the content of the mapped file to standard output(the content inside ```etc/os-release```) 

To finish it off we have a call to ```exit``` to exit the program

----

### Conclusion

This program opens the file ```/etc/os-release```, uses ```lseek``` to adjust the file offset, maps the file into memory using mmap, writes the contents of the file to the terminal (standard output), and then exits.

The file ```/etc/os-release``` usually contains information about the operating system, so the program effectively prints that file's contents to the terminal.