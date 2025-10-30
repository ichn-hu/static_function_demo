#include <stdio.h>
#include "functions.h"

// Static function - limited to this compilation unit
static void static_function_file2(void) {
    printf("Static function in file2.c - only visible within this file\n");
}

// Non-static function - visible globally
void global_function_file2(void) {
    printf("Global function in file2.c - visible across compilation units\n");
}

// Another static function with same name as in file1.c
// This is allowed because static functions are limited to their compilation unit
static void duplicate_name_function(void) {
    printf("Duplicate name function in file2.c (static)\n");
}

// Function that calls the static function within the same file
void call_static_from_file2(void) {
    printf("Calling static function from within file2.c:\n");
    static_function_file2();
}

// Function to demonstrate that we can call static functions from same file
void demonstrate_static_scope_file2(void) {
    printf("=== Demonstrating static function scope in file2.c ===\n");
    static_function_file2();
    duplicate_name_function();
}

// This function tries to call static functions from file1.c
// This will cause compilation errors if uncommented
/*
void try_to_call_file1_static(void) {
    // These calls will fail because static functions are not visible
    // across compilation units
    static_function_file1();  // ERROR: undefined reference
    duplicate_name_function(); // This will call file2's version, not file1's
}
*/