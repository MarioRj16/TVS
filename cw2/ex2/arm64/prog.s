        .section .rodata

data:   .byte  47, 101, 116,  99  // "/etc"
        .byte  47, 111, 115,  45  // "/os-"
        .byte 114, 101, 108, 101  // "rele"
        .byte  97, 115, 101,   0  // "ase\0"
        .byte  73,  83,  69,  76  // "ISEL"

        .text
        .globl _start
_start:
        mov x0, #-100 // dirfd (current working directory)
        ldr x1, =data // pathname
        mov x2, #0 // flags
        mov w8, #56 // int openat(int dirfd, const char *pathname, int flags);
        svc #0 // openat(-100, data, 0, 0) -> fd

        mov x21, x0 // save fd

        mov x2, #2 // // whence
        mov x1, #0 // offset
        mov x0, x21 // fd
        mov w8, #62 // lseek(int fd, off_t offset, int whence);
        svc #0 // lseek(fd, 0, 2) -> offset

        mov x20, x0 // save offset

        mov x0, #0 // addr
        mov x5, #0 // length
        mov x2, #1 // prot
        mov x3, #2 // flags
        mov x1, x20 // offset
        mov x4, x21 // fd
        mov w8, #222 // mmap(void *addr, size_t length, int prot, int flags, int fd, off_t offset);
        svc #0 // mmap(0, 0, 1, 2, fd, offset) -> addr

        mov x19, x0 // save addr

        mov x1, x19 // buf
        mov x2, x20 // count
        mov x0, #1 // fd
        mov w8, #64 // write(int fd, const void *buf, size_t count);
        svc #0 // write(1, addr, offset) -> count

        mov x0, #0 // status
        mov w8, #94 // exit(int status);
        svc #0 // exit(0)

        .end
