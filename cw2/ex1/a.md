## Exercise 1

**a) Consider Figures 5-18 through 5-23. What changes would need to be made to these figures if the architectural limit for physical memory were to be increased to 64 PB?**

----

### RESPONSE

Knowing that the current physical address limit is 52 bits, that can address a maximum of 4 PB(since it can address to 2^(number of bits) in this case 52). 
It would need to increase that limit to 56 (2^56 +-= 56 PB) in the page table entries(PML4E, PDPTE, PDE, and PTE).

