// Tryb matrix: viewport x motyw x trasa -> zrzut ekranu + błędy konsoli/sieci.
import { mkdir } from 'node:fs/promises';
import path from 'node:path';
import { checkKeyboard } from './checks/keyboard.mjs';
import { installNetworkStubs, removeNetworkStubs } from './checks/network-stubs.mjs';
import { runChecksAfterScreenshot, runChecksBeforeScreenshot } from './checks/run-checks.mjs';
import { describeTarget, toLocator } from './locators.mjs';
import { maskText, maskUrl } from './mask.mjs';
import { ensureTheme, openPage, waitForReady } from './session.mjs';

function firstLine(error) {
  return String(error?.message ?? error).split('\n')[0].trim();
}

function stripTrailingSlash(pathname) {
  return pathname.length > 1 ? pathname.replace(/\/+$/, '') : pathname;
}

async function runStep(page, scenario, route, step) {
  const timeout = route.timeoutMs ?? 5000;
  switch (step.action) {
    case 'click':
      await toLocator(page, step.target).first().click({ timeout });
      break;
    case 'fill':
      await toLocator(page, step.target).first().fill(step.value, { timeout });
      break;
    case 'press':
      if (step.target) await toLocator(page, step.target).first().press(step.value, { timeout });
      else await page.keyboard.press(step.value);
      break;
    case 'wait':
      if (step.target) await toLocator(page, step.target).first().waitFor({ state: 'visible', timeout });
      else await page.waitForTimeout(step.ms);
      break;
  }
  await page.waitForTimeout(scenario.settleMs);
}

function describeStep(step, index) {
  const target = step.target ? ` ${describeTarget(step.target)}` : '';
  return `step ${index + 1} (${step.action}${target})`;
}

/** Atrapy sieci i emulacja ruchu są ustawieniami strony, więc po zrzucie (także nieudanym) wracają do stanu domyślnego. */
async function captureShot(options) {
  try {
    return await takeShot(options);
  } finally {
    if (options.route.network) await removeNetworkStubs(options.page).catch(() => {});
    if (options.route.motion) await options.page.emulateMedia({ reducedMotion: null }).catch(() => {});
  }
}

async function takeShot({ page, collector, scenario, outDir, route, viewport, theme }) {
  const startedAt = Date.now();
  const file = path.join(outDir, `${route.name}__${viewport.name}__${theme}.png`);
  const shot = {
    route: route.name,
    path: route.path,
    viewport: viewport.name,
    theme,
    ok: true,
    file,
    href: null,
    redirected: false,
    durationMs: 0,
    themeEvidence: null,
    consoleErrors: [],
    pageErrors: [],
    failedRequests: [],
    dialogs: [],
    warnings: [],
    checks: [],
  };
  let failure = null;
  let navigated = false;
  collector.drain(); // zdarzenia spóźnione z poprzedniej strony nie należą do tego zrzutu

  try {
    if (route.motion) await page.emulateMedia({ reducedMotion: 'reduce' });
    await page.goto(new URL(route.path, scenario.baseUrl).href, { waitUntil: 'domcontentloaded', timeout: 30000 });
    await waitForReady(page, scenario, route);
    navigated = true;
    shot.themeEvidence = await ensureTheme(page, scenario, theme, route, viewport.name);
    if (route.network) {
      // Atrapy dopiero po ustawieniu motywu, żeby jego przeładowanie nie zużyło `times`; potem strona ładuje się od nowa już z atrapami.
      await installNetworkStubs(page, route.network);
      await page.reload({ waitUntil: 'domcontentloaded' });
      await waitForReady(page, scenario, route);
    }
    for (const [index, step] of route.steps.entries()) {
      try {
        await runStep(page, scenario, route, step);
      } catch (error) {
        if (step.optional) {
          shot.warnings.push(`${describeStep(step, index)}: ${firstLine(error)}`);
        } else {
          throw new Error(`${describeStep(step, index)}: ${firstLine(error)}`);
        }
      }
    }
  } catch (error) {
    failure = firstLine(error); // zrzut stanu i tak powstaje jako dowód
  }

  // Sprawdzenia mają sens tylko na stanie, który powstał z udanej nawigacji i kroków.
  const stateReady = failure === null;
  if (stateReady) {
    try {
      shot.checks = await runChecksBeforeScreenshot({ page, scenario, route, viewport });
    } catch (error) {
      failure = `checks: ${firstLine(error)}`;
    }
  }

  try {
    shot.href = await page.evaluate(() => location.href);
  } catch {
    shot.href = page.url();
  }
  try {
    await page.screenshot({ path: file, fullPage: route.fullPage ?? false });
  } catch (error) {
    failure = failure ?? `screenshot: ${firstLine(error)}`;
  }

  // Sprawdzenia, które przewijają stronę (rozmiar celów) albo zmieniają fokus (klawiatura), idą po zrzucie.
  if (stateReady && failure === null) {
    try {
      shot.checks.push(...(await runChecksAfterScreenshot({ page, scenario, route, viewport })));
      if (route.keyboard) {
        const keyboard = await checkKeyboard(page, route.keyboard);
        shot.checks.push(keyboard.check);
        shot.warnings.push(...keyboard.warnings);
      }
    } catch (error) {
      failure = `checks: ${firstLine(error)}`;
    }
  }
  const failedChecks = shot.checks.filter((check) => !check.ok);
  if (failedChecks.length > 0 && failure === null) {
    const first = failedChecks[0];
    failure = `checks failed: ${failedChecks.length} (${first.kind} ${first.subject}: ${first.problems[0]})`;
  }

  // Przekierowanie ma sens tylko po udanej nawigacji; przy błędzie goto/waitForReady adres jest przypadkowy.
  if (navigated) {
    try {
      const expected = stripTrailingSlash(new URL(route.path, scenario.baseUrl).pathname);
      const actual = stripTrailingSlash(new URL(shot.href).pathname);
      shot.redirected = expected !== actual;
    } catch {
      shot.redirected = false;
    }
  }

  Object.assign(shot, collector.drain());
  // Do raportu i stdout trafiają tylko zamaskowane: adres i komunikaty mogą nieść dane osobowe (konsolę i sieć maskuje kolektor).
  shot.href = maskUrl(scenario, shot.href);
  shot.warnings = shot.warnings.map((text) => maskText(scenario, text));
  shot.checks = shot.checks.map((check) => ({
    ...check,
    subject: maskText(scenario, check.subject),
    problems: check.problems.map((problem) => maskText(scenario, problem)),
  }));
  if (failure) {
    shot.ok = false;
    shot.error = maskText(scenario, failure);
  }
  shot.durationMs = Date.now() - startedAt;
  return shot;
}

function formatLine(shot) {
  const seconds = (shot.durationMs / 1000).toFixed(1);
  const relative = path.relative(process.cwd(), shot.file);
  const file = relative.startsWith('..') || path.isAbsolute(relative) ? shot.file : relative;
  let line =
    `SHOT ${shot.ok ? 'ok  ' : 'FAIL'} ${shot.route} ${shot.viewport}/${shot.theme} ${seconds}s  ${file}` +
    `  console:${shot.consoleErrors.length} net:${shot.failedRequests.length}`;
  if (shot.pageErrors.length > 0) line += ` pageerr:${shot.pageErrors.length}`;
  if (shot.dialogs.length > 0) line += ` dialogs:${shot.dialogs.length}`;
  if (shot.warnings.length > 0) line += ` warn:${shot.warnings.length}`;
  if (shot.checks.length > 0) line += ` checks:${shot.checks.filter((check) => check.ok).length}/${shot.checks.length}`;
  if (shot.redirected) {
    let pathname = shot.href;
    try {
      pathname = new URL(shot.href).pathname;
    } catch {
      // zostaw surowy href
    }
    line += `  REDIRECT -> ${pathname}`;
  }
  if (!shot.ok) line += `  ${shot.error}`;
  return line;
}

// `sink` (opcjonalne): tablica, do której trafiają zrzuty na bieżąco — dzięki temu wynik częściowy
// przetrwa wyjątek lub przerwanie przez limit czasu. Domyślnie tworzona jest nowa tablica.
export async function runMatrix({ browser, scenario, storageStatePath, outDir, log, sink = [] }) {
  const shots = sink;
  await mkdir(outDir, { recursive: true });
  viewports: for (const viewport of scenario.viewports) {
    if (!browser.isConnected()) break;
    const { context, page, collector, persistSession } = await openPage(browser, scenario, { viewport, storageStatePath });
    try {
      for (const theme of scenario.themes) {
        for (const route of scenario.matrix) {
          if (!browser.isConnected()) break viewports; // przeglądarka zamknięta (np. limit czasu)
          const shot = await captureShot({ page, collector, scenario, outDir, route, viewport, theme });
          shots.push(shot);
          log(formatLine(shot));
        }
      }
    } finally {
      await persistSession().catch(() => {}); // refresh token rotuje — kolejny kontekst potrzebuje aktualnych ciasteczek
      await context.close().catch(() => {});
    }
  }
  return shots;
}
