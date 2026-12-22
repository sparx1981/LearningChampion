# Learning Champion

A football-themed Android learning game for children aged 7 to 12. See [the plan](docs/PLAN.md).

This first version has name and age entry, times tables training, a match and coins.

## Build

    flutter test
    flutter build apk --release

To keep progress across updates, sign every release with the same key: put
`key.properties` (`storeFile`, `storePassword`, `keyAlias`, `keyPassword`) in
`android/`. Neither file is committed.
