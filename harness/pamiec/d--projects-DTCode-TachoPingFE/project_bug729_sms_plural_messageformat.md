---
name: project_bug729_sms_plural_messageformat
description: Bug
metadata: 
  node_type: memory
  type: project
  originSessionId: 1e636d0d-6208-4bcc-a2f8-f727f4ab6ff4
---

Bug #729 (ADO TachoPing): SMS digest przypomnień nie odmieniał liczebnika („1 odczytow" zamiast „1 odczyt"). Dotyczyło też UK/RU. Subtask #731 „Fix" był wcześniej zamknięty ręcznym `ReadsWord` (reguła polska), ale stosował polską kategorię do UK/RU → błąd na krańcach (21, 22-24, 101).

**Fix (na życzenie usera: Jeffijoe.MessageFormat):** pakiet NuGet nazywa się teraz **`MessageFormat` 8.0.0** (autor Jeff Hansen, namespace `Jeffijoe.MessageFormat`), targetuje net10. Reguły mnogości CLDR ma **wbudowane** dla pl/en/uk/ru (nie trzeba własnych pluralizerów); `CardinalPluralizers` tylko do nadpisań.

- Nowy util: [LocalizedMessageFormatter.cs](d:\projects\DTCode\TachoPingBE\TachoPingBE\Notifications\LocalizedMessageFormatter.cs) — wątkowo-bezpieczna (lock) statyczna nakładka na `MessageFormatter`, mapuje `LanguageCode`→`CultureInfo.GetCultureInfo(...)`, woła `FormatMessage(pattern, args, culture)`. **Reużywalny do innych odmian.**
- `DigestContent.SmsAggregateHeaderFormat` zmieniony z `"{0} {1} ..."` na wzorzec ICU `"...{count, plural, one{# odczyt} few{# odczyty} many{# odczytów} other{# odczytu}}..."`; usunięte pola `SmsReadsOne/Few/Many` i metoda `ReadsWord`. `DigestContent` dostał init-property `Language`, ustawiany w `NotificationContentProvider.For` przez `with { Language = language }`.
- Kolejność w SMS: composer produkuje tekst z polskimi znakami → `SmsDigestTextBuilder.Transliterate` robi GSM-7 (ó→o), więc „odczytów"→„odczytow" (celowy brak ogonków, NIE bug).
- Runtime OK bo BE działa na pełnym ICU (Docker `aspnet:10.0` Debian, brak InvariantGlobalization; już używa `GetCultureInfo("pl-PL")` do kwot N2).

Zweryfikowane na żywo (throwaway console, posprzątany): pl 21→„odczytow"(many)/22→„odczyty"(few); uk/ru 21→forma „one", 22→„few", 101→„one" — dokładnie CLDR, czego ręczny `ReadsWord` nie umiał.

`SmsDaysLeftFormat` („za {N} dni") świadomie BEZ zmian — dla N≥2 polski zawsze „dni", a 1→„jutro"/0→„dziś" idą inną gałęzią. Email digest (`EmailDigestSender`) nie ma tego problemu.

Build BE zielony (0 błędów). ZACOMMITOWANE: commit `38492a9` na `main` (BE GitHub DTCodePL/TachoPingBE, push fbc839a..38492a9 → PreProd), 5 plików pathspec. DevOps: #729 New→**Ready for tests** + przypisany Piotr Tuński (komentarz z efektami), #731 Fix Done (stary ręczny fix, nieruszony), #732 Retest To Do (Piotr T.). Figma SMS frames (node 785:158) pokazują poprawne gramatycznie przykłady — fix logiki, bez zmiany layoutu.
