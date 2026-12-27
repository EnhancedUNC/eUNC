<p align="center">
  <img src="https://raw.githubusercontent.com/EnhancedUNC/eUNC/main/assets/banner_notxt.png" alt="eUNC-Banner" width="600">
</p>

<p align="center">
  <br>
  <strong>Enhanced Unified Naming Conventions</strong>
  <br>
  <em>No spoof, just proof.</em>
</p>

<p align="center">
  <img src="https://img.shields.io/github/repo-size/EnhancedUNC/eUNC?style=flat-square&color=50C878&label=Repository%20Size">
  <img src="https://img.shields.io/github/languages/code-size/EnhancedUNC/eUNC?style=flat-square&color=50C878&label=Code%20Size">
  <img src="https://img.shields.io/github/license/EnhancedUNC/eUNC?style=flat-square&color=50C878">
  <img src="https://img.shields.io/github/last-commit/EnhancedUNC/eUNC?style=flat-square&color=50C878&label=Last%20Commit">
</p>

---

## About

**eUNC (Enhanced UNC)** is a lightweight and an open-source Roblox executor capability benchmark designed to test, verify, and report executor functionality. 

Rather than simply checking whether an API exists, eUNC aims to verify whether individual functions behave as expected through dedicated functional tests.

All results are displayed directly in the executor console, providing a straightforward overview of supported capabilities.

## Features

- Individual capability tests
- Functional API verification
- Console-based reporting
- Pass, fail, and unknown classifications
- Overall compatibility scoring
- Organized test categories
- Executor identification

*Features are planned and subject to change during development.*

## Compare

UNC, sUNC, eUNC, debUNC and Myriad side by side.

| Benchmark | Number of Checks | Strengths | Weak Points |
|---|---:|---|---|
| UNC | 83 | Original compatibility standard | Limited test coverage. |
| sUNC | 86 | Extended compatibility testing | Narrower check scope than newer forks. |
| __eUNC__ | 193 | Extensive behavioral testing, configurable tests | Low adoption and benchmark fatigue. |
| debUNC | 214 | Portable execution | Easily spoofed via public hooks |
| Myriad | 140 | Controlled game-environment accuracy | Limited to API compliance and sandbox vulnerabilities |

## Test Results

eUNC uses three primary result indicators:

| Indicator | Result | Description |
|:---:|---|---|
| ✅ | PASS | The test completed successfully. |
| ❌ | NOT PASSED | The test did not pass its verification. |
| ⏺️ | UNKNOWN | The result could not be determined. |

**Important:** A failed test does not necessarily mean an executor is broken. It simply means the test did not pass.

## Test Categories

Planned testing categories include:

- Cryptography
- Debug Library
- Closures
- Drawing API
- Filesystem
- Metatables
- Environment
- Instance Utilities
- Script Utilities
- HTTP Requests
- WebSockets
- Executor Identification

## Example Output

You can check out Executor's Results in [Results](https://github.com/EnhancedUNC/Results)

```text
   ________  ________   _______   _______ 
  /        \/    /   \//   /   \//       \
 /         /         //        //        /
/        _/        //         /       --/ 
\________/\_______//\__/_____/\________/

	Enhanced UNC Benchmark
	 No Spoof, just proof
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

✅ Function1
✅ Function2
✅ Function3
✅ Function4
✅ Function5
✅ Function6
✅ Function7
✅ Function8
❌ Function9
❌ Function10
❌ Function11
❌ Function12
❌ Function13
⏺️ Function14
⏺️ Function15
⏺️ Function16
⏺️ Function17
⏺️ Function18

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

💉 Executor: ExecutorName
⌛ Took: %TimeItTook%
📊 Passed: 8 | Failed: 5 | Unknown: 5
📄 Score: %Percentage%

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
```

*Example output only. Values are illustrative.*

## Try it out

use this script in this snippet:
### Default script: No UI
```lua
getgenv().eUNCDebug = {
    ["printindividualresults"] = true,
    ["printsubtests"] = true,
    ["printsubtestdetails"] = false,
    ["printtestdetails"] = false,
    ["delaybetweentests"] = 0,
    ["printtesttimetaken"] = false,
    ["savetodevice"] = false,
}

loadstring(game:HttpGet("https://raw.githubusercontent.com/EnhancedUNC/eUNC/main/src/main.lua"
))()
```
### New Script: With UI Configs
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/EnhancedUNC/eUNC/refs/heads/main/eUNCMain.lua"))()
```

## Star History

<a href="https://www.star-history.com/?repos=enhancedunc%2Feunc&type=date&legend=top-left">
 <picture>
   <source media="(prefers-color-scheme: dark)" srcset="https://api.star-history.com/chart?repos=enhancedunc/eunc&type=date&theme=dark&legend=top-left" />
   <source media="(prefers-color-scheme: light)" srcset="https://api.star-history.com/chart?repos=enhancedunc/eunc&type=date&legend=top-left" />
   <img alt="Star History Chart" src="https://api.star-history.com/chart?repos=enhancedunc/eunc&type=date&legend=top-left" />
 </picture>
</a>

## Development

eUNC is still in development. Please expect bugs and issues. Found a bug? Report it in our [Discord](https://discord.gg/w9kQk4GEcK)

## License

This project is licensed under the [GPL-3.0](LICENSE).

---

<p align="center">
  <strong>eUNC — No spoof, just proof.</strong>
  <br>
  <sub>Enhanced UNC Benchmark</sub>
</p>
