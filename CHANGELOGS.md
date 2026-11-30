# Version 1.3.7
## Fixed
+ Fixed the results module integration that prevented the main entry point from accessing the required reporting functions.
+ Restored printBanner(), printTest(), and printReport() in src/results.lua.
+ Added safe handling for missing report fields and unrecognised test statuses.
+ Preserved printExecutor() for compatibility.
## Added
+ Added benchmark banner and structured test result output.
+ Added category-wise score reporting.
+ Added aggregate subtest statistics to the final report.

# Version 1.3.6
## I forgot also

# Version 1.3.5
## I forgot

# Version 1.3.4
## Added
+ Added trampoline_call behavioral test.
+ Added trampoline_call to executor capability detection.
## Improved
+ Optimized test module loading with concurrent downloads.
+ Improved module loading performance and startup time.
+ Separated download and compilation timing for clearer performance reporting.
## Fixes
+ Improved handling of unavailable or unsupported executor APIs.
+ Improved trampoline callback verification, including argument forwarding and return values.

# Version 1.3.3-part-2
## Improved
+ Removed the JSON encoding requirement for saving reports.
+ Improved report readability.
+ Preserved the existing savetodevice configuration option.
+ Made saved reports respect individual result and subtest display settings.
+ Reworked savetodevice to generate a readable .txt report instead of a JSON file.
+ Changed the output filename to eUNC-results.txt.
+ Saved reports now follow the same layout as the eUNC console output.
+ Included test results, status emojis, executor information, execution time, and benchmark score.
+ Included subtest results and details when enabled in the configuration.

# Version 1.3.3
## Improved
+ Improved global environment resolution across getgenv() and _G.
+ Improved executor capability detection with additional global fallbacks.
+ Improved callable detection for functions and callable objects.
+ Improved utility module initialization before test execution.
## Fixes
+ Fixed missing eUNCUtil initialization when loading test modules.
+ Fixed cases where available functions could go undetected due to environment lookup limitations.
+ Improved handling of test module loading failures.
+ Improved error reporting for modules that fail to load.
+ Improved diagnostics for tests returning unexpected results.

# Version 1.3.2
## Changes
+ Detailed function subtests.
+ SKIPPED result status.
+ New debug configuration options.
+ Subtest execution timing.
## Improved
+ Parent status calculation.
+ JSON report details and statistics.
+ Result sorting and formatting.
+ Category score calculation.
+ Backward compatibility with Boolean-based tests.

# Version 1.3.1
## Fixes
+ Fixed Emojis not showing in Console
+ Fixed Banner not lining up

# Version 1.3.0
## Changes
+ Added 193 benchmark tests across 12 categories.
+ Added SHA-256 known-answer verification.
+ Added filesystem read/write round-trip verification.
+ Added executor identification.
+ Added PASS, NOT PASSED, and UNKNOWN result classifications.
+ Added per-test execution timing.
+ Added category scoring.
+ Added overall benchmark scoring.
+ Added stable eID identifiers.
+ Added optional JSON result export.
+ Added configurable test delays.
+ Added checkpoint debugging.
+ Added error isolation between tests.
+ Added result formatting and terminal output.
+ Added shared test utilities.
+ Added test manifest registration.
+ Added test execution runner.
+ Added executor detection module.
+ Added result reporting module.
+ Added main benchmark entry point.
+ Added test execution duration reporting.
+ Added savetodevice debug option.
+ Added alphabetical test registration.
+ Updated README documentation.
+ Updated .gitignore.
## Fixes
+ Fixed shared utility loading.
+ Fixed test module registration.
+ Fixed result classification.
+ Fixed category score calculation.
+ Fixed test execution errors being isolated.
+ Fixed test names displaying directory prefixes.
+ Fixed test names displaying .lua extensions.
+ Fixed terminal result formatting.
+ Fixed missing core module references.
## Removed
- Removed placeholder-only test implementations.
- Removed fake success reporting from the identified placeholder modules.
