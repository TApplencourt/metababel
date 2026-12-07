#!/bin/bash -xe

CFLAGS="$(pkg-config --cflags babeltrace2) -fpic -shared -Werror"
LDLIBS="$(pkg-config --libs babeltrace2)"
# babeltrace2's plugin descriptors are packed structs holding pointers, which Apple's
# linker refuses with chained fixups ("ld: pointer not aligned"). Link a minimal plugin
# to detect it, and disable chained fixups only when that is what makes the link work.
probe_link() { gcc ../test/plugin_link_probe.c ${CFLAGS} "$@" ${LDLIBS} -o /dev/null 2>/dev/null; }
if ! probe_link && probe_link -Wl,-no_fixup_chains; then
  CFLAGS="${CFLAGS} -Wl,-no_fixup_chains"
fi

# Source
ruby -I ../lib ../bin/metababel --component-type SOURCE \
                                --downstream fake_api.yaml \
                                -o btx_source
gcc -g -o btx_source.so btx_source/*.c btx_source/metababel/*.c -I btx_source/ -I ../include/ ${CFLAGS} ${LDLIBS}
babeltrace2 --plugin-path=. --component=source.metababel_source.btx --component=sink.text.details

# Sink
ruby -I../lib ../bin/metababel --component-type SINK \
                               --upstream fake_api.yaml \
                               -o btx_sink
gcc -g -o btx_sink.so btx_sink/*.c btx_sink/metababel/*.c -I btx_sink/ -I ../include/ ${CFLAGS} ${LDLIBS}
babeltrace2 --plugin-path=. --component=source.metababel_source.btx --component=sink.metababel_sink.btx

#Filter
ruby -I../lib ../bin/metababel --component-type FILTER \
                               --upstream fake_api.yaml \
			       --downstream fake_api.yaml \
			       -o btx_filter
gcc -g -o btx_filter.so btx_filter/*.c btx_filter/metababel/*.c -I btx_filter/ -I ../include/ ${CFLAGS} ${LDLIBS}
babeltrace2 --plugin-path=. --component=source.metababel_source.btx  --component=filter.metababel_filter.btx --component=sink.metababel_sink.btx

# Source timestamp
ruby -I ../lib ../bin/metababel  --component-type SOURCE \
                                 --downstream dust.yaml \
				 --component-type SOURCE \
				 -p dust \
				 --params dust_params.yaml \
			         -o btx_dust
gcc -g -o btx_source.so btx_dust/*.c btx_dust/metababel/*.c -I btx_dust/ -I ../include/ ${CFLAGS} ${LDLIBS}
babeltrace2 --plugin-path=. --component=source.dust.btx  --params='path="./btx_dust/dust.txt"'
