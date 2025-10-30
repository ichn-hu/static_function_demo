#ifndef FUNCTIONS_H
#define FUNCTIONS_H

// Declarations for global (non-static) functions from file1.c
void global_function_file1(void);
void call_static_from_file1(void);
void demonstrate_static_scope_file1(void);

// Declarations for global (non-static) functions from file2.c
void global_function_file2(void);
void call_static_from_file2(void);
void demonstrate_static_scope_file2(void);

// NOTE: Static functions are NOT declared in header files
// because they are not meant to be used outside their compilation unit
// The following would be incorrect:
// static void static_function_file1(void);  // DON'T DO THIS
// static void static_function_file2(void);  // DON'T DO THIS

#endif // FUNCTIONS_H