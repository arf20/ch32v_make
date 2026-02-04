CHIP = ch32v00x
CC = build/toolchain/bin/riscv-wch-elf-gcc
AS = build/toolchain/bin/riscv-wch-elf-gcc
AR = build/toolchain/bin/riscv-wch-elf-gcc-ar
RANLIB = build/toolchain/bin/riscv-wch-elf-ranlib

CFLAGS = -std=gnu99 -Os -g -Wall -msmall-data-limit=0 -msave-restore -fmessage-length=0 -fsigned-char -ffunction-sections -fdata-sections -fno-common -Wunused -Wuninitialized -Wno-comment -march=rv32ecxw -mabi=ilp32e
ASFLAGS = -march=rv32ecxw -mabi=ilp32e -x assembler-with-cpp -Os -g -Wall -msmall-data-limit=0 -msave-restore -fmessage-length=0 -fsigned-char -ffunction-sections -fdata-sections -fno-common -Wunused -Wuninitialized -Wno-comment
DEFS = -DPLATFORMIO=60118 -DCH32V003J4 -DCH32V00X -DCH32V00x -DCH32V003 -DSYSCLK_FREQ_48MHz_HSI=48000000 -DSYSCLK_FREQ_48MHZ_HSI=48000000 -D__PIO_CPP_SUPPORT__
INC = -Ibuild/platform/Core/$(CHIP) -Ibuild/platform/Peripheral/$(CHIP)/inc -Ibuild/platform/Peripheral/$(CHIP)/src -Ibuild/platform/Startup -Ibuild/platform/System/$(CHIP) -Ibuild/platform/Debug/$(CHIP)


LIBSRC = build/platform/Core/$(CHIP)/core_riscv.c build/platform/CPP_Support/cpp_support.c build/platform/Debug/$(CHIP)/debug.c $(wildcard build/platform/Peripheral/$(CHIP)/src/*.c) build/platform/Startup/startup_$(CHIP).S build/platform/System/$(CHIP)/system_$(CHIP).c
LIBOBJ_ = $(patsubst %.c,%.o,$(LIBSRC))
LIBOBJ = $(patsubst %.S,%.o,$(LIBOBJ_))

SRC = $(wildcard src/*.c)
OBJ = $(patsubst %.c,%.o,$(SRC))

build:
	mkdir build
	git clone --depth 1 https://github.com/Community-PIO-CH32V/framework-wch-noneos-sdk build/platform
	mkdir build/platform/build
	git clone --depth 1 --branch gcc12 https://github.com/Community-PIO-CH32V/toolchain-riscv-linux build/toolchain

%.o: %.S
	$(AS) $(ASFLAGS) $(DEFS) $(INC) -c -o $@ $<

%.o: %.c
	$(CC) -o $@ -c ${CFLAGS} $(DEFS) $(INC) $<

#.PHONY:print
#print:
#	$(info LIBOBJ is $(LIBOBJ))

build/platform/build/lib$(CHIP).a: $(LIBOBJ)
	$(AR) rc build/platform/build/lib$(CHIP).a $(LIBOBJ)
	$(RANLIB) build/platform/build/lib$(CHIP).a

build/firmware.elf: build build/platform/build/lib$(CHIP).a $(OBJ)
	$(CC) -o $@ -T build/platform/platformio/ldscripts/Link_CH32V00x.ld -Os -g -march=rv32ecxw -mabi=ilp32e -ffunction-sections -fdata-sections -Wl,-gc-sections --specs=nano.specs --specs=nosys.specs -nostartfiles -Wl,-Map="build/firmware.map" $(OBJ) -Lbuild/platform/build -Wl,--start-group -lm build/platform/build/lib$(CHIP).a -Wl,--end-group

all: build/firmware.elf

.PHONY: clean-obj clean

clean-obj:
	rm -f $(LIBOBJ) $(OBJ)

clean: clean-obj
	rm -rf build
