# Klecks – Allgemeinwissen spielend lernen

Native iOS-App (SwiftUI, iOS 17+, iPhone) für Geschichte, Geografie und Politik – mit dem Maskottchen **Klecks**, einem Tintenklecks, der mit jeder Lektion wächst.

## Eigenes Design: „Atlas & Tinte“

Die App sieht aus wie das Notizbuch eines Entdeckers und ist bewusst von bekannten Lern-Apps abgegrenzt:

- warmes Papier statt Weiß, Tintenblau als Hauptfarbe, Terrakotta/Petrol/Pflaume für die Fächer
- Überschriften in einer Serifenschrift (New York), Fließtext in SF Pro – keine runde Fettschrift
- flache Karten mit weichem Schatten und Pillen-Knöpfe statt 3D-Knöpfen mit dunkler Kante
- Themen-Atlas mit Kapitelkarten statt eines Zickzack-Pfads
- „Stempel“ als Rückmeldung, Fortschritt als Tintenlinie mit Tropfen
- eigene Begriffe: **Taler** (Währung), **Wissenspunkte**, **Laden**
- eigenes Maskottchen, eigenes Icon, im Code gezeichnete Grafiken und erzeugte Sounds – keine fremden Assets

Hinweis: Das ist keine Rechtsberatung. Spielmechaniken wie Serien oder Belohnungen sind allgemein üblich; geschützt sind vor allem Marken, Logos, Figuren und die konkrete Gestaltung. Vor dem Start lohnt sich ein kurzer Blick einer Markenanwältin auf Name und Icon.

## Bedienung

- Drei Reiter: **Lernen**, **Klecks**, **Profil**
- Pro Bildschirm höchstens ein hervorgehobener Knopf (Lernen: „Weiterlernen“, Thema: „… starten“, Lektion: „Prüfen“). Alles andere sind schlichte Listenzeilen.
- Bei Klecks ist nur die Aktion gefüllt, die er gerade am dringendsten braucht. Garderobe, Laden und Entwicklung liegen in einer kurzen Liste darunter.
- Alle Einstellungen stecken gebündelt in einem System-Formular unter Profil → Einstellungen.

## Inhalte

- **24 Themen** (je 8 pro Fach), jedes direkt wählbar – z. B. „Weltkriege“, „Asien“ oder „Föderalismus“
- **96 Lektionen**: pro Thema zwei Lernkarten-Lektionen, eine gemischte Übung und ein Thementest
- **386 Wissensfragen** und **82 Kartenaufgaben** mit kurzer Erklärung, **48 Lernkarten**
- 8 Fragetypen: Multiple Choice, Wahr/Falsch, Lückentext, Paare, Reihenfolge, Land antippen, Stadt antippen, markiertes Land erkennen

## Wiederholung nach dem Lernkartei-Prinzip

Jede Frage hat ein „Fach“ (0–5). Richtig beantwortet rückt sie auf und kommt erst nach 1, 3, 7, 16 bzw. 40 Tagen wieder. Falsch beantwortete Fragen fallen zurück und kommen in der nächsten Lektion zuerst. Lektionen werden aus fälligen, falschen und neuen Fragen zusammengestellt; jedes Thema zeigt, wie „sicher“ du es kannst.

## Truhen

- Holztruhe: alle Übungen eines Themas geschafft oder Tagesziel erreicht
- Silbertruhe: Thementest bestanden, Goldtruhe: Thementest fehlerfrei
- Öffnen wie bei bekannten Sammelspielen: Truhe fällt herab, antippen lässt sie immer stärker rütteln, der Deckel springt auf, Belohnungskarten drehen sich einzeln um (Taler, Futter, mit Glück ein Kostüm)

## Klecks

- 8 Entwicklungsstufen, 11 Upgrades durch Lektionen, Kostüme und Möbel aus dem Laden
- Bedürfnisse: Hunger, Laune, Energie, Sauberkeit
- Interaktionen: tippen (kitzeln), doppeltippen (Salto), gedrückt halten (knuddeln), wischen (streicheln), Augen folgen dem Finger, Futter per Drag & Drop, Baden mit dem Schwamm, „Erzählen“ (Klecks erzählt einen Fakt aus deinen gelernten Fragen), Blitzquiz, Garderobe
- **Schlaf:** Klecks schläft ein, wenn die Energie aufgebraucht ist, und wacht ausgeschlafen von allein auf. Optional gibt es Nachtruhe (Standard 22–7 Uhr). Du bekommst eine Mitteilung, wenn er einschläft und wenn er aufwacht.

## Haptik

Eigene Core-Haptics-Muster für richtig/falsch, Combos, Lektionsende, Entwicklung, Truhe (Rütteln, Knall, Karten), Taler, Füttern, Streicheln, Knuddeln, Baden, Einschlafen, Countdown, Lernkarten und Karten-Taps. Jeder Knopf gibt beim Drücken eine weiche Rückmeldung.

## In Xcode starten

1. Mac mit **Xcode 16 oder neuer**.
2. `Klecks.xcodeproj` öffnen.
3. Target **Klecks → Signing & Capabilities**: Team wählen, Bundle-ID ändern (`de.deinname.klecks`).
4. iPhone-Simulator wählen, ⌘R. Haptik nur auf einem echten iPhone testen.

Falls Xcode das Projekt nicht öffnen kann: `brew install xcodegen`, dann im Ordner `xcodegen` ausführen.

## In den App Store bringen

1. **Apple Developer Program** (99 € pro Jahr).
2. In **App Store Connect** eine neue App mit derselben Bundle-ID anlegen, Kategorie „Bildung“.
3. In Xcode „Any iOS Device (arm64)“ → **Product → Archive** → **Distribute App → App Store Connect**.
4. Screenshots (6,9"-iPhone), Beschreibung, Support-URL, **Datenschutzrichtlinie (URL)**, App-Datenschutz „Keine Daten erfasst“, Altersfreigabe.
5. Zur Prüfung einreichen. Vorher mit TestFlight testen.

## Projektaufbau

| Datei | Inhalt |
|---|---|
| `ContentGeschichte/-Geografie/-Politik.swift` | Alle Themen, Lernkarten, Fragen und Kartenaufgaben. Neue Fragen ans Ende von `advanced` anhängen. |
| `Library.swift` | Fächer und Suchfunktionen |
| `Models.swift` | Fragetypen, Themen, Lektionen, Truhen, Shop, Erfolge |
| `GameStore.swift` | Spielstand, Lernkartei, Truhen, Schlaf und Benachrichtigungen |
| `LearnView.swift` | Atlas, Themen-Detail |
| `LessonView.swift`, `QuestionViews.swift`, `MapQuestionViews.swift`, `LessonResultView.swift` | Lektionen |
| `ChestView.swift` | Truhen und Öffnungs-Animation |
| `PetView.swift`, `MascotFigure.swift`, `MascotRoom.swift`, `BlitzView.swift` | Klecks |
| `WorldMap.swift`, `world.json` | Kartendaten (Natural Earth, gemeinfrei) und interaktive Karte |
| `Theme.swift`, `Components.swift`, `Feedback.swift` | Design-System, Sound und Haptik |
