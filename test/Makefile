SRC = ${BTX_SRC}
METABABEL_ROOT= .

CPPFLAGS = -I $(SRC)/ -I $(METABABEL_ROOT)/include/ $(shell pkg-config --cflags babeltrace2)
CFLAGS += -fpic -Wall -Werror
CXXFLAGS += -fpic -Wall -Werror
LDFLAGS += -shared
LDLIBS = $(shell pkg-config --libs babeltrace2)

# babeltrace2's plugin descriptors are packed structs holding pointers, which Apple's
# linker refuses with chained fixups ("ld: pointer not aligned"). Link a minimal plugin
# to detect it, and disable chained fixups only when that is what makes the link work.
PROBE_LINK = $(CC) $(CPPFLAGS) $(CFLAGS) -shared $(METABABEL_ROOT)/test/plugin_link_probe.c $(LDLIBS) -o /dev/null
NO_FIXUP_CHAINS := $(shell $(PROBE_LINK) >/dev/null 2>&1 || { $(PROBE_LINK) -Wl,-no_fixup_chains >/dev/null 2>&1 && echo -Wl,-no_fixup_chains; })
LDFLAGS += $(NO_FIXUP_CHAINS)

# Allocation-failure injection (test/test_alloc_failures.rb): compile the generated
# files, not the user callbacks, with test/alloc_failure.h
ifdef BTX_ALLOC_FAILURES
$(SRC)/btx_main.o $(patsubst %.c,%.o,$(wildcard $(SRC)/metababel/*.c)): \
  CPPFLAGS += -include $(METABABEL_ROOT)/test/alloc_failure.h
endif

CFILES   = $(wildcard $(SRC)/*.c) $(wildcard $(SRC)/metababel/*.c)
CPPFILES = $(wildcard $(SRC)/*.cpp)
OBJFILES = $(CPPFILES:.cpp=.o) $(CFILES:.c=.o)

${BTX_SO_UUID}: $(OBJFILES)
	$(CXX) $(LDFLAGS) $(OBJFILES) $(LDLIBS) -o $@

.PHONY: clean
clean:
	$(RM) $(OBJFILES) ${BTX_SO_UUID}
