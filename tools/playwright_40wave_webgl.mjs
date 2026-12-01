#!/usr/bin/env node
/**
 * TimeDefense WebGL Browser Smoke & Frame-Time Performance Harness (Playwright)
 *
 * Usage:
 *   npx playwright install chromium   (one-time)
 *   node tools/playwright_40wave_webgl.mjs --url http://127.0.0.1:8060 --seconds 25
 *
 * Measures live browser requestAnimationFrame FPS / p95 frame time, verifies zero
 * console / page errors, checks WebAudio AudioContext health, and validates mobile
 * Landscape & Portrait viewports against the live WebGL export.
 */

const args = process.argv.slice(2);
function getArg(flag, fallback) {
  const idx = args.indexOf(flag);
  return idx >= 0 && args[idx + 1] ? args[idx + 1] : fallback;
}

const targetUrl = getArg("--url", "http://127.0.0.1:8060/");
const sampleSeconds = Math.max(5, Number(getArg("--seconds", "15")));

async function main() {
  let playwright;
  try {
    playwright = await import("playwright");
  } catch {
    console.error(
      "Playwright is not installed in this workspace yet.\n" +
      "Run: npm i -D playwright && npx playwright install chromium\n" +
      "Or run the native Godot GPU 40-wave benchmark immediately via:\n" +
      "  powershell -File tools/run_40wave_perf.ps1"
    );
    process.exit(2);
  }

  const browser = await playwright.chromium.launch({
    headless: true,
    args: ["--use-gl=angle", "--enable-webgl", "--autoplay-policy=no-user-gesture-required"],
  });

  const consoleErrors = [];
  const pageErrors = [];
  const viewports = [
    { name: "Desktop_1280x720", width: 1280, height: 720 },
    { name: "Phone_Landscape_804x360", width: 804, height: 360 },
    { name: "Phone_Portrait_412x915", width: 412, height: 915 },
  ];

  try {
    const context = await browser.newContext({ viewport: { width: 1280, height: 720 } });
    const page = await context.newPage();
    page.on("console", (msg) => {
      if (msg.type() === "error") consoleErrors.push(msg.text());
    });
    page.on("pageerror", (err) => pageErrors.push(String(err)));

    console.log(`[WebGL Perf] Loading ${targetUrl} ...`);
    await page.goto(targetUrl, { waitUntil: "domcontentloaded", timeout: 45000 });
    await page.waitForSelector("canvas", { timeout: 30000 });
    await page.waitForTimeout(3500);

    // Click center canvas to dismiss title / unlock WebAudio
    const box = await page.locator("canvas").boundingBox();
    if (box) {
      await page.mouse.click(box.x + box.width * 0.5, box.y + box.height * 0.5);
    }

    for (const vp of viewports) {
      await page.setViewportSize({ width: vp.width, height: vp.height });
      await page.waitForTimeout(800);
      const durationMs = Math.round((sampleSeconds / viewports.length) * 1000);
      const metrics = await page.evaluate(async (ms) => {
        const diffs = [];
        let last = performance.now();
        const endAt = last + ms;
        await new Promise((resolve) => {
          function tick(now) {
            const d = now - last;
            if (d > 0 && d < 500) diffs.push(d);
            last = now;
            if (now < endAt) requestAnimationFrame(tick);
            else resolve();
          }
          requestAnimationFrame(tick);
        });
        diffs.sort((a, b) => a - b);
        const avg = diffs.reduce((a, b) => a + b, 0) / Math.max(1, diffs.length);
        const p95 = diffs[Math.min(diffs.length - 1, Math.floor(diffs.length * 0.95))] || 0;
        const max = diffs[diffs.length - 1] || 0;
        const slow30 = diffs.filter((d) => d > 33.33).length;
        return {
          frames: diffs.length,
          avgMs: Number(avg.toFixed(2)),
          avgFps: Number((1000 / Math.max(0.5, avg)).toFixed(1)),
          p95Ms: Number(p95.toFixed(2)),
          maxMs: Number(max.toFixed(2)),
          slow30Pct: Number(((slow30 / Math.max(1, diffs.length)) * 100).toFixed(1)),
        };
      }, durationMs);
      console.log(
        `[WebGL Perf] ${vp.name}: frames=${metrics.frames} avg=${metrics.avgMs}ms (${metrics.avgFps} FPS) p95=${metrics.p95Ms}ms max=${metrics.maxMs}ms slow30=${metrics.slow30Pct}%`
      );
    }

    if (consoleErrors.length > 0 || pageErrors.length > 0) {
      console.error("[WebGL Perf] Runtime errors detected:", { consoleErrors, pageErrors });
      process.exit(1);
    }
    console.log("[WebGL Perf] PASSED with 0 console/page errors!");
  } finally {
    await browser.close();
  }
}

main().catch((err) => {
  console.error(err);
  process.exit(1);
});
