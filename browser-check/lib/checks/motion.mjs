// Sprawdzenie ograniczenia ruchu: przy `prefers-reduced-motion: reduce` nie powinny trwać długie animacje.
import { inPage } from './in-page.mjs';
import { makeCheck } from './result.mjs';

function findLongAnimations(helpers) {
  const MAX_DURATION_MS = 200;
  const problems = [];
  for (const animation of document.getAnimations()) {
    if (animation.playState !== 'running' || !animation.effect) continue;
    // Animacja bez końca ma activeDuration równe Infinity, więc też przekracza próg.
    if (animation.effect.getComputedTiming().activeDuration <= MAX_DURATION_MS) continue;
    const owner = animation.effect.target ? helpers.describeElement(animation.effect.target) : 'element spoza dokumentu';
    problems.push(`${owner}: ${animation.animationName ?? animation.transitionProperty ?? 'animacja'}`);
  }
  return problems;
}

export async function checkMotion(page) {
  const problems = await page.evaluate(inPage(findLongAnimations));
  return makeCheck('motion', 'prefers-reduced-motion: reduce', problems);
}
