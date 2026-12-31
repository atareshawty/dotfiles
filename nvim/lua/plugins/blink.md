# How to use blink.cmp

blink.cmp is the completion plugin. It shows a menu of suggestions while you type. The config is in `blink.lua`, next to this file.

## The menu

The menu opens while you type. It uses fuzzy matching, so `usrsvc` finds `UserService`. The first item is selected when the menu opens.

| Key | Action |
|---|---|
| `<C-n>` / `<C-p>` | Select the next or previous item. The text of the item shows in the line. |
| `<C-y>` | **Accept** the selected item. Use this key to get auto-import. |
| `<C-e>` | Close the menu and remove the preview. |
| `<C-space>` | Open the menu yourself, or show and hide the documentation. |
| `<C-b>` / `<C-f>` | Scroll the documentation up or down. |
| `<C-k>` | Show or hide the parameters of a function. |
| `<Tab>` / `<S-Tab>` | Move to the next or previous field in a snippet (a template that has fields to fill in). In other cases, `<Tab>` does what it did before. |

## Auto-import

1. Type part of a name that is not imported, for example `UserSer`.
2. Find the item that shows `Add import from ...` on the right.
3. Select it with `<C-n>` or `<C-p>`.
4. Push `<C-y>`.

Blink adds the import at the top of the file.

If you select an item and continue to type, you get the name only, with no import. vtsls then shows an error for the missing import. This is different from coc, which added the import in this case.

## File paths

1. Type a path that starts with `./`, `../`, `/` or `~/`.
2. Select a folder and push `<C-y>`. The menu then shows the contents of that folder.
3. Do step 2 again for each folder level.

Blink finds `./` and `../` paths from **the folder of the current file**, not from the project root. In `src/index.ts`, `./` is `src/`.

## Other sources

The menu also shows words from the open buffer, and snippets. When the LSP has many suggestions, the buffer words show less often.

## Where it works

Blink works in all buffers that have an LSP attached, for example vtsls, ty, ruff, terraformls and beancount. Buffer words and file paths also work in files that have no LSP.
