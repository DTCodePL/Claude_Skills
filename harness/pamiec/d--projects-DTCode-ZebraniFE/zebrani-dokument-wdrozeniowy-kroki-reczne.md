---
name: zebrani-dokument-wdrozeniowy-kroki-reczne
description: "Każdy ręczny krok w konsoli zewnętrznej (Cloudflare, Google, Apple, Facebook, Stripe, GitHub Environments, Mikrus) trafia do wdrozenie/konfiguracja-reczna.md w Dokumentacji Zebrani"
metadata:
  node_type: memory
  type: feedback
  originSessionId: cc8544d0-6c01-4a0a-9d06-702af3cbb2b7
  modified: 2026-11-12T08:51:08.000Z
---

Repo `Dokumentacja\Zebrani` ma (od Bugów #2951/#2954, 2026-11-12) kategorię `wdrozenie/` z dokumentem `wdrozenie/konfiguracja-reczna.md`: krok po kroku, co właściciel musi ręcznie wpisać w konsolach usług zewnętrznych (gdzie — adres/ścieżka menu, co wpisać, skąd wartość, jak sprawdzić, stan PRE/PROD; sekrety tylko z nazwy). Pierwsza sekcja: Cloudflare — sekret krawędzi `X-Zebrani-Edge` + GitHub `CLIENT_ADDRESS_EDGE_SECRET`. Resztę (Google, Apple, Facebook, Stripe…) właściciel uzupełni w osobnym zadaniu.

**Why:** właściciel chce, żeby przy wdrożeniu prod nic nie uciekło — ręczne kroki w konsolach rozpraszały się po bugach, workflowach i rozmowach.

**How to apply:** w planie każdego zadania, które wymaga ręcznej konfiguracji w usłudze zewnętrznej (nowy sekret, reguła, callback, klucz, domena), dodaj brief dokumentacji dopisujący kroki do tego pliku (stan PRE/PROD), a przy domknięciu aktualizuj stan dopiero po potwierdzeniu właściciela. Powiązane: [[dokumentacja-zrodlem-prawdy-nigdy-pomijana]], [[decyzje-blokujace-z-gory-w-planie]].
