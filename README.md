# Static Function Verification Demo

This project demonstrates the difference between static and non-static functions in C, specifically how static functions are limited to their compilation unit while non-static functions leak to the global symbol namespace.

## Files Overview

- `file1.c` - Contains static and non-static functions
- `file2.c` - Contains static and non-static functions (including duplicate static function names)
- `functions.h` - Header file with declarations for non-static functions only
- `main.c` - Main program demonstrating function visibility
- `Makefile` - Build system with symbol analysis
- `verify_static.sh` - Comprehensive verification script

## Key Concepts Demonstrated

### Static Functions
- **Internal linkage**: Only visible within their compilation unit
- **No global namespace pollution**: Don't appear in global symbol table
- **Allow duplicate names**: Multiple files can have static functions with same name
- **Encapsulation**: Cannot be accessed from other files, even with extern declarations

### Non-static Functions
- **External linkage**: Visible across all compilation units
- **Global namespace**: Appear in global symbol table
- **Unique names required**: Duplicate names cause linker errors
- **Cross-file access**: Can be called from any file that includes proper declaration

## Usage

### Quick Demo
```bash
# Run the complete demonstration
make demo
```

### Step-by-Step
```bash
# 1. Build the project
make all

# 2. Run the main program
make run

# 3. Analyze symbol tables
make verify-symbols

# 4. Test static function access restrictions
make test-static-access

# 5. Run comprehensive verification
./verify_static.sh
```

### Individual Commands
```bash
# Clean build
make clean

# Build only
make all

# Run program only
./static_demo

# Symbol analysis only
make verify-symbols
```

## Expected Output

### Program Output
The demo program will show:
1. Successful calls to global functions from both files
2. Successful calls to static functions through wrapper functions
3. Demonstration of static function scope within each file
4. Explanation of why direct static function calls would fail

### Symbol Analysis
The symbol analysis will show:
- **Global symbols (T)**: Non-static functions visible externally
- **Local symbols (t)**: Static functions visible only within their compilation unit
- **Missing symbols**: Static functions not present in final executable's global symbol table

### Verification Results
The verification script will confirm:
- ✓ Static functions have internal linkage
- ✓ Non-static functions have external linkage
- ✓ Duplicate static function names work without conflict
- ✓ Static functions cannot be accessed from other compilation units
- ✓ Proper encapsulation and namespace management

## Technical Details

### Compilation Units
Each `.c` file is compiled separately into an object file (`.o`), creating distinct compilation units. Static functions exist only within their compilation unit's scope.

### Symbol Visibility
- **nm tool**: Shows symbol types (T=global text, t=local text)
- **objdump**: Alternative symbol analysis tool
- **Linker**: Resolves global symbols but cannot access static ones

### Linkage Types
- **Internal linkage (static)**: Symbol not available to other compilation units
- **External linkage (non-static)**: Symbol available to other compilation units

This demonstration proves that static functions provide true encapsulation at the compilation unit level, while non-static functions contribute to the global symbol namespace and can cause naming conflicts.