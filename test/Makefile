SRC = ${BTX_SRC}
METABABEL_ROOT= .

CPPFLAGS = -I $(SRC)/ -I $(METABABEL_ROOT)/include/ $(shell pkg-config --cflags babeltrace2)
CFLAGS += -fpic -Wall -Werror
CXXFLAGS += -fpic -Wall -Werror
LDFLAGS += -shared
LDLIBS = $(shell pkg-config --libs babeltrace2)

# babeltrace2's plugin descriptors are packed structs holding pointers, which
# Apple's linker refuses with chained fixups ("ld: pointer not aligned")
ifeq ($(shell uname -s),Darwin)
LDFLAGS += -Wl,-no_fixup_chains
endif

CFILES   = $(wildcard $(SRC)/*.c) $(wildcard $(SRC)/metababel/*.c)
CPPFILES = $(wildcard $(SRC)/*.cpp)
OBJFILES = $(CPPFILES:.cpp=.o) $(CFILES:.c=.o)

${BTX_SO_UUID}: $(OBJFILES)
	$(CXX) $(LDFLAGS) $(OBJFILES) $(LDLIBS) -o $@

.PHONY: clean
clean:
	$(RM) $(OBJFILES) ${BTX_SO_UUID}
