# SPDX-License-Identifier: Apache-2.0
# Copyright (c) 2026 buntatoes

V ?= v
ifeq ($(origin CC),default)
CC := zig cc
endif
ifeq ($(origin AR),default)
AR := zig ar
endif

PREFIX_OUT ?= v-out
BUILD_DIR ?= build

TARGET_X64 ?= x86_64-linux-gnu.2.31
TARGET_X86 ?= x86-linux-gnu.2.31
TARGET_ARM64 ?= aarch64-linux-gnu.2.31

VFLAGS := -nocache -shared -gc none -d no_segfault_handler -d no_backtrace -prod
CFLAGS := -fPIC -O2 -g0 -fvisibility=hidden -Isrc

.PHONY: all test cross clean

all: $(PREFIX_OUT)/lib/libgraphene-1.0.so.0.1000.8 $(PREFIX_OUT)/lib/libcoupe.a install-headers

$(BUILD_DIR)/coupe.c: src/*.v src/abi_types.h v.mod
	@mkdir -p $(BUILD_DIR)
	$(V) -arch amd64 $(VFLAGS) -o $@ src

$(PREFIX_OUT)/lib/libgraphene-1.0.so.0.1000.8: $(BUILD_DIR)/coupe.c
	@mkdir -p $(PREFIX_OUT)/lib
	$(CC) -target $(TARGET_X64) -shared $(CFLAGS) -s -Wl,-soname,libgraphene-1.0.so.0 $< -lm -o $@
	ln -sf libgraphene-1.0.so.0.1000.8 $(PREFIX_OUT)/lib/libgraphene-1.0.so.0
	ln -sf libgraphene-1.0.so.0 $(PREFIX_OUT)/lib/libgraphene-1.0.so

$(PREFIX_OUT)/lib/libcoupe.a: $(BUILD_DIR)/coupe.c
	@mkdir -p $(PREFIX_OUT)/lib $(BUILD_DIR)
	$(CC) -target $(TARGET_X64) -c $(CFLAGS) $< -o $(BUILD_DIR)/coupe.o
	$(AR) rcs $@ $(BUILD_DIR)/coupe.o

.PHONY: install-headers
install-headers:
	@mkdir -p $(PREFIX_OUT)/include/graphene-1.0 $(PREFIX_OUT)/lib/pkgconfig
	cp -a include/graphene-1.0/*.h $(PREFIX_OUT)/include/graphene-1.0/
	cp -a pkgconfig/graphene-1.0.pc $(PREFIX_OUT)/lib/pkgconfig/

test: all
	$(V) -gc none test src/coupe_test.v
	$(CC) -O2 -Iinclude tests/c_abi_parity.c -L$(PREFIX_OUT)/lib -Wl,-rpath,'$$ORIGIN' -lgraphene-1.0 -lm -o $(BUILD_DIR)/c_abi_parity
	LD_LIBRARY_PATH=$(PREFIX_OUT)/lib ./$(BUILD_DIR)/c_abi_parity
	$(CC) -O2 -Iinclude tests/c_abi_parity.c $(PREFIX_OUT)/lib/libcoupe.a -lm -o $(BUILD_DIR)/c_abi_parity_static
	./$(BUILD_DIR)/c_abi_parity_static

cross: all
	@mkdir -p $(PREFIX_OUT)/lib/i386-linux-gnu $(PREFIX_OUT)/lib/aarch64-linux-gnu
	$(V) -arch x86 $(VFLAGS) -o $(BUILD_DIR)/coupe_i386.c src
	$(CC) -target $(TARGET_X86) -shared $(CFLAGS) -s -Wl,-soname,libgraphene-1.0.so.0 $(BUILD_DIR)/coupe_i386.c -lm -o $(PREFIX_OUT)/lib/i386-linux-gnu/libgraphene-1.0.so.0.1000.8
	ln -sf libgraphene-1.0.so.0.1000.8 $(PREFIX_OUT)/lib/i386-linux-gnu/libgraphene-1.0.so.0
	ln -sf libgraphene-1.0.so.0 $(PREFIX_OUT)/lib/i386-linux-gnu/libgraphene-1.0.so
	$(V) -arch arm64 $(VFLAGS) -o $(BUILD_DIR)/coupe_aarch64.c src
	$(CC) -target $(TARGET_ARM64) -shared $(CFLAGS) -s -Wl,-soname,libgraphene-1.0.so.0 $(BUILD_DIR)/coupe_aarch64.c -lm -o $(PREFIX_OUT)/lib/aarch64-linux-gnu/libgraphene-1.0.so.0.1000.8
	ln -sf libgraphene-1.0.so.0.1000.8 $(PREFIX_OUT)/lib/aarch64-linux-gnu/libgraphene-1.0.so.0
	ln -sf libgraphene-1.0.so.0 $(PREFIX_OUT)/lib/aarch64-linux-gnu/libgraphene-1.0.so

clean:
	rm -rf $(BUILD_DIR) $(PREFIX_OUT)
