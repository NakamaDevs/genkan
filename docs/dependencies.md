# Forked dependency

Genkan gets its components from a NakamaDevs fork, not from pub.dev.

| Item | Value |
| --- | --- |
| Package | `shadcn_jaspr` 0.4.3 |
| Fork | <https://github.com/NakamaDevs/shadcn_jaspr> |
| Upstream | <https://github.com/AurelVU/shadcn_jaspr> |
| Pinned commit | `255e7536a94f44f17e0197bf76b648e75bcca9dc` |
| License | MIT |
| Local clone | `~/Developer/nakamadevs/shadcn_jaspr` |

The pinned commit is the upstream release 0.4.3. On 2026-12-14 its `lib/`
folder was the same as the `lib/` folder of the pub.dev release 0.4.3. The
fork has no NakamaDevs change.

## Why a fork

The owner asked for it on 2026-12-14 (NAK-1444). The upstream had its last
commit on 2026-03-23. The fork keeps the source under NakamaDevs control. It
stays if the upstream repository goes away.

## Change the pin

1. Bring the change into the fork. Use a pull request in the fork, or get
   the upstream commits with `git fetch upstream`.
2. Read the diff from the old commit to the new commit.
3. Put the full new commit SHA in `ref` in `pubspec.yaml`. Do not use a
   branch name or a tag.
4. Run `mise exec -- dart pub get`, then `mise run verify`.
5. Update the table in this file.

`shadcnSources` in `lib/build.dart` names files of the package. Check these
names when the pin changes.

## Build when GitHub is not available

A computer that has built Genkan before has the commit in its pub cache. It
needs no network:

```sh
mise exec -- dart pub get --offline
```

A computer without that cache can use the local clone. Add this file as
`pubspec_overrides.yaml` in the repository root. Do not commit it.

```yaml
dependency_overrides:
  jaspr: 0.23.5
  shadcn_jaspr:
    path: ../shadcn_jaspr
```

Check that the clone is at the pinned commit first:

```sh
git -C ../shadcn_jaspr rev-parse HEAD
```

This file replaces the `dependency_overrides` of `pubspec.yaml`, so it
repeats the `jaspr` line. The other packages come from pub.dev. They need
the pub cache or the network. CI runs on GitHub, so CI stops if GitHub
stops.
