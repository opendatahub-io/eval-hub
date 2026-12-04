local test = import 'test.libsonnet';
local collectionId = test.value('collection_id');

test.mergeOptional(
  test.mergeOptional(
    {
      model: test.model(),
      name: 'test-evaluation-job-for-guidellm-benchmark',
    } + if collectionId == '' then {
      benchmarks: [
        // The pinned 3.6 adapter image (community-guidellm:v0.7.2) predates
        // eval-hub-contrib #354, so it ignores the benchmark id and would run
        // the sweep profile; send the profile, rate and workload explicitly.
        // GuideLLM budgets apply per benchmark stage, so a single request with
        // max_seconds: 10 can leave the stage with no measurement window and
        // abort the run with "Cannot compile GenerativeMetrics" (RHAI-15544).
        test.benchmark('throughput', 'guidellm', {
          profile: 'throughput',
          num_examples: 10,
          max_requests: 10,
          max_seconds: 30,
          rate: 1,
          data: 'prompt_tokens=16,output_tokens=8',
          warmup: 0,
          cooldown: 0,
          // The scenario asserts that the model endpoint is reachable, so skip
          // GuideLLM's own health probe: it runs once per worker process in
          // every stage and reports transient failures as
          // "worker process group startup failed".
          backend_kwargs: { validate_backend: false },
        }),
      ],
      tags: ['benchmark-providers', 'guidellm'],
    } else {},
    if collectionId != '' then test.collection() else null,
  ),
  test.experiment('my-test-experiment-guidellm'),
)
