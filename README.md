# Max Made Products

This repo holds the source files for [maxmadeproducts.com](https://maxmadeproducts.com/) — the website showcasing things Max has made. You don't need to be a programmer to add a piece here; this guide walks through it step by step.

## Clone the repo

"Cloning" just means downloading a copy of this project onto your computer.

1. Install [Git](https://git-scm.com/downloads) if you don't already have it.
2. Open a terminal and run:

   ```
   git clone --recurse-submodules https://github.com/lviss/maxmadeproducts.com.git
   ```

   The site's visual theme lives in a separate repo that Git tracks as a "submodule" — the
   `--recurse-submodules` flag fetches it along with everything else. (Already cloned without it?
   Run `git submodule update --init --recursive` from inside the `maxmadeproducts.com` folder to
   fetch the theme afterwards.) Skipping this step doesn't show an error — it just makes the site
   preview as a blank white page, so it's easy to miss.

3. This creates a `maxmadeproducts.com` folder with everything in it.

If you'd rather not touch the terminal at all, [GitHub Desktop](https://desktop.github.com) does the same thing with buttons and windows instead of typed commands — it's a friendlier way to clone the repo, make changes, and open pull requests (see [Submit a PR](#submit-a-pr) below). GitHub Desktop fetches submodules automatically, so this blank-page issue doesn't apply there.

## Install Hugo

This site is built with [Hugo](https://gohugo.io), a tool that turns simple text files into the actual website. To preview your changes before they go live, you'll need it installed locally.

1. Go to the [official Hugo install instructions](https://gohugo.io/installation/) and follow the steps for your operating system.
2. **Important:** install the **extended** version — the site's theme needs it to work correctly. The install docs make it clear which download or command gives you the extended edition.
3. Try to match version **0.166.0**, since that's the version used to build the live site (check `.github/workflows/hugo.yml` if it's ever updated) — this keeps your local preview looking the same as what actually gets published.

On a Mac, the quickest way is:

```
brew install hugo
```

On Windows or Linux, follow the [official docs](https://gohugo.io/installation/) for the option that matches your system.

## Add a new piece

1. Create a new folder for your piece under `content/`, e.g. `content/my_new_piece/`. Use lowercase words separated by underscores for the folder name.
2. Inside your new piece folder, create a file named `index.md` with this format at the top (this is called "front matter" — it's metadata Hugo reads before the piece description):

   ```
   +++
   date = '2026-09-10T08:01:51-07:00'
   draft = false
   title = 'My new piece'
   id = '00028'
   +++
   A description of the piece goes here!
   ```

   - `date` — when the piece was added (any reasonable date/time works).
   - `draft` — set to `false` so the piece actually appears on the live site. (If you leave it as `true`, it stays hidden from everyone except you previewing locally.)
   - `title` — the piece's name, shown on the site.
   - `id` — a unique, permanent number for this piece (zero-padded, e.g. `00028`) so it can always be referenced by number. Never reuse or reassign an id once it's been given to a piece.

   Running `hugo new content/my_new_piece/index.md` fills in `date`, `title`, and the next free `id` for you automatically (it scans existing pieces for the highest `id` in use).

3. To add a photo, drop the image file (e.g. `piece.jpg`) into the same piece folder as `index.md`, then reference it in the description like this:

   ```
   ![A short description of the photo](piece.jpg "A short description of the photo")
   ```

   Don't worry about metadata hidden in your photo (GPS location, phone/camera make and model,
   etc.) — once your pull request is open, a GitHub Actions workflow automatically strips that
   out of any new or changed image and commits the cleaned file back onto your PR branch, so it
   never ends up on the public site. This only works for PRs opened from a branch of this repo
   (the flow both methods below produce) — a PR from a fork of this repo would need a maintainer
   to strip the image by hand before merging.

## Add many pieces at once

If you have a folder of photos to import in bulk (e.g. a batch export with no individual titles yet), run:

```
python3 scripts/bulk_import.py /path/to/folder-of-photos
```

This creates one `content/piece_NNNNN/` bundle per image, each with the next free `id`, today's date, `draft = false`, and a placeholder title like "Piece 00028" — rename the title and write a real description for each piece afterwards. Run it once per new batch of photos; running it again on the same folder will re-import the same photos under new ids.

## Fill in index.md for already-made piece folders

If you've already created piece folders by hand (e.g. `content/piece_36/`, `content/piece_37/`) and dropped one or more photos into each, but haven't written an `index.md` yet, run:

```
bash scripts/generate_index.sh
```

This writes a new `index.md` into every immediate subfolder of `content/` that doesn't already have one, using the photos already in that folder: `id` comes from the trailing digits in the folder name (so `piece_36` becomes id `00036`), `title` is left empty for you to fill in, and each photo gets its own Markdown image line, auto-numbered when there's more than one. Folders that already have an `index.md`, or that have no photos yet, are left untouched (with a note printed explaining why). Options:

- `--content-dir DIR` — scan a different folder instead of `content/`.
- `--contact NAME` — add a `contact = 'NAME'` line to every piece folder processed in that run.

## Preview locally

Before sharing your changes, you can see exactly how they'll look on the real site:

1. Open a terminal in the repo folder.
2. Run:

   ```
   hugo server -D
   ```

   The `-D` flag also shows any pieces still marked `draft = true`, so you can preview your work before you're ready to make it public.
3. Hugo will print a local address, usually `http://localhost:1313/` — open that in your browser to see the site.
4. Leave the command running while you edit; the preview updates automatically as you save changes. Press `Ctrl+C` in the terminal to stop it when you're done.

## Submit a PR

Once your piece entry looks good, it needs to be reviewed before it goes live. This happens through a "pull request" (or "PR") — a request to merge your changes into the live site, which the repo owner (Lane) reviews and approves before anything is published.

**Easiest way — no terminal needed:**

1. On GitHub, navigate to the file or folder you want to add or change (or use "Add file" to create a new one).
2. Click the pencil (✏️) icon to edit, or use "Add file" to upload a new piece entry and its photo.
3. Make your changes, then scroll down and save. GitHub will automatically offer to open a pull request for you (usually labeled "Propose changes") — just follow the prompts.

This is the quickest option for a small text fix or a straightforward new piece entry.

**Local way — if you're previewing your piece entry first (per the steps above):**

1. Create a new branch — think of this as a separate workspace for your changes so you don't affect the live site directly:

   ```
   git checkout -b my-piece-branch
   ```

2. Add and commit your changes:

   ```
   git add .
   git commit -m "Add my piece"
   ```

3. Push your branch and open a pull request:

   ```
   git push -u origin my-piece-branch
   ```

   Then go to GitHub, and it will offer to open a pull request from your new branch.

If you're using GitHub Desktop instead of the terminal, it has the same steps as clickable buttons: create a branch, commit your changes, push, and click "Create Pull Request."

Either way, once your pull request is open, Lane will review it and merge it — and your piece entry will go live on the site.
