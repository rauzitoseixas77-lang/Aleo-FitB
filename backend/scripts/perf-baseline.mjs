const targetUrl = process.env.PERF_URL || 'http://127.0.0.1:3000/health';
const iterations = Number(process.env.PERF_REQUESTS || 50);
const p95BudgetMs = Number(process.env.PERF_P95_BUDGET_MS || 250);

async function run() {
  const samples = [];

  for (let i = 0; i < iterations; i += 1) {
    const start = performance.now();
    const response = await fetch(targetUrl);
    const end = performance.now();
    samples.push(end - start);

    if (!response.ok) {
      throw new Error(`Request failed with status ${response.status}`);
    }
  }

  const sorted = [...samples].sort((a, b) => a - b);
  const avg = samples.reduce((sum, value) => sum + value, 0) / samples.length;
  const p95Index = Math.max(0, Math.ceil(sorted.length * 0.95) - 1);
  const p95 = sorted[p95Index];

  console.log(`Perf baseline for ${targetUrl}`);
  console.log(`Requests: ${iterations}`);
  console.log(`Average: ${avg.toFixed(2)} ms`);
  console.log(`P95: ${p95.toFixed(2)} ms`);
  console.log(`Budget: ${p95BudgetMs.toFixed(2)} ms`);

  if (p95 > p95BudgetMs) {
    console.error(`P95 exceeded budget by ${(p95 - p95BudgetMs).toFixed(2)} ms`);
    process.exit(1);
  }
}

run().catch((error) => {
  console.error(error);
  process.exit(1);
});
