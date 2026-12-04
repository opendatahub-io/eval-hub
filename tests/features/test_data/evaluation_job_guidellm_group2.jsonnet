local test = import 'test.libsonnet';
local collectionId = test.value('collection_id');

test.mergeOptional(
  test.mergeOptional(
    {
      model: test.model(),
      name: 'test-evaluation-job-for-guidellm-benchmark',
    } + if collectionId == '' then {
      benchmarks: [
        // quick_perf_test runs GuideLLM's sweep profile, which builds a fresh
        // worker group for every stage. The pinned 3.6 adapter image
        // (community-guidellm:v0.7.2) predates eval-hub-contrib #300/#354, so
        // send the profile, workflow size and workload explicitly and keep the
        // sweep at the minimum of two stages (RHAI-15544).
        test.benchmark('quick_perf_test', 'guidellm', {
          profile: 'sweep',
          num_examples: 10,
          max_requests: 10,
          max_seconds: 60,
          // For the sweep profile --rate is the sweep size and must be >= 2.
          rate: 2,
          data: 'prompt_tokens=16,output_tokens=8',
          warmup: 0,
          cooldown: 0,
          // See evaluation_job_guidellm.jsonnet: the scenario asserts endpoint
          // reachability itself, so GuideLLM's per-worker health probe is
          // redundant and only adds startup failure modes.
          backend_kwargs: { validate_backend: false },
        }),
      ],
      tags: ['benchmark-providers', 'guidellm'],
    } else {},
    if collectionId != '' then test.collection() else null,
  ),
  test.experiment('my-test-experiment-guidellm'),
)
