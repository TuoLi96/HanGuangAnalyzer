# HanGuang - Work Directory

All analysis results are stored in the `workdir` directory, which is mounted to `/workdir` inside the Docker container. The contents of each subdirectory are described below.

## A. linux

Stores the Linux kernel source code to be analyzed.

## B. Compile

Stores the compiled intermediate representations (IRs).

## C. database

Stores the databases used by HanGuang:

- **Agent**: Stores the agent's verification records in `TypeState.db`.
- **Bug**: Stores static analysis bug reports in `typestate.db`.
- **Compile**: Stores compilation information, such as header file inclusion and linking relationships, in `compile.db`.
- **Knowledge**: Stores kernel-specific knowledge used by HanGuang.

## D. AgentTasks

Stores the tasks assigned to the agent and their corresponding analysis results.

## E. log

Stores logs generated during the analysis process.

## F. HTML

Stores labels added by users through the web interface.