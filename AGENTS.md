# undevised.com

Personal site built with Hugo. Hand-written templates and CSS: no theme, JavaScript, npm or asset pipeline. Keep it that way unless asked.

These agent files live only on the long-lived `agents` branch. They must never reach `main`.

## Starting a session

Sessions start from `agents`, but changes are made on top of `main`. Before the first edit, and only while the session branch has no work on it, run:

```sh
git fetch origin main agents
printf '/AGENTS.md\n/.claude/\n' >> "$(git rev-parse --git-path info/exclude)"
git reset --hard origin/main
git restore --source=origin/agents --worktree -- AGENTS.md .claude
```

This puts the session branch on `main` and keeps the agent files on disk, untracked and ignored. Then load the content as described below.

If the session branch was already pushed from `agents`, the next push needs `--force-with-lease`. That is fine on your own session branch.

To change the agent files themselves, skip this and branch from `agents`, with a pull request into `agents`.

## Finishing a change

1. Use the `verify` skill before every commit.
2. Push the session branch. Check that `git diff --stat origin/main...HEAD` shows only the intended change.
3. Open a pull request into `main` only when the user asks. Put the pages to look at in its description: Cloudflare Pages adds a preview link, built with the real content.
4. The user merges. Merging to `main` deploys the site.

## Content

`content/` is a submodule pointing at a private repository, `undevised/content`. In a cloud session, attach that repository first, then load it over HTTPS:

```sh
git -c url."https://github.com/".insteadOf=git@github.com: submodule update --init --depth 1
```

- Never commit files or a new submodule pointer under `content/`. `.github/workflows/update_content.yml` bumps the pointer on `main` when the content repository changes.
- Change content only when asked, in its own repository with its own branch and pull request. If a feature needs new front matter, make templates cope with it being absent.
- This repository is public. Don't copy unpublished content into commits, docs or pull requests.

| Section | Shape | Front matter the templates use |
| --- | --- | --- |
| `photos` | Page bundle with an image; the first is the thumbnail | `title`, `description` (caption and alt text), `date`, `location` (optional) |
| `recipes` | Page | `title`, `description`, `date`, `time`, `yield` |
| `links` | Page | `title`, `date`, `text`, `target` (URL) |
| anything else | Page | `title`, `date`; uses `layouts/_default/` |

A photo bundle with no image breaks the build. The nav lists every section automatically; the home page names its three sections in `layouts/index.html`.

For styling, use the colour variables at the top of `static/style.css`, and leave `normalize.css` alone.

## Hugo version and deployment

Cloudflare Pages builds and deploys the site through its GitHub integration. Its settings live in the Cloudflare dashboard, not here.

Production uses Hugo 0.155.2, set by `HUGO_VERSION` in Cloudflare. `hugo.toml` on `main` makes Hugo warn on anything outside 0.155.x.

To move to another minor version, change `hugo.toml`, this file and the `verify` skill, and ask the user to change Cloudflare. Hugo 0.170 removed `Image.Exif`, which `layouts/photos/single.html` uses; the replacement is `Image.Meta`.
