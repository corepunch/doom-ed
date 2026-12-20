# Coding Conventions

### Style Guidelines

- **Indentation**: Use 2 spaces for indentation (no tabs)
- **Naming**: Use snake_case for functions and variables
- **Headers**: Include header guards (existing code uses various patterns: `__FILENAME_H__`, `__FILENAME__`, or `FILENAME_H`)
  - Note: Double-underscore prefixes are reserved in C standard, but the codebase uses them
- **Comments**: Use meaningful comments for complex algorithms; avoid obvious comments
- **Constants**: Use `#define` for compile-time constants in SCREAMING_SNAKE_CASE

### Code Patterns

- **Memory Management**: Use `malloc`/`free` explicitly; check return values
- **Error Handling**: Return error codes or NULL on failure; document expected behavior
- **Fixed-Point Math**: DOOM engine uses fixed-point arithmetic for coordinates (16.16 fixed point)
- **Type Definitions**: Follow existing type naming (e.g., `map_data_t`, `editor_state_t`, `mapvertex_t`)

### Common Types

- `mapvertex_t`: Map vertex with x, y coordinates
- `mapsector_t`: Sector with floor/ceiling heights and textures
- `maplinedef_t`: Line definition connecting two vertices
- `mapsidedef_t`: Side definition with texture information
- `mapthing_t`: Thing (object/monster/item) placement
- `subsector_t`: BSP subsector
- `node_t`: BSP node

## Platform-Specific Considerations

- **macOS**: Primary platform; uses Xcode project; Makefile uses Homebrew paths for dependencies
- **Linux**: Supported via Makefile; uses pkg-config to locate dependencies
- **Windows**: Not currently supported; README.md mentions CMake but no CMakeLists.txt exists yet
- **Byte Order**: All WAD data is little-endian; handle conversions if needed on big-endian systems
- **Note**: Repository includes a bundled `libSDL2-2.0.0.dylib` (likely for Xcode project). The Makefile build system prefers system-installed SDL2 via pkg-config or Homebrew.

## Performance Considerations

- BSP traversal is O(log n) for visibility determination
- Triangulation is O(n²) worst case; optimize for large sectors if needed
- Texture caching important for rendering performance
- Frame tracking prevents duplicate sector rendering

## Documentation

- Keep `README.md` updated with user-facing changes
- Document algorithms in separate markdown files (e.g., `BSP_RENDERING.md`, `TRIANGULATION_IMPROVEMENTS.md`)
  - Existing algorithm docs: `BSP_RENDERING.md`, `TRIANGULATION_IMPROVEMENTS.md`, `PR_SUMMARY.md`
- Update `tests/TEST_README.md` when adding or modifying tests
- Add comments in code for complex algorithms or non-obvious logic
