#include <stdio.h>
#include <unistd.h>
#include <stdlib.h>
#include <sys/mman.h>
#include <fcntl.h>
#include <sys/wait.h>

#define DATA_SIZE 16*1024*1024

char info[DATA_SIZE];
char data[DATA_SIZE] = {1};

int main() {
	printf("PID: %u\n", getpid());

	const long PAGE_SIZE = sysconf(_SC_PAGE_SIZE);
	printf("PAGE_SIZE: %ld\n", PAGE_SIZE);

	printf("#1 (press ENTER to continue)"); getchar();

	// a

    //realloc(info, DATA_SIZE + 3 * 1024 * 1024); wouldn't work cause it wouldn't go  to the rss
	for (int i = 0; i < 3 * 1024 * 1024; i += 4096) {
		info[i] = 1;  // Writing to memory forces the OS to load the page into RAM.
	}

	//3 MB = 3 * 1024 * 1024 b
       //ALREADY TESTED WORKIN

	printf("#2 (press ENTER to continue)"); getchar();

	// b

	for (int i = 0; i < 256; i++) {
		int x = data[DATA_SIZE - (i * PAGE_SIZE) - 1];  // Accessing 256 bytes of initialized `.data` section
	}



	
	printf("#3 (press ENTER to continue)"); getchar();

	// c

    pid_t p = fork();
	if( p == 0){//child process
		sleep(30);
		exit(0);
	}else if (p > 0) { //parent process
		wait(NULL);
	} else { //fork failed
		perror("fork failed");
		exit(EXIT_FAILURE);
	}


	printf("#4 (press ENTER to continue)"); getchar();

	// d

	void *new_code = mmap(NULL, 4 * 1024, PROT_READ | PROT_EXEC, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);  // 4KB for code
	void *new_data = mmap(NULL, 512 * 1024, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);  // 512KB for data


	printf("#5 (press ENTER to continue)"); getchar();

	// e

	for (int i = 0; i < 128 * 1024; i++) {
		((char*)new_data)[i] = 42;  // Write to the new data region (128KB)
	}

	printf("END (press ENTER to continue)"); getchar();

	return 0;
}


