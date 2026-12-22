# Learning Champion: build plan (draft for discussion)

A football team manager game for Android phones and tablets. Learning earns coins and improves your squad. Built first for one Year 4 child, preparing for the times tables check (June 2027) and the Kent Test (expected September 2028).

## 1. How the game works

First start: enter a first name and choose an age group (7 to 12). The age group sets the questions.

The daily loop, about 10 to 15 minutes:

1. **Training** (times tables): quick-fire drills that raise your players' fitness.
2. **Scouting** (11+ skills): puzzle and English questions that unlock new players to sign.
3. **Match day:** a short match where right answers create chances and goals.
4. **Full time:** coins, a league table update and one thing to practise next time.

## 2. What keeps them coming back

- Sign players with coins and build a squad.
- Climb from a Sunday league to a champions cup, one division at a time.
- Unlock kits, stadium upgrades, trophies and a manager level.
- A "training week" streak that counts days played in the week. Missing a day does not wipe progress.
- No adverts, no purchases, no random prize packs.

## 3. What they learn

| Area | Content | Football example |
|---|---|---|
| Times tables | Up to 12 x 12, with a 6 second timer as in the real check | 7 rows of 8 fans: how many fans? |
| Maths | Arithmetic, fractions, word problems, time, money, data | Read a league table and find the goal difference |
| English | Comprehension, spelling, grammar, vocabulary | Read a short match report and answer questions |
| Verbal reasoning | Word codes, synonyms, letter sequences | Crack the manager's secret team code |
| Non-verbal reasoning | Shapes, patterns, rotations | Complete the pattern on a set of kit designs |

The exact reasoning content of the Kent Test is still to be confirmed.

## 4. How it helps them pass

- **Starting check:** a short, friendly set of questions finds strengths and gaps.
- **Adaptive practice:** questions get harder or easier to match them.
- **Repeat what was missed:** wrong answers come back a few days later.
- **Every mistake is explained** in one or two simple sentences.
- **Exam mode:** timed mock papers, styled as cup finals, introduced closer to the exam.

## 5. Parent area (behind a PIN)

- Time played, and accuracy by topic.
- Weakest topics and most-missed times tables.
- Daily time limit.

## 6. Easy to use

- Large buttons, one question per screen, very little text on menus.
- Read-aloud button for instructions (not for reading tests).
- Layouts for both phone and tablet.
- Works fully offline. Name and progress stay on the device.

## 7. Questions and footballers

- Claude drafts a question bank stored in the app. Maths answers are checked by code. A parent spot-checks before the child sees new sets.
- Real player and club names, with original cartoon art. No photos, badges or official kits.
- Scores and stats in questions are made up ("Suppose Saka scores 3..."), so they do not go out of date.
- Before any public release, the use of real names needs a rights check.

## 8. Technology (proposed)

Flutter: one codebase for phone and tablet, installed directly on your devices. No server or account needed.

## 9. Build stages

| Stage | What you get | How we know it works |
|---|---|---|
| 1. First playable | Name and age entry, times tables training, one match, coins | They finish a session without help and ask to play again |
| 2. Team manager | Signing players, squad, league, rewards | They play on 3 or more days in a week |
| 3. 11+ practice | Maths, English and reasoning sets, explanations, parent area | Weak topics show up and improve |
| 4. Exam prep | Mock papers, adaptive difficulty tuning | Mock scores rise over several weeks |
| 5. More ages | Content for 7, 8, 10, 11 and 12 | Only if you want to share it |

Ages 7 to 12 appear from the start, but only age 9 has full content until stage 5. No app can guarantee a pass, so we measure progress as we go.

Progress: maths, English and reasoning puzzles are built (stage 3), with a weekly goal of 4 days. A timed mock test is built too (30 questions, 20 minutes, weekly cup). A PIN-locked parent area shows mock scores, topics, tricky tables, days played and recent mistakes, and can set a focus topic. Paper folding and cube nets are covered too.

## 10. Still to confirm

1. Kent Test content, especially whether it includes non-verbal reasoning. Check Kent County Council's own materials before stage 3.
2. Favourite club and players.
