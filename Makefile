CC = gcc
CFLAGS = -Wall -Wextra -std=c99 -g
TARGET = static_demo
SOURCES = main.c file1.c file2.c
OBJECTS = $(SOURCES:.c=.o)

# Default target
all: $(TARGET) verify-symbols

# Build the main program
$(TARGET): $(OBJECTS)
	$(CC) $(CFLAGS) -o $@ $(OBJECTS)

# Compile individual object files
%.o: %.c functions.h
	$(CC) $(CFLAGS) -c $< -o $@

# Run the program
run: $(TARGET)
	@echo "=== Running the demo program ==="
	./$(TARGET)

# Verify symbol visibility using nm (if available) or objdump
verify-symbols: $(OBJECTS) $(TARGET)
	@echo ""
	@echo "=== Symbol Table Analysis ==="
	@echo ""
	@echo "1. Symbols in file1.o:"
	@echo "   Global symbols (T = text/code, visible externally):"
	@if command -v nm >/dev/null 2>&1; then \
		nm file1.o | grep -E '^[0-9a-fA-F]+ T ' || echo "   No global text symbols found"; \
	else \
		objdump -t file1.o | grep -E ' g .*F ' | awk '{print "   " $$NF}' || echo "   No global symbols found"; \
	fi
	@echo "   Local/static symbols (t = local text, not visible externally):"
	@if command -v nm >/dev/null 2>&1; then \
		nm file1.o | grep -E '^[0-9a-fA-F]+ t ' || echo "   No local text symbols found"; \
	else \
		objdump -t file1.o | grep -E ' l .*F ' | awk '{print "   " $$NF}' || echo "   No local symbols found"; \
	fi
	@echo ""
	@echo "2. Symbols in file2.o:"
	@echo "   Global symbols (T = text/code, visible externally):"
	@if command -v nm >/dev/null 2>&1; then \
		nm file2.o | grep -E '^[0-9a-fA-F]+ T ' || echo "   No global text symbols found"; \
	else \
		objdump -t file2.o | grep -E ' g .*F ' | awk '{print "   " $$NF}' || echo "   No global symbols found"; \
	fi
	@echo "   Local/static symbols (t = local text, not visible externally):"
	@if command -v nm >/dev/null 2>&1; then \
		nm file2.o | grep -E '^[0-9a-fA-F]+ t ' || echo "   No local text symbols found"; \
	else \
		objdump -t file2.o | grep -E ' l .*F ' | awk '{print "   " $$NF}' || echo "   No local symbols found"; \
	fi
	@echo ""
	@echo "3. All symbols in the final executable:"
	@if command -v nm >/dev/null 2>&1; then \
		echo "   Global functions from our code:"; \
		nm $(TARGET) | grep -E '^[0-9a-fA-F]+ T (global_function|call_static|demonstrate_static)'; \
		echo "   Note: Static functions are not visible in the final executable's global symbol table"; \
	else \
		echo "   Use 'objdump -t $(TARGET)' to see all symbols"; \
	fi

# Create a test that demonstrates compilation failure when trying to access static functions
test-static-access:
	@echo "=== Testing Static Function Access Restrictions ==="
	@echo "Creating a test file that tries to access static functions..."
	@echo '#include <stdio.h>' > test_static_access.c
	@echo 'extern void static_function_file1(void);  // This declaration will not help' >> test_static_access.c
	@echo 'int main(void) {' >> test_static_access.c
	@echo '    static_function_file1();  // This should cause a linker error' >> test_static_access.c
	@echo '    return 0;' >> test_static_access.c
	@echo '}' >> test_static_access.c
	@echo ""
	@echo "Attempting to compile test_static_access.c with file1.o..."
	@if $(CC) $(CFLAGS) test_static_access.c file1.o -o test_static_access 2>/dev/null; then \
		echo "ERROR: Compilation should have failed but succeeded!"; \
	else \
		echo "SUCCESS: Compilation failed as expected - static functions are not accessible!"; \
	fi
	@rm -f test_static_access.c test_static_access

# Clean up generated files
clean:
	rm -f $(OBJECTS) $(TARGET) test_static_access test_static_access.c

# Full demonstration
demo: clean all run verify-symbols test-static-access
	@echo ""
	@echo "=== Summary ==="
	@echo "✓ Static functions are limited to their compilation unit"
	@echo "✓ Non-static functions are visible globally"
	@echo "✓ Multiple static functions can have the same name in different files"
	@echo "✓ Static functions cannot be accessed from other compilation units"

.PHONY: all run verify-symbols test-static-access clean demo