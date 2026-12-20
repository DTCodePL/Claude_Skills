## BE · Executor Checks

**BE tests.** A sole BE executor in a wave runs `dotnet build` and `dotnet test --filter <the brief's test classes>`, and the full suite only when the brief's oracle requires it (for example repeated runs of a flaky test). With several BE executors in one wave, none of them runs `dotnet build` or `dotnet test`. The architect runs the full suite after each BE wave.
