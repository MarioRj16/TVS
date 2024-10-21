#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <fcntl.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <sys/stat.h>
#include <unistd.h>
#include <ctype.h>

#define FALSE 0
#define TRUE !FALSE

#define MAX_LINE 80
#define MAX_ARGS 10


char *trim(char *str) {
    char *end;
    while(isspace((unsigned char)*str)) str++;

    if(*str == 0)
        return str;

    end = str + strlen(str) - 1;
    while(end > str && isspace((unsigned char)*end)) end--;

    *(end+1) = 0;
    return str;
}


void exec_cmd(char * command) {
    char * args[MAX_ARGS];
    char * cmd = strtok(command,">");
    char * final = strtok(NULL,">");
    char * token = strtok(cmd, " ");
    int i = 0;
    while (token != NULL) {
        args[i++] = token;
        token = strtok(NULL, " >");
    }


    args[i] = NULL; //terminate array with NULL
    int p = fork();
    if (p == 0) { //child process
        if (final != NULL) {
            int fd = open(trim(final), O_WRONLY | O_CREAT | O_TRUNC, 0644);  //open the file for writing
            if (fd == -1) {
                perror("open failed");
                exit(EXIT_FAILURE);
            }
            dup2(fd, STDOUT_FILENO);  //redirect stdout to the file
            close(fd);  //close the file descriptor after redirecting
        }

        execvp(args[0],args);
        perror("execvp failed");  // Error if exec fails
        exit(EXIT_FAILURE);
    } else if (p > 0) { //parent process
        wait(NULL);
    } else { //fork failed
        perror("fork failed");
        exit(EXIT_FAILURE);
    }
}


void exec_pipe(char * input){
    char * execs[MAX_ARGS];
    char * cmd = strtok(input,"|");
    int num_execs = 0;
    while (cmd != NULL){
        execs[num_execs++] = cmd;
        cmd = strtok(NULL,"|");
    }
    int fd[2];
    int inputCommand = 0;
    for (int i = 0; i < num_execs ; i++){
        pipe(fd); //create pipe
        pid_t p = fork();
        if (p == 0){ //child process
            dup2(inputCommand,0);
            if(i < num_execs - 1){ //copy input to stdout if not last
                dup2(fd[1],1);
            }

            close(fd[0]); //close read
            exec_cmd(execs[i]);
            exit(EXIT_FAILURE);
        } else if (p > 0){ //parent process
            wait(NULL);
            close(fd[1]); //close write
            inputCommand = fd[0]; //save input for next
        }else{ //fork failed
            perror("fork failed");
            exit(EXIT_FAILURE);
        }
    }

}

int is_all_whitespace(const char *str) {
    while (*str) {
        if (!isspace(*str)) {
            return FALSE;
        }
        str++;
    }
    return TRUE; 
}

int main() {
    char input[MAX_LINE];
    char workingDirectory[256];

    while (TRUE) {
        // Display prompt with current working directory
        printf("%s$ ", getcwd(workingDirectory, sizeof(workingDirectory)));

        // Read user input
        if (fgets(input, MAX_LINE, stdin) == NULL) {
            break;
        }

        // Remove newline character
        input[strcspn(input, "\n")] = 0;

        // Ignore empty or whitespace-only input
        if (is_all_whitespace(input)) {
            continue;
        }

        // Handle exit command
        if (strcmp(input, "exit") == 0) {
            break;
        }

        // Handle 'cd' command
        char cmp[MAX_LINE];
        strcpy(cmp, input);
        char *command = strtok(cmp, " ");

        if (strcmp(command, "cd") == 0) {
            char *directory = strtok(NULL, " ");
            if (directory == NULL) {
                directory = getenv("HOME");  // Default to HOME if no argument is provided
            }
            if (chdir(directory) != 0) {
                perror("cd failed"); // Provide feedback on failure
            }
            continue;
        }

        // Execute commands with or without pipes
        if (strchr(input, '|')) {
            exec_pipe(input);
        } else {
            exec_cmd(input);
        }
    }

    return 0;
}