UNAME := $(shell uname)

ifeq ($(UNAME), Darwin)
  DYLIB_EXT := dylib
else
  DYLIB_EXT := so
endif

TARGET := libkaappi_math.$(DYLIB_EXT)

all: $(TARGET)

$(TARGET): src/math.zig
	zig build-lib src/math.zig -dynamic -lc --name kaappi_math
	mv libkaappi_math.$(DYLIB_EXT) $(TARGET) 2>/dev/null || true

clean:
	rm -f $(TARGET) libkaappi_math.$(DYLIB_EXT) libmath.dylib libmath.so

.PHONY: all clean
