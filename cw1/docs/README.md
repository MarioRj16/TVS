# ISEL - System Virtualization Techniques
## *Coursework Assignment 1*
## Bach (bash alternative from chelas)

### Overview

This program is a simple shell written in C. It accepts user commands, executes them, and supports both single commands and pipes between commands. It also supports basic output redirection (e.g., ```command > file.txt```).

### Features:
- Execute single commands: Runs basic commands like ```ls```, ```cat```, etc.

- Piping: Supports chaining commands using pipes (e.g., ```ls | grep file```).

- Output redirection: Redirects output to a file using ```>```.

- Change directory: Allows changing the current working directory using ```cd```.

- Sequential Execution: Commands connected by pipes are executed one after the other in sequence.

## How it Works

### Components:

#### ```exec_cmd``` Function:

- Executes a single command with optional output redirection.
- The command is parsed to detect if output redirection (```>```) is used, and if so, output is redirected to the specified file.
- Uses fork() to create a child process and execvp() to replace the process image with the specified command.
- The parent process waits for the child to finish using wait().

#### ```exec_pipe``` Function:

- Handles the execution of multiple commands connected by pipes (```|```).
- Each command is forked into a separate child process.
- Pipes are used to pass the output of one command as input to the next.
- The parent process waits for each child process to finish sequentially before starting the next one.

#### Main Loop:

- The program displays the current working directory as a prompt, takes user input, and processes it.
- It supports changing the directory with ```cd```, running single commands, and executing commands with pipes.
- The loop continues until the user enters exit.


### Additional Notes:

- **Error Handling**: Basic error handling is implemented, such as checking if ```fork()``` or ```execvp()``` fails and printing error messages accordingly.
- **Sequential Execution**: In the case of piped commands, the program waits for each command to finish before starting the next one.
