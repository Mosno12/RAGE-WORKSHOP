# DECISIONS

- Port core stays Rust (larp-gpu/larp-hle/larp-shader); no language rewrite of the hot path.
- Never claim a perf win without an A/B measurement on the bench; logs over guesses.
