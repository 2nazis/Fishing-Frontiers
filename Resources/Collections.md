# Collections and plugin candidates

| Collection | What to use it for |
| --- | --- |
| [Claude Skill Registry](https://majiayu000.github.io/claude-skill-registry/) | Discover source-linked skills and compare overlapping implementations |
| [Skills Library](https://sokolinski.com/skille/en) | Screen licences, format and risk signals, then inspect the repository |
| [UI Resources](https://ui-resources.com/) | Discover game UI references, textures and Studio tooling |
| [Skills.sh](https://skills.sh/) | Find cross-agent skill candidates |
| [VoltAgent Awesome Agent Skills](https://github.com/VoltAgent/awesome-agent-skills) | Compare focused workflows from publishers with traceable source |
| [OpenAI skills catalog](https://github.com/openai/skills) | Check Codex-specific packs and entry points |
| [Anthropic skills collection](https://github.com/anthropics/skills) | Compare progressive disclosure and script-backed examples |
| [Agent Skills specification](https://agentskills.io/specification) | Structure a small SKILL.md and load references on demand |
| [Obsidian Help](https://obsidian.md/help/) | Design the original project vault with links and focused notes |
| [Roblox Creator Hub packages](https://create.roblox.com/docs/projects/assets/packages) | Add versioned, reusable game assets within Roblox |

## Usage and design tools

- **Caveman** is available as a text skill in `Skills/caveman/`. Use it for concise replies when requested. The project already defaults to short factual output. [Upstream installation](https://github.com/JuliusBrussee/caveman/blob/main/INSTALL.md)
- **Caveman Compress** sends full file text to a configured model provider and can rewrite originals. For ordinary project handoffs, use the local lookup and summary workflow. [Upstream compression skill](https://github.com/JuliusBrussee/caveman/tree/main/skills/caveman-compress)
- **Figma** is available for design workflow tasks. Reuse components, styles and tokens when working in Figma.
- **RoImport**, **UI Plus**, and **Screenify** are Studio plugin candidates from [UI Resources](https://ui-resources.com/). Review a specific plugin when an actual Studio workflow needs it.

Discovery is per task. Record the primary source, pinned revision, licence, scripts, permissions or network behavior, and a representative test before enabling executable extensions. Use the smallest set that fills an actual gap.

See [additional skill collections](More-Skills.md) for FrankX, Wondermonger, Ponytail and Claude Skill Library Free. Run the local skill catalog before opening any of their full indexes.

See [tool repositories](Tool-Repositories.md) for the Claude SDK libraries, Toolkit catalog and optional Python Selenium reader.
