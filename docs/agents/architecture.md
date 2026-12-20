# Key Components

- **Map Rendering**: BSP (Binary Space Partitioning) tree traversal for efficient sector rendering
- **Level Editor**: 2D and 3D real-time preview with vertex, line, sector, and thing editing modes
- **WAD File Support**: Reading and writing DOOM WAD files (PWAD/IWAD formats)
- **Rendering Engine**: OpenGL-based rendering with texture management
- **Geometry Processing**: Polygon triangulation and BSP tree traversal

## Project Structure

**Note**: The actual repository structure differs from what's described in README.md. The structure below reflects what currently exists. When adding new features, follow the existing structure rather than the README's aspirational layout.

```
/
├── mapview/              # Main editor source code
│   ├── *.c              # Implementation files
│   ├── *.h              # Header files
│   ├── windows/         # Window/UI subsystem code
│   │   └── inspector/   # Property inspector windows
│   └── editor/          # Editor-specific modules
├── tests/               # Test files
│   ├── *_test.c         # Test implementations
│   ├── TEST_README.md   # Test documentation
│   └── map_test.h       # Test helper headers
├── ui/                  # UI framework (common controls, window management)
│   ├── commctl/         # Common controls (button, checkbox, etc.)
│   ├── user/            # User interface primitives
│   ├── kernel/          # Event handling and initialization
│   └── examples/        # UI framework examples
├── doom/                # DOOM game engine headers and some source
├── hexen/               # Hexen game engine headers
├── gldoom/              # OpenGL DOOM headers
├── screenshots/         # Screenshot images
├── Makefile             # Cross-platform build system
└── mapview.xcodeproj/   # Xcode project files
```


## Important Implementation Details

### BSP Rendering

- The project uses BSP tree traversal for efficient rendering (see `bsp.c`)
- BSP data is loaded from WAD files and must be validated before use
- Automatic fallback to portal rendering if BSP data is unavailable
- Front-to-back traversal order for proper visibility determination
- See `BSP_RENDERING.md` for detailed algorithm documentation

### Polygon Triangulation

- Ear clipping algorithm for sector triangulation (see `triangulate.c`)
- Handles both convex and concave polygons
- Supports both clockwise and counter-clockwise winding orders
- Uses epsilon comparisons for floating-point robustness
- See `TRIANGULATION_IMPROVEMENTS.md` for implementation details

### WAD File Format

- WAD files contain lumps (data chunks) with 8-character names
- Map data consists of: THINGS, LINEDEFS, SIDEDEFS, VERTEXES, SEGS, SSECTORS, NODES, SECTORS, etc.
- All data is stored in little-endian format
- Fixed-point coordinates use FRACUNIT (65536) as the scale factor

### Editor State

- Editor maintains separate states for different edit modes (vertex, line, sector, thing)
- Undo/redo system tracks changes
- Real-time preview updates as geometry changes
- Selection system supports multi-select with modifier keys

## Common Tasks

### Adding a New Map Element

1. Update the appropriate array in `map_data_t`
2. Implement add/remove functions (e.g., `add_vertex`, `add_linedef`)
3. Update rendering code to display the new element
4. Add undo/redo support for the operation
5. Update serialization code for WAD file I/O

### Modifying Rendering

1. Check if change affects BSP traversal or portal rendering
2. Update appropriate rendering function (`bsp.c`, `floor.c`, `walls.c`, etc.)
3. Test with maps both with and without BSP data
4. Verify performance impact on large maps
5. Add visual tests if possible

### Adding Tests

1. Follow existing test patterns in `tests/*_test.c` files
2. Include edge cases and boundary conditions
3. Test both valid and invalid inputs
4. Verify expected output format
5. Update `tests/TEST_README.md` with new test documentation
