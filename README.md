# Learning Champion

A football-themed Android learning game for children aged 7 to 12. See [the plan](docs/PLAN.md).

So far: name and age entry, a club with its own kit, maths, English and reasoning puzzle training (with levels), a timed mock test with a weekly cup, a PIN-locked parent area,
a coach tour, a weekly learning goal, a squad page,
a times tables speed test, matches,
coins, player signings, a four-division league, a trophy cabinet and menu music.
The penalty scene uses AI-painted art (four boys, picked at random, see
`tool/make_art.py`) and the rest is drawn in code. Music and sound effects were
generated with ElevenLabs. The font is Lilita One (SIL Open Font License).

## Build

    flutter test
    flutter build apk --release

To keep progress across updates, sign every release with the same key: put
`key.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`) in
`android/`. Neither file is committed.
