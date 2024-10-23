### Exercise 2

**a) List and explain the sequence of calls performed by the program in x86-64/prog.s**

----

From all the sequence call we can presume this works as print.
First there is the call to ```openat``` where we open the file ```/etc/os-release``` in read-only mode.

Then there is a call to ```lseek``` 