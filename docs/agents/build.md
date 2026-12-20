# Build System

- **Primary**: Xcode project (`mapview.xcodeproj`) for macOS development
- **Cross-platform**: Makefile supports both macOS and Linux
- **Platform**: Currently macOS-focused; cross-platform support is a goal
- **Dependencies**: SDL2, OpenGL, cglm (OpenGL Mathematics library)
- **Language**: C (not C++, despite what README may suggest)

## Dependencies and Libraries

- **SDL2**: Window management, input, and 2D graphics
- **OpenGL**: 3D rendering and texture management
- **cglm**: OpenGL Mathematics library for C
- **Standard C Library**: Math (`-lm`), standard I/O, memory management

### Installing Dependencies

**Linux (Ubuntu/Debian):**
```bash
sudo apt-get install build-essential libsdl2-dev libcglm-dev libgl1-mesa-dev pkg-config
```

**Note**: cglm is available in Ubuntu 18.04+. For older versions, install from source: https://github.com/recp/cglm

**macOS:**
```bash
brew install sdl2 cglm
```

**Note**: OpenGL is included with Xcode Command Line Tools on macOS.

## Tests

Use the [Makefile](../../Makefile) as the target list. `make test` covers
triangulation, bounding boxes, BSP, collision, WAD, walls and player behavior.
For a focused check use the relevant target and run its binary.

```sh
make triangulate_test && ./triangulate_test
make bsp_test && ./bsp_test
```

Use `make all` to build the editor and Orion libraries. Preserve valid build
products while iterating. Reserve `make clean` for stale outputs.
