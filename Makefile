# SPDX-License-Identifier: GPL-3.0-or-later
CC ?= cc
MODULE_FLAGS = -ffreestanding -fno-builtin -fno-stack-protector -fno-tree-loop-distribute-patterns -mno-red-zone -mgeneral-regs-only -fcf-protection=none -U_FORTIFY_SOURCE -D_FORTIFY_SOURCE=0 -nostdlib -Wl,-Bsymbolic,-z,defs,-z,noexecstack,-z,relro,-z,now,-z,nopack-relative-relocs,-z,max-page-size=4096
ifneq ($(findstring -fsanitize=,$(CFLAGS)),)
MODULE_FLAGS = -Wl,-z,defs
endif
CFLAGS ?= -O2
BASE = -std=c11 -Wall -Wextra -Werror -ILibraries/include
.PHONY: all check clean
all: build/QNX4.so
build/QNX4.so: native/filesystems/qnx4/qnx4.c native/filesystems/qnx4/format.h native/filesystems/qnx4/check.h native/filesystems/qnx4/journal.h native/filesystems/qnx4/mutation.h native/filesystems/qnx4/payload.h native/filesystems/qnx4/relocation.h module/firmware/runtime.c
	mkdir -p build
	$(CC) $(BASE) $(CFLAGS) -fPIC -fvisibility=hidden -shared $(MODULE_FLAGS) -o $@ $< module/firmware/runtime.c
ifeq ($(findstring -fsanitize=,$(CFLAGS)),)
	bash tests/check-single-driver.sh $@
endif
build/test_qnx4: tests/test_qnx4.c
	mkdir -p build
	$(CC) $(BASE) $(CFLAGS) -o $@ $< -ldl
build/test_format: tests/test_format.c
	mkdir -p build
	$(CC) $(BASE) $(CFLAGS) -o $@ $< -ldl
build/test_journal: tests/test_journal.c
	mkdir -p build
	$(CC) $(BASE) $(CFLAGS) -o $@ $< -ldl
check: all build/test_qnx4 build/test_format build/test_journal
	test "$$(nm -D --defined-only build/QNX4.so | awk '{print $$3}')" = infiltrator_filesystem_api_v2
	build/test_qnx4 ./build/QNX4.so
	build/test_format ./build/QNX4.so
	build/test_journal ./build/QNX4.so
clean:
	rm -rf build

