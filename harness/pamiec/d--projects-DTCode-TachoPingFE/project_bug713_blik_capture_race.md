---
name: project_bug713_blik_capture_race
description: Bug
metadata: 
  node_type: memory
  type: project
  originSessionId: efff4535-25cf-41fd-b1e8-4834f74d2f37
---

Bug #713 (kontynuacja [[project_bug696_blik_panel_instrument]] → [[project_bug706_webhook_url_api]]) — „niedokończony fix #696". Autor zawęził ticket: **Defekt A (fallback gubił BLIK) był JUŻ naprawiony przez #696** (commit 7254894 — `Payments.PaymentMethod` Script00048 + `TryReconcileAsync` przekazuje `BlikAliasValue=payment.SessionId`); dowód z retestu (2 instrumenty oba typu Blik z `Reference=SessionId`) to potwierdza. Realny był tylko **Defekt B: wyścig**.

Root cause: webhook P24 i status-poll z FE (oraz job rekoncyliacji) mogą domykać tę samą płatność równolegle (BLIK potwierdza się ~1 s, FE pollinguje od razu). `MarkPaymentCompletedAsync` był bezwarunkowy i `TryCaptureInstrumentAsync` robił check-then-act bez locka → pod wyścigiem CAŁA `ApplySuccessfulPaymentAsync` leciała 2× (podwójny mail/audyt/faktura/zdarzenia) + 2 instrumenty. Dowód: preprod UserId 57.

Fix = **dwie atomowe bramki** (rozwiązanie z DB, nie unikalny indeks — świadomie, bo `(UserId,Reference)` grozi false-positive przy przyszłym „usuń kartę"/re-capture, a P24 zwraca ten sam refId):
1. **Bramka domknięcia** (commit be88cd9): `MarkPaymentCompletedAsync` → `WHERE PaymentId=@id AND PaymentStatusId IN (1,5)` (Pending/RequiresAction — 5 zostawione dla 3DS [[project_pbi699_card_3ds_renewal]]), zwraca `int`. Webhook gdy 0→`Duplicate`+return; `TryReconcileAsync` gdy 0→`return false`. To główny punkt serializacji — tylko zwycięzca robi skutki.
2. **Atomowy link instrumentu** (commit 242b85b, defense-in-depth): `LinkPaymentInstrumentAsync` → `...WHERE SubscriptionId=@sid AND PaymentInstrumentId IS NULL`, zwraca `int`; przegrany (0) usuwa swój instrument-sierotę przez nowe `PaymentInstrumentsRepository.DeleteAsync`. Guard `PaymentInstrumentId.HasValue` zostaje jako tani short-circuit.

Brak zmiany schematu → brak Script00NN, brak update DbDiagram. Repro SQL utworzony: `TachoPingBE/docs-claude/test-data/repro/repro_713_blik-fallback-duplicate.sql` (ticket się odwoływał, nie istniał). Weryfikacja: BE kompiluje (0 błędów); empiryczny dowód na lokalnej bazie (dane syntetyczne `__demo713*`, posprzątane do zera) — STARA logika=2 instrumenty / NOWA=1 Blik podpięty RecurringEnabled=1, oraz bramka domknięcia blokuje 2. próbę (ExternalPaymentId zostaje 'WIN1'). GOTCHA: lokalna dev DB NIE ma `PaymentStatusId=5` w `PaymentStatusesDictionary` (Script00050 nie wykonany lokalnie) → nie da się lokalnie wstawić płatności 3DS. Deploy BE ręczny (`workflow_dispatch` deploy-mikrus.yml), build z fixem = 132+. #714 Fix→Done, #713→Ready for tests (Piotr Tuński). Na main: BE 242b85b+be88cd9.
