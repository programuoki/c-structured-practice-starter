# [Žaidimo pavadinimas / Game name]

**Autorius / Author:** [vardas pavardė / your name]

**Taisyklės / Rules:** [3–5 sakiniai: kaip laimima, kaip pralaimima, kokios komandos. / 3–5 sentences: how you win, how you lose, which commands there are.]

---

> Viską virš šios linijos parašai tu (M1). Viskas žemiau yra praktikos aprašas: palik jį arba ištrink, kai M6 parašysi savo README.
>
> You write everything above this line (M1). Everything below is the practice brief: keep it, or delete it when you write your own README in M6.

# Struktūrinio programavimo praktika (C)

Sukurk savo ėjimais paremtą terminalo žaidimą C kalba: **Kartuvės, Minų laukas, 2048, Labirintas, Tekstinis nuotykis** arba **Jūrų mūšis**. Tik standartinė biblioteka: be curses, be grafikos. Dirbi individualiai, šešiais etapais, ir gale gini savo darbą.

## Kaip dirbti

- **Atsidaryk** projektą CLion (File → Open → šis aplankas). CMake profilis **Debug** (MinGW) jau paruoštas `CMakePresets.json`.
- **Paleisti:** Build, tada CLion terminale iš projekto šaknies: `.\build\debug\game.exe`. Žaidimas lygius skaito iš `levels\` (nuo M4), todėl paleidžiamas iš projekto šaknies. Jei leidi Run mygtuku: Run → Edit Configurations → Working directory = `$ProjectFileDir$`.
- **Testai:** CLion konfigūracija **All CTest** → Run, arba terminale `ctest --preset debug`. Tai CI patikrinimai (`checks/`) ir nuo M6 tavo testai (`tests/`).
- **Kompiliatorius griežtas:** C17, `-Wall -Wextra -Werror -pedantic -Wvla`. Įspėjimas yra klaida.
- **CI** (`.github/workflows/ci.yml`) po kiekvieno push ir kiekvienos žymės sukompiliuoja žaidimą Linux su AddressSanitizer + UndefinedBehaviorSanitizer ir paleidžia `ctest`. Kas nepavyko ir kodėl, rašo paleidimo **Summary** puslapis. Žalia varnelė prie žymės yra etapo atidavimo dalis.
- **Atiduoti etapą:** `git tag m1` ir `git push origin m1` (m2 … m6 – taip pat).
- **Nekeisk** `checks/`, `CMakePresets.json` ir `.github/`: juos naudoja CI.
- Etapai, skeletai ir užuominos svetainėje: programuoki.lt → Struktūrinio programavimo praktika (C).

## Vertinimas

| | % |
|---|---|
| Etapai M1–M6 | 50 |
| Kodo kokybė ir testai | 20 |
| Gynimas | 30 |

## Etapai

| Etapas | Tikslas | % |
|---|---|---|
| M1 | CMake projektas iš modulių (`game.h`/`game.c`, `main.c`) ir žaidimo ciklas | 5 |
| M2 | Žaidimo būsena struktūroje, funkcijos gauna rodyklę į ją | 8 |
| M3 | Ėjimai ir taisyklės su savo saugiu įvedimu (`fgets` + `strtol`) | 10 |
| M4 | Lygiai iš tekstinių failų su klaidų kodais: sugadintas ar dingęs failas žaidimo nenulaužia | 9 |
| M5 | Rezultatai dinaminiame masyve (`realloc`), išsaugomi faile; atmintis atlaisvinama visais keliais | 9 |
| M6 | `assert` testai per `ctest`; CI švarus su ASan/UBSan | 9 |
| Gynimas | Paaiškini ir pakeiti savo kodą | 30 |

---

# Structured Programming Practice (C)

Build your own turn-based terminal game in C: **Hangman, Minesweeper, 2048, Maze, Text adventure** or **Battleship**. The standard library only: no curses, no graphics. You work alone, in six milestones, and defend your work at the end.

## How to work

- **Open** the project in CLion (File → Open → this folder). The **Debug** CMake profile (MinGW) is ready in `CMakePresets.json`.
- **Run:** Build, then in CLion's terminal from the project root: `.\build\debug\game.exe`. The game reads its levels from `levels\` (from M4), so it runs from the project root. With the Run button: Run → Edit Configurations → Working directory = `$ProjectFileDir$`.
- **Tests:** the CLion configuration **All CTest** → Run, or in the terminal `ctest --preset debug`. These are the CI checks (`checks/`) and, from M6, your own tests (`tests/`).
- **The compiler is strict:** C17, `-Wall -Wextra -Werror -pedantic -Wvla`. A warning is an error.
- **CI** (`.github/workflows/ci.yml`) builds the game on Linux with AddressSanitizer + UndefinedBehaviorSanitizer after every push and every tag, and runs `ctest`. The run's **Summary** page says what failed and why. A green check on the tag is part of handing a milestone in.
- **Hand a milestone in:** `git tag m1` and `git push origin m1` (the same for m2 … m6).
- **Don't change** `checks/`, `CMakePresets.json` or `.github/`: CI uses them.
- Milestones, skeletons and hints are on the site: programuoki.lt → Structured Programming Practice (C).

## Grading

| | % |
|---|---|
| Milestones M1–M6 | 50 |
| Code quality and tests | 20 |
| Defence | 30 |

## Milestones

| Milestone | Goal | % |
|---|---|---|
| M1 | A CMake project split into modules (`game.h`/`game.c`, `main.c`) and the game loop | 5 |
| M2 | The game state in a struct; functions take a pointer to it | 8 |
| M3 | Moves and rules with your own safe input (`fgets` + `strtol`) | 10 |
| M4 | Levels from text files with error codes: a broken or missing file never crashes the game | 9 |
| M5 | Scores in a dynamic array (`realloc`) saved to a file; memory freed on every path | 9 |
| M6 | `assert` tests run by `ctest`; CI clean under ASan/UBSan | 9 |
| Defence | You explain and change your own code | 30 |
