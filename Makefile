# SPDX-License-Identifier: BSD-3-Clause
# Copyright (c) 2026 buntatoes

HLC ?= hlc
CC ?= gcc
AR ?= ar

PREFIX_OUT ?= zig-out
BUILD_DIR ?= build

HLC_CPU ?= x86-64-v2
HLC_FLAGS := --no-gc --cpu $(HLC_CPU) --visibility hidden -O2 -I src
SRCS := src/vec.hln src/matrix.hln src/geom.hln src/c_abi.hln

.PHONY: all install-headers test cross clean

all: $(PREFIX_OUT)/lib/libgraphene-1.0.so.0.1000.8 $(PREFIX_OUT)/lib/libcoupe.a install-headers

$(PREFIX_OUT)/lib/libgraphene-1.0.so.0.1000.8: $(SRCS) h.toml
	@mkdir -p $(PREFIX_OUT)/lib
	$(HLC) --shared $(HLC_FLAGS) src/c_abi.hln -Wl,-soname,libgraphene-1.0.so.0 -Wl,--as-needed -Wl,-s -o $@
	ln -sf libgraphene-1.0.so.0.1000.8 $(PREFIX_OUT)/lib/libgraphene-1.0.so.0
	ln -sf libgraphene-1.0.so.0 $(PREFIX_OUT)/lib/libgraphene-1.0.so

$(BUILD_DIR)/coupe.o: $(SRCS) h.toml
	@mkdir -p $(BUILD_DIR)
	$(HLC) -c --pic $(HLC_FLAGS) src/c_abi.hln -o $@

$(PREFIX_OUT)/lib/libcoupe.a: $(BUILD_DIR)/coupe.o
	@mkdir -p $(PREFIX_OUT)/lib
	$(AR) rcs $@ $<

install-headers:
	@mkdir -p $(PREFIX_OUT)/include/graphene-1.0 $(PREFIX_OUT)/lib/pkgconfig
	cp -a include/graphene-1.0/*.h $(PREFIX_OUT)/include/graphene-1.0/
	cp -a pkgconfig/graphene-1.0.pc $(PREFIX_OUT)/lib/pkgconfig/

test: all
	$(HLC) test
	@mkdir -p $(BUILD_DIR)
	$(CC) -O2 -Iinclude tests/c_abi_parity.c -L$(PREFIX_OUT)/lib -Wl,-rpath,'$$ORIGIN/../$(PREFIX_OUT)/lib' -lgraphene-1.0 -lm -o $(BUILD_DIR)/c_abi_parity
	LD_LIBRARY_PATH=$(PREFIX_OUT)/lib ./$(BUILD_DIR)/c_abi_parity
	$(CC) -O2 -Iinclude tests/c_abi_parity.c $(PREFIX_OUT)/lib/libcoupe.a -lm -o $(BUILD_DIR)/c_abi_parity_static
	./$(BUILD_DIR)/c_abi_parity_static

cross: all
	@mkdir -p $(PREFIX_OUT)/lib/i386-linux-gnu $(PREFIX_OUT)/lib/aarch64-linux-gnu
	$(HLC) --shared --no-gc --target i686-linux-gnu --visibility hidden -O2 -I src src/c_abi.hln -Wl,-soname,libgraphene-1.0.so.0 -Wl,--as-needed -Wl,-s -o $(PREFIX_OUT)/lib/i386-linux-gnu/libgraphene-1.0.so.0.1000.8
	ln -sf libgraphene-1.0.so.0.1000.8 $(PREFIX_OUT)/lib/i386-linux-gnu/libgraphene-1.0.so.0
	ln -sf libgraphene-1.0.so.0 $(PREFIX_OUT)/lib/i386-linux-gnu/libgraphene-1.0.so
	$(HLC) --shared --no-gc --target aarch64-linux-gnu --visibility hidden -O2 -I src src/c_abi.hln -Wl,-soname,libgraphene-1.0.so.0 -Wl,--as-needed -Wl,-s -o $(PREFIX_OUT)/lib/aarch64-linux-gnu/libgraphene-1.0.so.0.1000.8
	ln -sf libgraphene-1.0.so.0.1000.8 $(PREFIX_OUT)/lib/aarch64-linux-gnu/libgraphene-1.0.so.0
	ln -sf libgraphene-1.0.so.0 $(PREFIX_OUT)/lib/aarch64-linux-gnu/libgraphene-1.0.so

clean:
	rm -rf $(BUILD_DIR) $(PREFIX_OUT)
