#!/bin/bash

echo "=============================================="
echo "Static vs Non-Static Function Verification"
echo "=============================================="
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    local color=$1
    local message=$2
    echo -e "${color}${message}${NC}"
}

# Clean and build
echo "1. Building the project..."
make clean > /dev/null 2>&1
if make all > build.log 2>&1; then
    print_status $GREEN "✓ Build successful"
else
    print_status $RED "✗ Build failed"
    cat build.log
    exit 1
fi
echo ""

# Run the demo program
echo "2. Running the demo program..."
echo "----------------------------------------"
./static_demo
echo "----------------------------------------"
echo ""

# Analyze symbols
echo "3. Symbol Table Analysis..."
echo ""

# Function to analyze object file symbols
analyze_symbols() {
    local file=$1
    local name=$2

    echo "Analyzing $name:"

    if command -v nm >/dev/null 2>&1; then
        echo "  Global symbols (externally visible):"
        nm "$file" 2>/dev/null | grep -E '^[0-9a-fA-F]+ T ' | while read line; do
            symbol=$(echo "$line" | awk '{print $3}')
            print_status $GREEN "    ✓ $symbol (global)"
        done

        echo "  Static/Local symbols (internal only):"
        nm "$file" 2>/dev/null | grep -E '^[0-9a-fA-F]+ t ' | while read line; do
            symbol=$(echo "$line" | awk '{print $3}')
            print_status $YELLOW "    ⚬ $symbol (static)"
        done
    else
        echo "  Using objdump (nm not available):"
        objdump -t "$file" 2>/dev/null | grep -E 'F.*\.text' | while read line; do
            if echo "$line" | grep -q ' g '; then
                symbol=$(echo "$line" | awk '{print $NF}')
                print_status $GREEN "    ✓ $symbol (global)"
            elif echo "$line" | grep -q ' l '; then
                symbol=$(echo "$line" | awk '{print $NF}')
                print_status $YELLOW "    ⚬ $symbol (static)"
            fi
        done
    fi
    echo ""
}

# Analyze each object file
analyze_symbols "file1.o" "file1.o"
analyze_symbols "file2.o" "file2.o"

# Test static function access restriction
echo "4. Testing static function access restrictions..."

# Create test file that tries to access static functions
cat > test_fail.c << 'EOF'
#include <stdio.h>

// Try to declare and use a static function from another file
extern void static_function_file1(void);

int main(void) {
    printf("Attempting to call static function from another file...\n");
    static_function_file1();  // This should fail at link time
    return 0;
}
EOF

echo "  Attempting to compile code that accesses static functions..."
if gcc -Wall test_fail.c file1.o -o test_fail 2>link_error.log; then
    print_status $RED "  ✗ UNEXPECTED: Static function was accessible!"
    print_status $RED "    This indicates a problem with the test setup."
else
    print_status $GREEN "  ✓ EXPECTED: Static function is not accessible from other compilation units"
    echo "    Link error (as expected):"
    sed 's/^/      /' link_error.log
fi
echo ""

# Test that duplicate static function names work
echo "5. Testing duplicate static function names..."
cat > test_duplicates.c << 'EOF'
#include <stdio.h>
#include "functions.h"

int main(void) {
    printf("Testing that duplicate static function names work in different files...\n");

    // Both files have static functions named 'duplicate_name_function'
    // But they should not conflict because they're static
    demonstrate_static_scope_file1();
    demonstrate_static_scope_file2();

    return 0;
}
EOF

echo "  Compiling program that uses functions from both files..."
if gcc -Wall test_duplicates.c file1.o file2.o -o test_duplicates 2>duplicate_error.log; then
    print_status $GREEN "  ✓ SUCCESS: Duplicate static function names compile without conflict"
    echo "    Running test program:"
    echo "    ----------------------------------------"
    ./test_duplicates
    echo "    ----------------------------------------"
else
    print_status $RED "  ✗ UNEXPECTED: Duplicate static function names caused conflict"
    cat duplicate_error.log
fi
echo ""

# Summary
echo "6. Summary of Static Function Properties:"
print_status $BLUE "================================================"
print_status $GREEN "✓ Static functions have internal linkage (limited to compilation unit)"
print_status $GREEN "✓ Non-static functions have external linkage (globally visible)"
print_status $GREEN "✓ Multiple static functions can have identical names in different files"
print_status $GREEN "✓ Static functions cannot be accessed from other compilation units"
print_status $GREEN "✓ Static functions help prevent naming conflicts and encapsulate functionality"
print_status $BLUE "================================================"

# Cleanup
rm -f test_fail.c test_fail test_duplicates.c test_duplicates
rm -f build.log link_error.log duplicate_error.log

echo ""
echo "Verification complete!"