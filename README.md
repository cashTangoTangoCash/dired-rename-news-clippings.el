# Dired News Clipping Renamer

An Emacs utility for renaming news clippings saved with the SingleFile Firefox extension.

## What It Does

Converts filenames from:
```
Nearly 40％ of Stanford undergraduates claim they're disabled. I'm one of them (2_3_2026 11：46：16 AM).html
```

To:
```
20260203-nearly-40-of-stanford-undergraduates-claim-theyre-disabled-im-one-of-them.html
```

## Installation

1. Save `dired-rename-news-clippings.el` to your Emacs load path or a custom directory

2. Add to your `.emacs` or `init.el`:

```elisp
;; If you saved it in a custom directory
(add-to-list 'load-path "/path/to/directory")

;; Load the package
(require 'dired-rename-news-clippings)

;; Optional: Add a keybinding for convenience
(eval-after-load 'dired
  '(define-key dired-mode-map (kbd "C-c r") 'my/dired-rename-news-clippings))
```

## Usage

### Basic Usage

1. Open your news clippings directory in dired: `C-x d ~/Documents/2026/saved-webpages-clippings-html`
2. Mark files you want to rename using `m` (or mark all with `t`)
3. Run the function:
   - If you set up the keybinding: `C-c r`
   - Or: `M-x my/dired-rename-news-clippings`

### Preview Before Renaming

To see what the new names will be without actually renaming:

```
M-x my/dired-preview-rename-news-clippings
```

This will open a buffer showing the old and new names.

## Features

- **Date extraction**: Parses dates in format `(M_D_YYYY ...)` and converts to `YYYYMMDD`
- **Title slugification**: 
  - Converts to lowercase
  - Removes special characters and Unicode punctuation
  - Converts spaces to hyphens
  - Creates clean, URL-friendly filenames
  - Limits slug length to 80 characters
- **Safe renaming**: Checks if target file exists before renaming
- **Batch operation**: Works on all marked files at once
- **Error handling**: Reports errors for individual files without stopping the whole batch

## Example Transformations

```
Before:
  Baldness can be a disability, judges rule (2_3_2026 11：49：53 AM).html
  
After:
  20260203-baldness-can-be-a-disability-judges-rule.html

---

Before:
  Woman dies in suspected mountain lion attack, Colorado's first deadly encounter since 1999 (1_3_2026 12：21：50 AM).html
  
After:
  20260103-woman-dies-in-suspected-mountain-lion-attack-colorados-first-deadly-encounter-si.html
```

## Dired Tips

- `m` - Mark a file
- `u` - Unmark a file
- `t` - Toggle marks (mark all unmarked, unmark all marked)
- `U` - Unmark all files
- `% m REGEXP` - Mark files matching a regular expression
- `g` - Refresh the dired buffer

## Customization

You can modify the slug length limit by editing this line in the code:

```elisp
(if (> (length slug) 80)
    (substring slug 0 80)
  slug)
```

Change `80` to your preferred maximum length.

## Troubleshooting

**Q: Files aren't being renamed**
- Check that files are actually marked (they should have a `*` next to them)
- Look at the minibuffer for error messages

**Q: Some files have weird names**
- The function expects dates in format `(M_D_YYYY ...)`
- If your files use a different format, the date extraction may fail

**Q: I want to undo a rename**
- Use dired's undo feature: `C-x u` or `C-_`
- Or use the preview function first to check the results

## How it was Developed

This script was built through an iterative dialogue with Claude. For a
detailed look at the logic, the alternative approaches considered, and
the evolution of the code, check the contents of the chat/
folder in this repository.

## License

please see LICENSE file