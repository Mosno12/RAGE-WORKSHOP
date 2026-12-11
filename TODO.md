# TODO (priority order)

1. [in progress] Collect 5 subagent reports (deleg_df6dacbc) and validate each claim against code before accepting patches.
2. [in progress] Release build of the port with current working tree; fix any compile errors.
3. A/B measure the bench before/after each accepted patch (same scene, same settings).
4. Commit checkpoints to git after each verified batch.
5. Reduce present latency / queue-behind stalls (compute waits 55-62 ms behind graphics in saturated scenes).
