import { rm } from 'node:fs/promises';
import path from 'node:path';
import { uruchomCli } from './run-cli.mjs';

// Grupa testów dzieli przebiegi CLI. Katalogi wyników są potrzebne tylko do oglądania przy czerwieni,
// więc gdy wszystkie testy grupy przeszły, usuwamy je; w przeciwnym razie zostawiamy i wypisujemy ścieżki.
export function sledzeniePrzebiegu() {
  const katalogi = [];
  let zapisaneTesty = 0;
  let wszystkoPrzeszlo = true;

  return {
    async uruchom(scenariusz) {
      const wynik = await uruchomCli(scenariusz);
      katalogi.push(path.dirname(wynik.katalogWyniku));
      return wynik;
    },

    // Wywoływane z afterEach, po każdym teście grupy.
    zapiszWynikTestu(test) {
      zapisaneTesty += 1;
      if (!test.passed) wszystkoPrzeszlo = false;
    },

    // Wywoływane z after, po ostatnim teście grupy.
    async posprzataj() {
      if (zapisaneTesty > 0 && wszystkoPrzeszlo) {
        await Promise.all(katalogi.map((katalog) => rm(katalog, { recursive: true, force: true })));
      } else if (katalogi.length > 0) {
        console.log(`Katalogi wyników zostawione do obejrzenia:\n${katalogi.join('\n')}`);
      }
    },
  };
}
