# Makefile for DOOM-ED
# Based on Xcode project configuration

# Compiler and flags
CC = gcc
PKG_CONFIG ?= pkg-config
LIBXML_CFLAGS := $(shell $(PKG_CONFIG) --cflags libxml-2.0)
CFLAGS = -Wall -std=gnu17 -I$(UI_DIR) $(LIBXML_CFLAGS) -MMD -MP
LDFLAGS = -lm
LIBS = -L$(UI_DIR)/build/lib -lscript -lcommctl -lcommdlg -luser -lkernel -lplatform

# Platform detection
UNAME_S := $(shell uname -s)

ifeq ($(UNAME_S),Darwin)
  # macOS specific flags
  CFLAGS += -DGL_SILENCE_DEPRECATION
  CFLAGS += -I/opt/homebrew/include -I/usr/local/include -I/usr/local/opt/cglm/include
  LDFLAGS += -Wl,-rpath,@loader_path/../../$(UI_DIR)/build/lib -L/opt/homebrew/lib -L/usr/local/lib
  LIBS += -framework OpenGL
else ifeq ($(UNAME_S),Linux)
  # Linux specific flags
  CFLAGS += -DGL_SILENCE_DEPRECATION -D__LINUX__ -DGL_GLEXT_PROTOTYPES=1 -fPIC
  LDFLAGS += -Wl,-rpath,'$$ORIGIN/../../$(UI_DIR)/build/lib' -L/usr/lib -L/usr/local/lib
  LIBS += -lGL -lcglm
endif

# Directories
MAPVIEW_DIR = mapview
EDITOR_DIR = editor
DOOM_DIR = doom
HEXEN_DIR = hexen
BUILD_DIR = build
TESTS_DIR = tests
UI_DIR = ui

# Source files
MAPVIEW_SRCS = $(MAPVIEW_DIR)/bsp.c \
               $(MAPVIEW_DIR)/collision.c \
               $(MAPVIEW_DIR)/floor.c \
               $(MAPVIEW_DIR)/gamefont.c \
               $(MAPVIEW_DIR)/input.c \
               $(MAPVIEW_DIR)/main.c \
               $(MAPVIEW_DIR)/renderer.c \
               $(MAPVIEW_DIR)/sky.c \
               $(MAPVIEW_DIR)/sprites.c \
               $(MAPVIEW_DIR)/texture.c \
               $(MAPVIEW_DIR)/things.c \
               $(MAPVIEW_DIR)/triangulate.c \
               $(MAPVIEW_DIR)/wad.c \
               $(MAPVIEW_DIR)/walls.c \
               $(MAPVIEW_DIR)/wi_stuff.c

EDITOR_SRCS = $(EDITOR_DIR)/editor_draw.c \
              $(EDITOR_DIR)/editor_input.c \
              $(EDITOR_DIR)/editor_sector.c \
              $(EDITOR_DIR)/radial_menu.c \
              $(EDITOR_DIR)/windows/game.c \
              $(EDITOR_DIR)/windows/inspector/insp_line.c \
              $(EDITOR_DIR)/windows/inspector/insp_sector.c \
              $(EDITOR_DIR)/windows/inspector/insp_thing.c \
              $(EDITOR_DIR)/windows/inspector/insp_vertex.c \
              $(EDITOR_DIR)/windows/perfcounter.c \
              $(EDITOR_DIR)/windows/project.c \
              $(EDITOR_DIR)/windows/statbar.c \
              $(EDITOR_DIR)/windows/texatlas.c \
              $(EDITOR_DIR)/windows/things.c \
              $(EDITOR_DIR)/windows/sprite.c

# DOOM files (only headers are used, .c files excluded per Xcode config)
# These are just listed for reference, not compiled
DOOM_HEADERS = $(DOOM_DIR)/d_englsh.h \
               $(DOOM_DIR)/d_think.h \
               $(DOOM_DIR)/info.h \
               $(DOOM_DIR)/m_fixed.h \
               $(DOOM_DIR)/p_mobj.h \
               $(DOOM_DIR)/sounds.h

# HEXEN files (all included per Xcode config)
HEXEN_SRCS = $(HEXEN_DIR)/actions.c \
             $(HEXEN_DIR)/hu_stuff.c \
             $(HEXEN_DIR)/info.c

# Object files
MAPVIEW_OBJS = $(MAPVIEW_SRCS:$(MAPVIEW_DIR)/%.c=$(BUILD_DIR)/mapview/%.o)
EDITOR_OBJS = $(EDITOR_SRCS:$(EDITOR_DIR)/%.c=$(BUILD_DIR)/editor/%.o)
HEXEN_OBJS = $(HEXEN_SRCS:$(HEXEN_DIR)/%.c=$(BUILD_DIR)/hexen/%.o)

# All object files for main executable
OBJS = $(MAPVIEW_OBJS) $(EDITOR_OBJS) $(HEXEN_OBJS)

# Orion locates its libraries and shared resources relative to bin/.
.PHONY: all clean test triangulate_test bbox_test bsp_test collision_test wad_test walls_test player_test liborion mapview

all: doom-ed
mapview: doom-ed

liborion:
	@if [ ! -f $(UI_DIR)/Makefile ]; then git submodule update --init --recursive $(UI_DIR); fi
	$(MAKE) -C $(UI_DIR) SHARE_DIR="$(abspath $(BUILD_DIR))/share" library share

$(OBJS): | liborion
-include $(OBJS:.o=.d)

doom-ed: $(OBJS) liborion
	@mkdir -p $(BUILD_DIR)/bin
	$(CC) $(OBJS) $(LIBS) $(LDFLAGS) -o $(BUILD_DIR)/bin/doom-ed
	ln -sf $(BUILD_DIR)/bin/doom-ed $@

# Object file rules
$(BUILD_DIR)/mapview/%.o: $(MAPVIEW_DIR)/%.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -I. -c $< -o $@

$(BUILD_DIR)/editor/%.o: $(EDITOR_DIR)/%.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -I. -c $< -o $@

$(BUILD_DIR)/editor/windows/%.o: $(EDITOR_DIR)/windows/%.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -I. -c $< -o $@

$(BUILD_DIR)/editor/windows/inspector/%.o: $(EDITOR_DIR)/windows/inspector/%.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -I. -c $< -o $@

$(BUILD_DIR)/hexen/%.o: $(HEXEN_DIR)/%.c
	@mkdir -p $(dir $@)
	$(CC) $(CFLAGS) -I. -c $< -o $@

# Test targets
test: triangulate_test bbox_test bsp_test collision_test wad_test walls_test player_test
	@echo "=== Running all tests ==="
	@./triangulate_test
	@./bbox_test
	@./bsp_test
	@./collision_test
	@./wad_test
	@./walls_test
	@./player_test

triangulate_test: $(TESTS_DIR)/triangulate_test.c $(MAPVIEW_DIR)/triangulate.c
	$(CC) -DTEST_MODE -o $@ $^ -I. -lm

bbox_test: $(TESTS_DIR)/bbox_test.c
	$(CC) -o $@ $< -I. -lm

bsp_test: $(TESTS_DIR)/bsp_test.c
	$(CC) -o $@ $< -I. -lm

collision_test: $(TESTS_DIR)/collision_test.c
	$(CC) -o $@ $< -I. -lm

wad_test: $(TESTS_DIR)/wad_test.c
	$(CC) -o $@ $< -I. -lm

walls_test: $(TESTS_DIR)/walls_test.c
	$(CC) -o $@ $< -I. -lm

player_test: $(TESTS_DIR)/player_test.c
	$(CC) -o $@ $< -I. -lm

# Clean
clean:
	rm -rf $(BUILD_DIR) 
	-rm -f triangulate_test bbox_test bsp_test collision_test wad_test walls_test player_test doom-ed
	-test -f mapview && rm -f mapview || true
	rm -f $(MAPVIEW_DIR)/*.o $(EDITOR_DIR)/*.o $(EDITOR_DIR)/windows/*.o $(EDITOR_DIR)/windows/inspector/*.o
	rm -f $(HEXEN_DIR)/*.o $(DOOM_DIR)/*.o
