# Advent of Code - Zig Solutions
# Compile all solutions with optimization

ZIG := zig
ZIGFLAGS := build-exe -O ReleaseFast

SOURCES := $(wildcard day*.zig)
TARGETS := $(SOURCES:.zig=)

.PHONY: all clean

all: $(TARGETS)

day%: day%.zig
	$(ZIG) $(ZIGFLAGS) $<

Day%: Day%.zig
	$(ZIG) $(ZIGFLAGS) $<

clean:
	rm -f $(TARGETS)
	rm -f *.o

.SILENT: clean
