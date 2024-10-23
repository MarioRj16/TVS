### Exercise 1

**C) While processing the Present (P) bit in Page-Translation-Table Entry Fields (see Section 5.4.1), one of the entries in Table 8-1 is particularly relevant. Which entry is that, and why?**

----

The Page-Fault Exception (#PF) entry is relevant because it directly relates to what happens when the Present (P) bit is 0. When the bit is cleared, the processor cannot continue normal execution until the page fault is handled, either by loading the missing page or terminating the process if the access is invalid.