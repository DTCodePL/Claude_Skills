---
name: project_owner_notifications_instant_reconcile
description: Natychmiastowa reconcyliacja dzwonka po akcji właściciela — OwnerNotificationsDirtyEvent + ReconcileAsync(@UserId)
metadata: 
  node_type: memory
  type: project
  originSessionId: 9304daf0-b398-4a4a-9249-f558615d45c5
---

Powiadomienia STANOWE w dzwonku ("po terminie odczytu" itp.) były rozwiązywane dopiero przez cykliczny
`NotificationReconcilerService` (domyślnie co 15 min) → po ręcznym odczycie właściciel przez chwilę widział
"odczytane tacho, a i tak ostrzeżenie". FE odświeżał od razu (`DashboardRefreshService.triggerRefresh()` →
`GET /notifications`), więc luka była po stronie BE.

**Rozwiązanie (BE):** handler mutujący stan właściciela publikuje `OwnerNotificationsDirtyEvent(CompanyGuid)`
→ `OwnerNotificationsDirtyProjector` (defensywny) uruchamia `IInAppNotificationReconciler.ReconcileAsync(userId, ct)`
SYNCHRONICZNIE w żądaniu (MediatR domyślnie ForeachAwaitPublisher = awaited przed odpowiedzią), więc kolejny
refetch FE widzi już poprawny stan. Cykliczny reconciler został siatką bezpieczeństwa (woła `ReconcileAsync(null)`).

`ReconcileAsync.sql` + `INotificationsRepository.ReconcileAsync` sparametryzowane opcjonalnym `@UserId`
(NULL = wszyscy = przebieg okresowy; podany = jeden właściciel). To JEDNO źródło prawdy — nie duplikuj desired-setu
per handler. DI: `InAppNotificationReconciler` łapie konwencja `I{ClassName}` (ConfigureRepositories), projektor łapie MediatR.

**Kiedy dodać publish:** każdy owner-mutation, który zmienia `Drivers/Cars.NextTachographReadAt` albo
`IsDriverCardReadConfirmed` (napędza typ-4 TACHO_READ_UNCONFIRMED). Objęte: ConfirmDriverCardRead, UndoCar/UndoDriver,
CloseDriverCardReadProcess. NIE dotyczy przypomnień (brak publish): CloseCarTachographReadProcess (czyści tylko
LastTachographReadByDriverId, nie termin) i ConfirmDriverCardFileTransferred (flaga pliku, nie confirmed). Odczyty
tacho (Confirm{Car,Driver}TachographRead) publikują własne `TachographReadConfirmedEvent` (resolve terminów + typ-5),
ale NIE podnoszą typu-4 od razu — ta zwłoka to znany, świadomie pominięty drobiazg.

Potencjalny follow-up tym samym wzorcem: Add/Delete driver/vehicle też zmienia desired-set i dziś czeka ≤15 min.

Zob. [[project_inapp_notification_center]], [[project_notification_system]], [[project_pbi712_reminder_thresholds_7_3_1]].
