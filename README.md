# Ernährungs-Tracker

Persönliche Tracking-App für Kalorien, Makros, Mikronährstoffe, Gewichtstrend und Energieverbrauch, als installierbare Web-App (PWA) über GitHub Pages.

- **Öffnen:** https://linusbykol-byte.github.io/ernaehrungs-tracker/
- **iPhone:** in Safari öffnen → Teilen → „Zum Home-Bildschirm“
- **Android:** in Chrome öffnen → Menü → „App installieren“

Neue Versionen werden beim Öffnen automatisch geladen. In diesem Repository liegen keine persönlichen Daten.

## Barcode scannen
- „Barcode“ im Plus-Menü, im Tagebuch oder unter Lebensmittel: Kamera auf den Strichcode halten (großes Erkennungsfeld, Autofokus, Licht wo das Gerät es kann; Code wird über Prüfziffer und doppelte Erkennung abgesichert), alternativ Foto vom Barcode oder Nummer eintippen.
- Schon gespeicherte Produkte (gleicher Barcode) werden sofort zum Eintragen ausgewählt.
- Neue Produkte: Nährwerte kommen von [Open Food Facts](https://world.openfoodfacts.org) (frei, von Nutzern gepflegt) und landen zum Prüfen im Lebensmittel-Formular. Nach dem Speichern ist der Barcode hinterlegt.

## Mikronährstoffe automatisch ergänzen
- Erfasst werden Vitamin D, A, C, E, K, B1, B2, B6, B12, Folat sowie Magnesium, Zink, Eisen, Calcium und Kalium.
- Fehlen bei einem Lebensmittel Mikros (auch einzelne), erkennt die App am Namen, was es ist (z. B. „Weidemilch“ → Milch), und rechnet mit typischen Werten pro 100 g. Getreide, Brot, Hülsenfrüchte und Kartoffeln werden über die Kalorien auf roh/gekocht angepasst.
- Läuft lokal ohne KI-Dienst und ohne Kosten. Im Lebensmittel-Formular lassen sich die Werte mit „Werte eintragen“ fest übernehmen.

## Rezepte
- Plus → „Rezept erstellen“ oder Profil → Lebensmittel → „+ Rezept“: Zutaten aus der Datenbank mit Mengen, optional Gewicht nach dem Kochen und Portionen.
- Wird als eigenes Lebensmittel gespeichert (Werte pro 100 g, Portion = Gesamtgewicht / Portionen) und im Tagebuch wie jedes Lebensmittel eingetragen.

## Daten und Abgleich zwischen Geräten
- Die App speichert alles zuerst lokal und funktioniert auch offline.
- Unter „Profil“ → „Konto & Abgleich“ meldest du dich per E-Mail-Link an (kein Passwort). Danach werden alle Daten mit **Supabase** (Projekt `ernaehrungs-tracker`, Region Frankfurt `eu-central-1`) abgeglichen, auch live zwischen offenen Geräten.
- **Passwort (empfohlen, v. a. iPhone):** Einmal per Anmeldelink anmelden, unter „Konto & Abgleich“ ein Passwort speichern. Danach auf jedem Gerät, auch in der App vom Home-Bildschirm, direkt mit E-Mail + Passwort anmelden. Ohne eigenen Mailversand schickt Supabase höchstens 2 Anmeldemails pro Stunde.
- Alternative ohne Passwort: in Safari „Anmeldung für die App kopieren“, in der Home-Bildschirm-App „Einfügen und anmelden“.
- Konflikte: der zuletzt geänderte Stand gewinnt. Gelöschtes wird als gelöscht markiert, damit es überall verschwindet.
- Tabellen: `foods`, `entries`, `templates`, `weights`, `settings`, jeweils `user_id`, `id`, `data` (JSON), `deleted`, `client_ts`, `updated_at`. Jeder Nutzer sieht nur seine eigenen Zeilen (Row Level Security). Schema: `supabase/migrations/001_init.sql`.
- Der Schlüssel in `index.html` ist der öffentliche „publishable key“, der in die App gehört. Geschützt sind die Daten durch die Anmeldung und RLS.

## Dateien
- `index.html`: die App
- `sw.js`: Service Worker (Offline-Betrieb, Updates; Datenbank-Anfragen werden nie zwischengespeichert)
- `supabase/migrations/`: Datenbank-Schema
- `manifest.webmanifest`, `icons/`: App-Name und Symbole
