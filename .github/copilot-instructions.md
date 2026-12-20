# DOOM-ED

Maintain the classic DOOM, DOOM II, Heretic and related WAD read/write
contracts. Keep the editor in C, follow existing Orion UI conventions and
account for large maps. Document engine quirks where they affect the code.

## Work by scope

- For code changes, add coverage for new behavior. Run `make test` and
  `make all` before committing. Reuse passing results for unchanged inputs.
- For documentation, check affected references and the scoped diff.
- Use only the applicable sections of the [build and test guide](../docs/agents/build.md),
  [coding conventions](../docs/agents/code.md) or
  [component and architecture guide](../docs/agents/architecture.md).
