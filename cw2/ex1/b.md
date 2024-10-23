### Exercise 1

**b) Suppose AMD wants to support virtual address spaces of 512 PB. What changes would need to be made to Figure 5.18? How many different "Page-Map Level-5" tables could then exist for a single process? Read sections 1.1.3 and 5.3.1 and indicate the ranges of canonical addresses for the proposed extension.
**

----

**Changes to be made to Figure 5.18**


# ////ACABAR

To allow support to virtual address spaces of 512 PB we see 2 approaches that we can take. 
Currently AMD64 uses 4-level paging which supports 48-bit virtual address space(about 2^48 bits ≃ 256 TB).

First approach would be to extend the new 5th  level virtual address bytes to allow up to 512 PB.
By following this approach we are basically ignoring the 9 bit convention per level of AMD.

So to support that convention we opted out to select the other option which is to create a new level.
By creating a new level we supporting a 57


**Maximum number of "Page-Map Level-5" tables per process**

<!-- Write your answer here, along with the reasoning behind it. -->


**Ranges of canonical addresses**

<!-- Write your answer here, along with the reasoning behind it. -->

