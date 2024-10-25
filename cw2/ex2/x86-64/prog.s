        .section .rodata

data:   .byte  47, 101, 116,  99 # "/etc"
        .byte  47, 111, 115,  45 # "/os-"
        .byte 114, 101, 108, 101 # "rele"
        .byte  97, 115, 101,   0 # "ase\0"
        .byte  73,  83,  69,  76 # "ISEL"

        .text
        .globl _start
_start:
        movq $-100, %rdi # dirfd (current working directory)
        leaq data(%rip), %rsi # pathname
        xorq %rdx, %rdx # flags
        movq $257, %rax # int openat(int dirfd, const char *pathname, int flags, mode_t mode)
        syscall # openat(-100, data, 0, 0) -> fd

        movq %rax, %r15 # save fd

        movq %r15, %rdi # fd
        xorq %rsi, %rsi # offset
        movq $2, %rdx # whence
        movq $8, %rax # lseek(int fd, off_t offset, int whence)
        syscall # lseek(fd, 0, 2) -> 0

        movq %rax, %r14 # save offset

        xorq %rdi, %rdi # addr
        movq %r14, %rsi # length
        movq $1, %rdx # prot (PROT_WRITE)
        movq $2, %r10 # flags (MAP_PRIVATE)
        movq %r15, %r8 # fd
        xorq %r9, %r9 # offset
        movq $9, %rax # void *mmap(void addr[.length], size_t length, int prot, int flags, int fd, off_t offset)
        syscall # 

        movq $1, %rdi # fd (stdout)
        movq %rax, %rsi # buf (mmap)
        movq %r14, %rdx # count
        movq $1, %rax # write(unsigned int fd, const char *buf, size_t count)
        syscall # prints the content of /etc/os-release

        xorq %rdi, %rdi # status
        movq $231, %rax # exit_group(int status)
        syscall

        .end
