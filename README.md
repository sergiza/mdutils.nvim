# mdutils.nvim
Small utilities for working with Markdown in Neovim. 

- `:Mdutils opener`: Opens the Markdown link (`[text](path)`) under the cursor. If the link is followed by a timestamp (audio/video) or a page number (PDF), it opens at that position.

  | Type | Example | Action |
  |---|---|---|
  | Text | `[x](notes.md)`, `.txt`, other text files | opens in Neovim |
  | PDF | `[doc](file.pdf) 5` | opens at page 5 |
  | Media | `[video](video.mp4) 00:01:23` | opens at that timestamp |
  | Header | `[x](#header)` | jumps to that header in the current file |
  | File + header | `[x](file.md#header)` | opens the file at that header |
  | URL | `[x](https://...)` | opens in the browser |
  | Anything else | `[x](image.png)` | opens with system default app |
  | Reference | `[x][vid] 00:01:23` | resolves `[vid]: path` defined anywhere in the file |

- `:Mdutils todo`: Toggles checklist items status: `[ ] → [-] → [X] → [ ]`.

- `:Mdutils headers`: Lists the buffer's Markdown headers in the quickfix list.

- `:Mdutils toc`: Inserts a table of contents below the cursor: a list of links to the buffer's headers.

- `:Mdutils playurl`: Plays the URL under the cursor (YouTube, etc.) in the media player, starting at `?t=` or a trailing timestamp.

<details>
<summary>More info</summary>

- Supported software:
  - Media players: `mpv`, `iina`, `vlc`
  - PDF viewers: `zathura`, `papers`, `evince`, `atril`, `xreader`, `okular`, `sioyek`
  - None installed: opens with the system default app, ignoring timestamp/page
- `~`, `$VARS` and `%20` are expanded

</details>
