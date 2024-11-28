### Exercise 1

**b) Suppose AMD wants to support virtual address spaces of 512 PB. What changes would need to be made to Figure 5.18? How many different "Page-Map Level-5" tables could then exist for a single process? Read sections 1.1.3 and 5.3.1 and indicate the ranges of canonical addresses for the proposed extension.
**

----

**Changes to be made to Figure 5.18**

To support a virtual address space of 512 PB (59-bit addressing), Figure 5.18 would require the addition of a Page-Map Level-5 (PML5) table. 
This new level of page mapping would allow for a 9-bit expansion in addressable space. 
With PML5 added, the AMD64 architecture would now have 5 levels of page tables (PML5, PML4, PML3, PML2, PML1), where each level manages 9 bits of the virtual address. This structure covers 57 bits in the page tables. 
For the remaining 2 bits required to reach 59-bit addressing we would need to create yet another level but since we would need 2 bits of virtual address this level would only be 2bits

**Maximum number of "Page-Map Level-5" tables per process**

With the addition of the PML5 level, the highest 9 bits of the virtual address will be 
dedicated to this level, where each PML5 entry covers 512 TB (since each entry in the PML4 table covers 1 TB and 
there are 512 entries per PML5 table). Therefore, for a 512 PB address space, we calculate the number of PML5 tables as follows:
#### 512 PB / 512 TB 

Thus, 1024 distinct "Page-Map Level-5" tables could exist for a single process in this proposed architecture.


**Ranges of canonical addresses**

For a 59-bit virtual address space, the canonical address range would be adjusted as follows:

- Positive Half: Canonical addresses range from 0x0000_0000_0000_0000 to 0x07FF_FFFF_FFFF_FFFF.
- Negative Half: Canonical addresses range from 0xF800_0000_0000_0000 to 0xFFFF_FFFF_FFFF_FFFF.

These ranges cover the valid addressable space for a 59-bit signed canonical address under the proposed extension.

