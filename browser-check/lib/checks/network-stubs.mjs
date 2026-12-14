// Atrapy sieci: wywołują w przeglądarce stany błędu, zawieszenia i opóźnienia.
// Dotyczą tylko żądań przeglądarki; żądań wykonanych przez serwer przy renderowaniu SSR nie przechwytują.

function routeHandler(stub) {
  if (stub.respond === 'abort') return (route) => route.abort('failed').catch(() => {});
  // Żądanie bez odpowiedzi zostaje zawieszone na zawsze.
  if (stub.respond === 'hang') return () => {};
  if (typeof stub.respond === 'number') return (route) => route.fulfill({ status: stub.respond, body: '' }).catch(() => {});
  return async (route) => {
    await new Promise((resolve) => setTimeout(resolve, stub.delayMs));
    await route.continue().catch(() => {});
  };
}

export async function installNetworkStubs(page, stubs) {
  for (const stub of stubs) {
    await page.route(stub.url, routeHandler(stub), { times: stub.times });
  }
}

/** Zdejmuje wszystkie atrapy strony; błędy trwających obsług są ignorowane. */
export async function removeNetworkStubs(page) {
  await page.unrouteAll({ behavior: 'ignoreErrors' });
}
