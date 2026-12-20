// Hook Claude Code — automatyczna reguła ciśnienia (reguła 2 w ~/.claude/CLAUDE.md).
// Stan limitów bierze z limity-stan.mjs (plik ≤ 90 s albo endpoint /usage) i:
//  - UserPromptSubmit: dopisuje architektowi jedną linię ze stanem okna 5 h, tygodnia i poziomem;
//  - PreToolUse (Agent | Task | Workflow): na poziomie ŻÓŁTYM tylko ostrzega, na CZERWONYM blokuje start
//    subagenta Claude'a — chyba że prompt niesie znacznik [konieczny: powód].
// Od 2026-09-28 (decyzja użytkownika): mocnego wykonawcy nie blokujemy na zapas — tempo tygodnia i połowa
// okna tylko ostrzegają; blokada dopiero tuż przed limitem, a limit i tak wznawia autoContinueAtUsageLimit.
// Progi są tu jedynym źródłem prawdy — reguła 2 w CLAUDE.md je streszcza.
// Od 2026-11-01 UserPromptSubmit dopisuje drugą linię „[pule]” (Codex i Muse z pule.json, który odświeża
// w tle limity-pul.py — hook na Pythona nie czeka) oraz, w linii „[limity Claude]”, wskazówkę tempa
// tygodnia (wskazówka, nic nie blokuje).
// Od 2026-11-02 linia „[pule]” niesie też segment Gemini z gemini-konta.json.
import { readFileSync } from 'node:fs';
import { spawn } from 'node:child_process';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
import { currentState } from './limity-stan.mjs';
import { geminiSegment } from './limity-gemini.mjs';

const WEEK_S = 7 * 86400;
const NEAR_RESET_S = 20 * 60;
const WEEK_NEAR_RESET_S = 12 * 3600;

// Opus (i Workflow, którego agenci dziedziczą Opusa sesji) — najdroższy strumień w puli.
const OPUS_LINE = new Set(['wykonawca-opus', 'audytor-a11y', '__workflow__']);
// Haiku, tylko odczyt albo drobna mechanika — nigdy nie blokowane.
const CHEAP_LINE = new Set(['zwiadowca', 'mechanik', 'Explore', 'claude-code-guide', 'statusline-setup']);

// ŻÓŁTY — ostrzeżenie przy starcie subagenta, bez blokady.
const WARN_H5 = 50;
const WARN_D7 = 85;
const WARN_AHEAD = 20; // punkty procentowe tygodnia ponad tempo liniowe
// CZERWONY — blokada startu subagenta Claude'a (poza CHEAP_LINE).
const DENY_H5 = 95; // 85 → 95: decyzja właściciela 2026-11-04 (85 % zostawiało za dużo niewykorzystanego okna)
const DENY_D7 = 95;
// Znacznik [konieczny: …] przechodzi przez CZERWONY, chyba że tydzień jest praktycznie wyczerpany.
const OVERRIDE_MAX_D7 = 98;
const OVERRIDE_RE = /\[konieczny:\s*[^\]]{3,}\]/i;

function readStdin() {
  try {
    return JSON.parse(readFileSync(0, 'utf8'));
  } catch {
    return {};
  }
}

function norm(w, now) {
  if (!w || (w.resets_at && w.resets_at <= now)) return { pct: 0, resets_at: null };
  return { pct: w.used_percentage, resets_at: w.resets_at ?? null };
}

function hhmm(epochSeconds) {
  const d = new Date(epochSeconds * 1000);
  return `${String(d.getHours()).padStart(2, '0')}:${String(d.getMinutes()).padStart(2, '0')}`;
}

function ddmm(epochSeconds) {
  const d = new Date(epochSeconds * 1000);
  return `${String(d.getDate()).padStart(2, '0')}.${String(d.getMonth() + 1).padStart(2, '0')}`;
}

function inMinutes(epochSeconds, now) {
  const m = Math.max(0, Math.round((epochSeconds - now) / 60));
  return m >= 60 ? `${Math.floor(m / 60)} h ${m % 60} min` : `${m} min`;
}

function assess(raw, now) {
  const h5 = norm(raw.five_hour, now);
  const d7 = norm(raw.seven_day, now);
  const elapsed = d7.resets_at ? Math.min(100, Math.max(0, ((now - (d7.resets_at - WEEK_S)) / WEEK_S) * 100)) : null;
  const ahead = elapsed === null ? 0 : d7.pct - elapsed;
  const h5Near = Boolean(h5.resets_at && h5.resets_at - now <= NEAR_RESET_S);
  const d7Near = Boolean(d7.resets_at && d7.resets_at - now <= WEEK_NEAR_RESET_S);
  const deny = (!h5Near && h5.pct >= DENY_H5) || (!d7Near && d7.pct >= DENY_D7);
  const warn = deny || h5.pct >= WARN_H5 || d7.pct >= WARN_D7 || (!d7Near && ahead >= WARN_AHEAD);
  return { h5, hasH5: Boolean(raw.five_hour), d7, elapsed, ahead, deny, warn, weekExhausted: d7.pct >= OVERRIDE_MAX_D7 };
}

function describeH5(a, now) {
  // Zweryfikowane konto Ultra nie ma okna 5 h, więc endpoint nie podaje dla niego odczytu.
  if (!a.hasH5) return 'bez limitu';
  if (!a.h5.resets_at) return `${Math.round(a.h5.pct)} %`;
  return `${Math.round(a.h5.pct)} % (reset ${hhmm(a.h5.resets_at)}, za ${inMinutes(a.h5.resets_at, now)})`;
}

function describe(a, now) {
  const pace = a.elapsed === null ? '' : `, upłynęło ${Math.round(a.elapsed)} % tygodnia`;
  const d7 = a.d7.resets_at
    ? `${Math.round(a.d7.pct)} % (reset ${ddmm(a.d7.resets_at)} ${hhmm(a.d7.resets_at)}${pace})`
    : `${Math.round(a.d7.pct)} %`;
  return `okno 5 h: ${describeH5(a, now)} · tydzień: ${d7}`;
}

const LEVEL_RULE = {
  ZIELONY: 'podział z tabeli ról.',
  ŻÓŁTY:
    'bez blokad; Opus tylko na pliki z niezmiennikiem wysokiej stawki albo brief za trudny dla Sonneta, briefy tekstowe → Muse/Gemini/Codex (Gemini na tanich stopniach), Sonnet na Figmę (alternatywa: Codex albo Gemini 4 Neon) i kontekst sesji.',
  CZERWONY:
    'hook blokuje subagentów Claude’a poza zwiadowcą i mechanikiem; brief, który naprawdę wymaga Claude’a, przechodzi ze znacznikiem [konieczny: powód]; briefy tekstowe → Muse/Gemini/Codex, z Figmą → Sol high w porcjach ≤ 5 plików albo Gemini 4 Neon.',
};

function level(a) {
  if (a.deny) return 'CZERWONY';
  if (a.warn) return 'ŻÓŁTY';
  return 'ZIELONY';
}

// Wskazówka tempa: punkty procentowe tygodnia ponad tempo liniowe.
function paceHint(a) {
  if (a.ahead > 20) {
    return ` · tempo +${Math.round(a.ahead)} pp: na Opusie tylko projekt, pliki niezmiennika i odbiór.`;
  }
  if (a.ahead > 10) {
    return ` · tempo +${Math.round(a.ahead)} pp: fazy bez niezmiennika → koordynator fali (pilotaż), recenzje poza Wonderem, briefy bez Figmy poza Claude’em.`;
  }
  return '';
}

const PULE_STALE_S = 600;

function pulePath() {
  return process.env.LIMITY_PULE_PATH || join(process.env.USERPROFILE || '', '.claude', 'limity', 'pule.json');
}

// Odświeżenie pule.json w tle — hook nie czeka na proces.
function refreshPuleInBackground(force = false) {
  try {
    const args = [join(dirname(fileURLToPath(import.meta.url)), 'limity-pul.py')];
    if (!force) args.push('--if-older-than', String(PULE_STALE_S));
    if (process.env.LIMITY_PULE_PATH) args.push('--out', process.env.LIMITY_PULE_PATH);
    const child = spawn('python', args, { detached: true, stdio: 'ignore', windowsHide: true });
    child.on('error', () => {});
    child.unref();
  } catch {
    // brak Pythona albo spawn nie wyszedł — linia [pule] pokaże starszy odczyt
  }
}

function puleWindow(label, w, now, withDate) {
  if (!w || typeof w.usedPercent !== 'number') return `${label} brak`;
  const n = norm({ used_percentage: w.usedPercent, resets_at: w.resetsAt }, now);
  if (!n.resets_at) return `${label} ${Math.round(n.pct)} %`;
  const when = withDate ? `${ddmm(n.resets_at)} ${hhmm(n.resets_at)}` : hhmm(n.resets_at);
  return `${label} ${Math.round(n.pct)} % (reset ${when})`;
}

function codexPart(c, now) {
  if (!c || c.ok !== true) return `Codex: brak odczytu (${c?.error ?? 'brak danych'})`;
  const parts = [puleWindow('5 h', c.primary, now, false), puleWindow('tydzień', c.secondary, now, true)];
  const credits = c.resetCredits?.available;
  if (typeof credits === 'number' && credits > 0) parts.push(`darmowy pełny reset: ${credits}`);
  return `Codex: ${parts.join(', ')}`;
}

function leafFields(value, acc) {
  for (const [key, v] of Object.entries(value)) {
    if (acc.length >= 4) return;
    if (v !== null && typeof v === 'object' && !Array.isArray(v)) leafFields(v, acc);
    else acc.push(`${key}=${Array.isArray(v) ? JSON.stringify(v) : v}`);
  }
}

function musePart(m) {
  if (!m || m.ok !== true) return `Muse: brak odczytu (${m?.error ?? 'brak danych'})`;
  if (m.allowance === null || m.allowance === undefined) {
    return `Muse: brak danych od serwera (${m.reason ?? 'bez powodu'})`;
  }
  if (typeof m.allowance !== 'object') return `Muse: ${m.allowance}`;
  const fields = [];
  leafFields(m.allowance, fields);
  return `Muse: ${fields.join(', ') || 'pusty odczyt'}`;
}

// resetsAt w pule.json jest w sekundach epoch — te same jednostki co now i norm().
// Tylko reset, który minął PO odczycie — inaczej plik z resetsAt w przeszłości wymuszałby odczyt przy każdym prompcie.
function codexWindowExpired(c, now, updated) {
  return [c?.primary, c?.secondary].some((w) => typeof w?.resetsAt === 'number' && w.resetsAt <= now && w.resetsAt > updated);
}

function puleLine(now) {
  let data = null;
  try {
    data = JSON.parse(readFileSync(pulePath(), 'utf8'));
  } catch {
    data = null;
  }
  const updated = typeof data?.updatedAt === 'number' ? data.updatedAt : null;
  if (updated === null || now - updated > PULE_STALE_S) refreshPuleInBackground();
  else if (codexWindowExpired(data.codex, now, updated)) refreshPuleInBackground(true);
  const gem = geminiSegment(now);
  const suffix = gem ? ` · ${gem}` : '';
  if (updated === null) return `[pule] brak odczytu — odświeżam w tle${suffix}`;
  const ageMin = Math.max(0, Math.round((now - updated) / 60));
  const ageText = ageMin >= 60 ? `${Math.floor(ageMin / 60)} h ${ageMin % 60} min` : `${ageMin} min`;
  return `[pule] ${codexPart(data.codex, now)} · ${musePart(data.muse)} · odczyt sprzed ${ageText}${suffix}`;
}

function out(obj) {
  process.stdout.write(JSON.stringify(obj));
  process.exit(0);
}

const input = readStdin();
const now = Math.floor(Date.now() / 1000);
const event = input.hook_event_name;

if (event !== 'UserPromptSubmit' && event !== 'PreToolUse') out({});
if (input.agent_id && event === 'UserPromptSubmit') out({});

const tool = input.tool_name;
const agentType = tool === 'Workflow' ? '__workflow__' : input.tool_input?.subagent_type || 'general-purpose';
if (event === 'PreToolUse' && CHEAP_LINE.has(agentType)) out({});

const current = await currentState(now);

if (event === 'UserPromptSubmit') {
  const pule = puleLine(now);
  if (!current) {
    out({ hookSpecificOutput: { hookEventName: 'UserPromptSubmit', additionalContext: pule } });
  }
  if (!current.fresh) {
    out({
      hookSpecificOutput: {
        hookEventName: 'UserPromptSubmit',
        additionalContext: `[limity Claude] brak świeżego odczytu limitów (endpoint /usage nie odpowiada) — hook nie egzekwuje progów.\n${pule}`,
      },
    });
  }
  const a = assess(current.state, now);
  const lv = level(a);
  out({
    hookSpecificOutput: {
      hookEventName: 'UserPromptSubmit',
      additionalContext: `[limity Claude] ${describe(a, now)} · poziom ${lv}: ${LEVEL_RULE[lv]}${paceHint(a)}\n${pule}`,
    },
  });
}

if (!current?.fresh) out({});

const a = assess(current.state, now);
const isOpus = OPUS_LINE.has(agentType);
const label = agentType === '__workflow__' ? 'Workflow' : `subagent „${agentType}”`;
const prompt = String(input.tool_input?.prompt ?? input.tool_input?.script ?? '');
const override = OVERRIDE_RE.test(prompt);

if (a.deny && !(override && !a.weekExhausted)) {
  const where = isOpus
    ? 'Brief z plikami niosącymi niezmiennik wysokiej stawki albo za trudny dla Sonneta → Muse Wonder Full `max` (`-Access write`, skill external-workers) albo czeka na reset okna.'
    : 'Brief tekstowy → Muse, Gemini (Neon `medium`; mechanika i proste fakty: Helium `low`) albo krótki brief Codexa (`-Access write`, skill external-workers); brief z Figmą → Sol `high` w porcjach ≤ 5 plików albo Gemini 4 Neon (linki do makiet, zrzuty z Playwrighta) albo czeka na reset; brief z kontekstem sesji → czeka na reset.';
  const escape = a.weekExhausted
    ? 'Tydzień jest wyczerpany — znacznik [konieczny: …] nie działa.'
    : 'Jeśli ten brief naprawdę wymaga tego agenta, dodaj do promptu znacznik [konieczny: powód] i zamelduj to użytkownikowi.';
  out({
    hookSpecificOutput: {
      hookEventName: 'PreToolUse',
      permissionDecision: 'deny',
      permissionDecisionReason: `[limity Claude] ${label} zablokowany — ${describe(a, now)}. ${where} ${escape} Zmianę linii zamelduj jednym zdaniem (reguła 2).`,
    },
  });
}

if (a.warn) {
  const hint = override
    ? `przepuszczony znacznikiem [konieczny] mimo poziomu ${level(a)} — zamelduj to użytkownikowi.`
    : isOpus
      ? 'Opus tylko wtedy, gdy brief niesie niezmiennik wysokiej stawki albo jest za trudny dla Sonneta; inaczej Muse Wonder Full `max`.'
      : 'briefy tekstowe kieruj na Muse/Gemini/Codex (Gemini na tanich stopniach); Sonnet na Figmę (alternatywa: Codex albo Gemini 4 Neon) i kontekst sesji.';
  out({
    hookSpecificOutput: {
      hookEventName: 'PreToolUse',
      additionalContext: `[limity Claude] ${describe(a, now)} — ${label}: ${hint}`,
    },
  });
}

out({});
