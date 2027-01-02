# Build pymunk as a native .mpy: make MPY_DIR=<micropython checkout> ARCH=x64
# SPDX-License-Identifier: MIT

# `make clean` needs MPY_DIR too: the build rules come from MicroPython.
ifeq ($(strip $(MPY_DIR)),)
$(error Set MPY_DIR to a MicroPython v1.29.0 checkout: make MPY_DIR=/path/to/micropython ARCH=x64)
endif

ARCH ?= x64
MOD = pymunk
CHIPMUNK = ../vendor/chipmunk
CHIPMUNK_SRC = $(notdir $(wildcard $(CHIPMUNK)/src/*.c))
SRC = pymunk_natmod.c $(CHIPMUNK_SRC)
vpath %.c $(CHIPMUNK)/src

# The shared build kit, cloned here at the pinned tag on the first build.
# Set NATMOD_DIR to use a checkout of your own.
NATMOD_KIT_REF ?= v0.2.2
NATMOD_DIR ?= $(CURDIR)/.natmod-$(NATMOD_KIT_REF)/natmod
NATMOD_BINDINGS = ../src/mod_pymunk.c
NATMOD_BINDING_OBJ = pymunk_natmod.o
NATMOD_GLOBALS = pm_module_globals_table
NATMOD_LIBM = 1
NATMOD_CONFIG = pymunk_config.h
ifeq ($(ARCH),rv32imc)
MICROPY_FLOAT_IMPL = float
endif

PYMUNK_REVISION := $(shell git -C .. describe --always --dirty --abbrev=7 2>/dev/null || echo unknown)
# Small pools can grow on a fragmented MicroPython heap.
CFLAGS += -isystem $(CHIPMUNK)/include -DCP_USE_DOUBLES=0 -DCP_BUFFER_BYTES=1024 -DPYMUNK_REVISION='"$(PYMUNK_REVISION)"'
ifeq ($(PYMUNK_FAULT_INJECT),1)
CFLAGS += -DPYMUNK_FAULT_INJECT=1
# Keep fault-injection objects apart from a normal build of the same ARCH.
BUILD ?= build-fault-$(ARCH)
endif
CFLAGS += -DNDEBUG -Wno-unused-function -Wno-sign-compare -fno-math-errno -fno-builtin-sinf -fno-builtin-cosf

# The clone rule below must not become the default goal.
.DEFAULT_GOAL := all

$(NATMOD_DIR)/natmod.mk:
	git clone --quiet --depth 1 --branch $(NATMOD_KIT_REF) https://github.com/PyDevices/micropython-natmod $(dir $(NATMOD_DIR))
include $(NATMOD_DIR)/natmod.mk

# Refresh the shared output from the selected build directory, even when
# switching back to an architecture whose linked file is already current.
.PHONY: $(MOD).mpy

$(addprefix $(BUILD)/,$(SRC:.c=.o)): $(wildcard $(CHIPMUNK)/include/chipmunk/*.h)
$(addprefix $(BUILD)/,$(SRC:.c=.o)): ../src/pymunk_alloc.h
$(addprefix $(BUILD)/,$(CHIPMUNK_SRC:.c=.o)): CFLAGS += -include ../src/pymunk_alloc.h
