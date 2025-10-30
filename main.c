#include <stdio.h>
#include "functions.h"

int main(void) {
    printf("=== Static vs Non-static Function Visibility Demo ===\n\n");

    // Test global functions - these work because they're declared in header
    printf("1. Calling global functions from both files:\n");
    global_function_file1();
    global_function_file2();
    printf("\n");

    // Test calling static functions through wrapper functions
    printf("2. Calling static functions through wrapper functions:\n");
    call_static_from_file1();
    call_static_from_file2();
    printf("\n");

    // Demonstrate static function scope within each file
    printf("3. Demonstrating static function scope:\n");
    demonstrate_static_scope_file1();
    printf("\n");
    demonstrate_static_scope_file2();
    printf("\n");

    // The following calls would cause compilation errors if uncommented:
    // static_function_file1();  // ERROR: undefined reference
    // static_function_file2();  // ERROR: undefined reference

    printf("4. Note: Direct calls to static functions from main() would fail\n");
    printf("   because static functions are not visible outside their compilation unit.\n");
    printf("   This is the key difference between static and non-static functions!\n\n");

    printf("=== Demo completed successfully ===\n");
    return 0;
}