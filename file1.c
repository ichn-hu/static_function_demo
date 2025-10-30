#include <stdio.h>
#include "functions.h"

// Static function - limited to this compilation unit
static void static_function_file1(void) {
    printf("Static function in file1.c - only visible within this file\n");
}

// Non-static function - visible globally
void global_function_file1(void) {
    printf("Global function in file1.c - visible across compilation units\n");
}

// Another static function with same name as in file2.c (this should work fine)
static void duplicate_name_function(void) {
    printf("Duplicate name function in file1.c (static)\n");
}

// Function that calls the static function within the same file
void call_static_from_file1(void) {
    printf("Calling static function from within file1.c:\n");
    static_function_file1();
}

// Function to demonstrate that we can call static functions from same file
void demonstrate_static_scope_file1(void) {
    printf("=== Demonstrating static function scope in file1.c ===\n");
    static_function_file1();
    duplicate_name_function();
}