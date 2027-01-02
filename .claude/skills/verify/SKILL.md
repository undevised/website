---
name: verify
description: Build the site with the production Hugo version, check links and markup, and screenshot changed pages. Use before committing any change to layouts, styles, static files or hugo.toml, and when asked to check the site or show how it looks.
---

# Verify the site

Run everything from the repository root.

## 1. Set up

Skip whatever is already in place.

- `content/` must not be empty. If it is, load the submodule as described in `AGENTS.md`.
- `hugo version` must report a 0.155 release. If not, install the one production uses. On Linux:

  ```sh
  v=0.155.2; arch=$(uname -m | sed 's/x86_64/amd64/; s/aarch64/arm64/')
  curl -fsSL "https://github.com/gohugoio/hugo/releases/download/v$v/hugo_${v}_linux-$arch.tar.gz" | tar xz -C /usr/local/bin hugo
  ```

- Delete `resources/` if it was written by another Hugo version. A stale cache silently drops EXIF details from photo pages.

## 2. Build

```sh
out=$(mktemp -d)
hugo --panicOnWarning --noBuildLock --destination "$out"
```

The first build resizes every photo and takes a minute or more, so allow a long timeout. Later builds take about a second.

## 3. Check the output

```sh
.claude/skills/verify/check-links.sh "$out"
```

Then look in `$out` for the markup the change should produce, on every kind of page it affects. Hugo renders missing values as nothing, so a broken template usually still builds. For photo pages, check one with a full set of EXIF details and one showing "Manual" for the aperture.

## 4. Look at it

For any visual change, run `hugo server` in the background and screenshot the affected pages at phone width (390px) and desktop width (1280px). Check them yourself and fix what looks wrong.

Send the user the phone screenshots, with a before shot if the page already existed. They often review from a phone. Stop the server afterwards.

## 5. Report

Say what was checked and what failed. Don't call a change verified if a step was skipped.
