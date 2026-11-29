# Tool repositories

| Source | Project use |
| --- | --- |
| [gmr/claude-llm-tools](https://github.com/gmr/claude-llm-tools) | Reference for typed Python functions, tool schema and dispatch. The upstream examples are designed for projects that use Anthropic's API. |
| [vatsalsaglani/claudetools](https://github.com/vatsalsaglani/claudetools) | Reference for a Python application that specifically needs Claude function calls. |
| [Claude Code Toolkit](https://github.com/rohitg00/awesome-claude-code-toolkit) | Search its local catalog entries for skill discovery. Use the Fishing Frontiers Python, testing and continuous-learning guides for current project work. |

The existing Python CLIs are the default for repeat work. The provider-specific libraries are documented references. The project scripts can run without model API credentials or provider requests.

## Rendered page lookup

When a referenced public page requires JavaScript, run `python Tools/web_excerpt.py --doctor`. The optional reader uses local Selenium, Firefox and GeckoDriver. Once the environment reports all three available, try `python Tools/web_excerpt.py https://github.com/dietrichgebert/ponytail --selector main --limit 6`. Pass explicit executable paths with `--geckodriver` and `--firefox` if they are outside the usual locations. For static repository files use the repository connector or published file API. Use the catalog for offline lookups.

[Selenium Firefox documentation](https://www.selenium.dev/documentation/webdriver/browsers/firefox/)
