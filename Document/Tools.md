# HanGuang - Tools

HanGuang provides several tools that can be invoked by the LLM-based agent. Tool definitions are located in `HanGuang/Metadata/Agent/Tools`, and individual tools can be enabled or disabled through the `enabled_tools.json` configuration file.

## A. Kernel-Specific Tools
- get_doc: Retrieve the kernel documentation for a given symbol, such as a function, variable, macro, struct, or type.
- get_func_def: Retrieve the full function definition, including line numbers, from the specified source file. The func_name must be related to src_file: it must be defined, declared, called, or referenced in the specified file. Do not query unrelated functions.
- get_func_use: Retrieve all use locations corresponding to a specified function and its definition source file (.c or .h).
- get_gvar_def: Retrieve the definition of a global variable whose type is a struct, including its line numbers, from the specified source file (.c or .h). The gvar_name must be related to src_file: it must be defined, declared, referenced, or used in the specified file. Do not query unrelated global variables.
- get_macro_def: Retrieve the definition of a macro, including its line numbers, from the specified source file (.c or .h). The macro_name must be related to src_file: it must be defined, used, or referenced in the specified file. Do not query unrelated macros.
- get_struct_def: Retrieve the definition of a struct type, including its line numbers, from the specified source file (.c or .h). The struct_name must be related to src_file: it must be defined, declared, used, or referenced in the specified file. Do not query unrelated struct types.

## B. General Tools
- read_file: Read a file and return its contents with line numbers.
- search_text: Search for fixed text in source files and return matching file paths, line numbers, and contents.