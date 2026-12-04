# -*- makefile -*-
#----------------------------------------------------------------------------
# WinAVR Makefile to be used in MME-Embedded Systems Course
# by R. Christen - OST in March 2024
# adopted from the original Makefile written by
# Eric B. Weddington, Jörg Wunsch, et al. / Released to the Public Domain
# see original source on https://gist.github.com/stlehmann/e1931223dc18f1d575c4
#----------------------------------------------------------------------------
# Folder concept:
#
# app/      : application or test program, usually containing main.c
# src/      : reusable implementation files which can be packed as a library
# includes/ : own public header files for app/ and src/
# ext_includes/ : external dependency headers consumed by this project
# ext_libs/     : external dependency libraries consumed by this project (*.a)
# dist/     : output packages produced by make pack_lib
# build/    : temporary object files
# bin/      : executable output files (*.elf, *.hex)
#----------------------------------------------------------------------------
# On command line:
#
# make all      : Show compiler version and build the complete software.
# make build    : Build the complete software from app/ and src/.
# make clean    : Clean generated build files and executable files.
# make compile  : Compile object files only, without linking.
# make compile_lib : Compile only reusable source files from src/.
# make flash    : Download the hex file to the device, using avrdude.
# make pack_lib LIBNAME=myHW VERSION=v01
#                : Create dist/libmyHW_v01/libs/libmyHW.a and copy public
#                  headers to dist/libmyHW_v01/includes.
#                  README.txt lists external dependencies, if present.
#                  If VERSION is omitted, VERSION=dev is used.
#
# To rebuild project do "make clean" then "make build".
#
# ==>> Please customize the avrdude settings below first!
#----------------------------------------------------------------------------
# Folder structure of the project to be used with this Makefile
#----------------------------------------------------------------------------
APPDIR = ./app
SRCDIR = ./src
BUILDDIR = ./build
APPBUILDDIR = $(BUILDDIR)/app
LIBBUILDDIR = $(BUILDDIR)/src
TARGETDIR = ./bin
INCLUDEDIR = ./includes
EXT_INCLUDEDIR = ./ext_includes
EXT_LIBDIR = ./ext_libs
DISTDIR = ./dist

#----------------------------------------------------------------------------
# Compiler Settings and Variables
#----------------------------------------------------------------------------
# MCU name
MCU = at90usb1287
# Main Oscillator Frequency
# This is only used to define F_OSC in all assembler and c-sources.
# It is recommended to define F_OSC in the source code by the developer.
# F_OSC = 1000000

# Optimization level, can be [0, 1, 2, 3, s].
# 0 = turn off optimization. s = optimize for size.
# (Note: 3 is not always the best optimization level. See avr-libc FAQ.)
OPT = s
# Compiler flag to set the C Standard level.
# c89   - "ANSI" C
# gnu89 - c89 plus GCC extensions
# c99   - ISO C99 standard
# gnu99 - c99 plus GCC extensions
CSTANDARD = gnu99
# Compiler flags.
CFLAGS = -mmcu=$(MCU)
CFLAGS += -O$(OPT)
CFLAGS += -Wall -Wstrict-prototypes
CFLAGS += $(addprefix -I,$(INCLUDEDIR))
CFLAGS += $(addprefix -I,$(EXT_INCLUDEDIR))
CFLAGS += -std=$(CSTANDARD)
# CFLAGS += -DF_OSC=$(F_OSC)

#----------------------------------------------------------------------------
# Build Settings and Variables
#----------------------------------------------------------------------------
# Main file name (without extension).
MAIN = main
TARGET = $(TARGETDIR)/$(MAIN)
FORMAT = ihex
MATH_LIB = -lm

# Application sources are used for local testing / final program.
APP_SRC = $(wildcard $(APPDIR)/*.c)
# Library sources are reusable implementation files.
LIB_SRC = $(wildcard $(SRCDIR)/*.c)

APP_OBJ = $(patsubst $(APPDIR)/%.c,$(APPBUILDDIR)/%.o,$(APP_SRC))
LIB_OBJ = $(patsubst $(SRCDIR)/%.c,$(LIBBUILDDIR)/%.o,$(LIB_SRC))
OBJ = $(APP_OBJ) $(LIB_OBJ)

# Own public headers are copied to the distribution package.
PUBLIC_HEADERS = $(wildcard $(INCLUDEDIR)/*.h)
# External dependency headers are copied as dependencies.
EXT_HEADERS = $(wildcard $(EXT_INCLUDEDIR)/*.h)

# External input libraries: every libXYZ.a in ./ext_libs is linked as -lXYZ.
EXT_LIB_ARCHIVES = $(wildcard $(EXT_LIBDIR)/*.a)
EXT_LIB_NAMES = $(patsubst lib%,%,$(basename $(notdir $(EXT_LIB_ARCHIVES))))
EXT_LIBS = $(addprefix -l,$(EXT_LIB_NAMES))

# Linker flags
LDFLAGS += $(addprefix -L,$(EXT_LIBDIR))
LDFLAGS += -Wl,--start-group
LDFLAGS += $(EXT_LIBS) $(MATH_LIB)
LDFLAGS += -Wl,--end-group

# Library packaging
VERSION ?= dev
LIBBASENAME = $(patsubst lib%,%,$(LIBNAME))
LIBARCHIVE = lib$(LIBBASENAME).a
LIBPACKAGE = lib$(LIBBASENAME)_$(VERSION)
DIST_PACKAGE = $(DISTDIR)/$(LIBPACKAGE)
DIST_LIBDIR = $(DIST_PACKAGE)/libs
DIST_INCLUDEDIR = $(DIST_PACKAGE)/includes
DIST_LIB = $(DIST_LIBDIR)/$(LIBARCHIVE)
DIST_README = $(DIST_PACKAGE)/README.txt

#----------------------------------------------------------------------------
# AVRdude Settings for programming
#----------------------------------------------------------------------------
AVRDUDE_PROGRAMMER = flip1
AVRDUDE_WRITE_FLASH = -U flash:w:$(TARGET).hex
# Uncomment the following if you do /not/ wish a verification to be
# performed after programming the device.
#AVRDUDE_NO_VERIFY = -V
AVRDUDE_FLAGS = -p $(MCU) -c$(AVRDUDE_PROGRAMMER) -e
# AVRDUDE_FLAGS += $(AVRDUDE_NO_VERIFY)

#----------------------------------------------------------------------------
# Define Messages
#----------------------------------------------------------------------------
MSG_ERRORS_NONE = Errors: none
MSG_BEGIN = -------- begin --------
MSG_END = --------- end ---------
MSG_FLASH = Creating load file for Flash:
MSG_LINKING = Linking:
MSG_COMPILING = Compiling:
MSG_CLEANING = Cleaning project:
MSG_PACK = Packing library:
MSG_COPY_HEADERS = Copy own public headers:
MSG_README = Create README:

#----------------------------------------------------------------------------
# Define Commands
#----------------------------------------------------------------------------
CC = avr-gcc
OBJCOPY = avr-objcopy
OBJDUMP = avr-objdump
PACKOBJ = avr-ar
SIZE = avr-size
NM = avr-nm
AVRDUDE = avrdude
REMOVE = rm -f
RMDIR = rm -rf
COPY = cp
MKDIR = mkdir -p

#----------------------------------------------------------------------------
# Default targets
#----------------------------------------------------------------------------
.PHONY: all build rebuild pack_lib compile compile_lib flash clean clean_dist \
        obj lib_obj elf hex archive copy_headers readme \
        burn clean_list directories \
        dist_package gccversion begin finished end test check_libname \
        check_libsrc

all: gccversion build

build: directories begin obj hex finished end

rebuild: clean build

compile: directories begin obj finished end

compile_lib: directories begin lib_obj finished end

pack_lib: check_libname check_libsrc directories dist_package begin lib_obj archive copy_headers readme finished end

flash: directories begin obj hex burn finished end

clean: begin clean_list finished end

clean_dist:
	$(RMDIR) $(DISTDIR)

#----------------------------------------------------------------------------
# Compile targets
#----------------------------------------------------------------------------
obj: $(OBJ)

lib_obj: $(LIB_OBJ)

# Compile application files from app/.
$(APPBUILDDIR)/%.o : $(APPDIR)/%.c
	@echo
	@echo $(MSG_COMPILING) $<
	@$(MKDIR) $(APPBUILDDIR)
	$(CC) -c $(CFLAGS) $< -o $@

# Compile reusable library files from src/.
$(LIBBUILDDIR)/%.o : $(SRCDIR)/%.c
	@echo
	@echo $(MSG_COMPILING) $<
	@$(MKDIR) $(LIBBUILDDIR)
	$(CC) -c $(CFLAGS) $< -o $@

#----------------------------------------------------------------------------
# Build targets
#----------------------------------------------------------------------------
elf: $(TARGET).elf
hex: $(TARGET).hex

# Link: create ELF output file from application objects, local library objects
# and input libraries from ./ext_libs. Libraries generated in ./dist are not
# linked back into this project.
.SECONDARY : $(TARGET).elf
.PRECIOUS : $(OBJ)
%.elf: $(OBJ)
	@echo
	@echo $(MSG_LINKING) $@
	$(CC) $(CFLAGS) $(OBJ) --output $@ $(LDFLAGS)

# Create final output files (.hex, .eep) from ELF output file.
%.hex: %.elf
	@echo
	@echo $(MSG_FLASH) $@
	$(OBJCOPY) -O $(FORMAT) -R .eeprom $< $@

#----------------------------------------------------------------------------
# Pack Library targets
#----------------------------------------------------------------------------
check_libname:
	$(if $(LIBNAME),@echo Packing $(LIBARCHIVE) with VERSION=$(VERSION),$(error LIBNAME is not set. Use: make pack_lib LIBNAME=myHW VERSION=v01))

check_libsrc:
	$(if $(LIB_SRC),@echo Library sources: $(LIB_SRC),$(error No library source files found in $(SRCDIR)))

dist_package:
	$(RMDIR) $(DIST_PACKAGE)
	@$(MKDIR) $(DIST_LIBDIR)
	@$(MKDIR) $(DIST_INCLUDEDIR)

archive: $(LIB_OBJ)
	@echo
	@echo $(MSG_PACK) $(DIST_LIB)
	$(PACKOBJ) -rcs $(DIST_LIB) $(LIB_OBJ)

copy_headers:
	@echo
	@echo $(MSG_COPY_HEADERS) $(DIST_INCLUDEDIR)
	$(if $(PUBLIC_HEADERS),$(COPY) $(PUBLIC_HEADERS) $(DIST_INCLUDEDIR),@echo No public header files found in $(INCLUDEDIR))

readme:
	@echo
	@echo $(MSG_README) $(DIST_README)
	@echo "Library package: $(LIBPACKAGE)" > $(DIST_README)
	@echo "" >> $(DIST_README)
	@echo "Contents:" >> $(DIST_README)
	@echo "- includes/ : public headers of this library" >> $(DIST_README)
	@echo "- libs/     : static library archive of this library" >> $(DIST_README)
	@echo "" >> $(DIST_README)
	@echo "Use in another AVR project:" >> $(DIST_README)
	@echo "1. Copy includes/* to the consuming project's ext_includes/ folder." >> $(DIST_README)
	@echo "2. Copy libs/* to the consuming project's ext_libs/ folder." >> $(DIST_README)
	@echo "3. Include the umbrella header in your C source, for example:" >> $(DIST_README)
	@echo "   #include \"ostboard.h\"" >> $(DIST_README)
	@echo "" >> $(DIST_README)
	@echo "External dependencies used while building this library:" >> $(DIST_README)
	@echo "" >> $(DIST_README)
	@echo "External headers required by this library:" >> $(DIST_README)
	$(if $(EXT_HEADERS),@for f in $(notdir $(EXT_HEADERS)); do echo "- $$f" >> $(DIST_README); done,@echo "- none" >> $(DIST_README))
	@echo "" >> $(DIST_README)
	@echo "External libraries required by this library:" >> $(DIST_README)
	$(if $(EXT_LIB_ARCHIVES),@for f in $(notdir $(EXT_LIB_ARCHIVES)); do echo "- $$f" >> $(DIST_README); done,@echo "- none" >> $(DIST_README))
	@echo "" >> $(DIST_README)
	@echo "Note: External dependencies are listed here but are not included in this package." >> $(DIST_README)

#----------------------------------------------------------------------------
# Program targets
#----------------------------------------------------------------------------
burn: $(TARGET).hex # $(TARGET).eep
	$(AVRDUDE) $(AVRDUDE_FLAGS) $(AVRDUDE_WRITE_FLASH) $(AVRDUDE_WRITE_EEPROM)

#----------------------------------------------------------------------------
# Clean targets
#----------------------------------------------------------------------------
clean_list :
	@echo $(MSG_CLEANING)
	$(RMDIR) $(BUILDDIR)
	$(REMOVE) $(TARGET).hex
	$(REMOVE) $(TARGET).elf

#----------------------------------------------------------------------------
# Auxiliary targets
#----------------------------------------------------------------------------
directories:
	@$(MKDIR) $(APPDIR)
	@$(MKDIR) $(SRCDIR)
	@$(MKDIR) $(TARGETDIR)
	@$(MKDIR) $(BUILDDIR)
	@$(MKDIR) $(APPBUILDDIR)
	@$(MKDIR) $(LIBBUILDDIR)
	@$(MKDIR) $(INCLUDEDIR)
	@$(MKDIR) $(EXT_INCLUDEDIR)
	@$(MKDIR) $(EXT_LIBDIR)

gccversion:
	@$(CC) --version

begin:
	@echo
	@echo $(MSG_BEGIN)

finished:
	@echo
	@echo $(MSG_ERRORS_NONE)

end:
	@echo $(MSG_END)
	@echo

test:
	@echo APP_SRC=$(APP_SRC)
	@echo LIB_SRC=$(LIB_SRC)
	@echo APP_OBJ=$(APP_OBJ)
	@echo LIB_OBJ=$(LIB_OBJ)
	@echo EXT_LIBS=$(EXT_LIBS)
	@echo DIST_PACKAGE=$(DIST_PACKAGE)
