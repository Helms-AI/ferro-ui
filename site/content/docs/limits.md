# Known limits

Things to know before you depend on Ferro UI 0.7.2.

## Installing

- You have to list several packages by hand. [Install](install) has a tested list.
- The latest release on GitHub is 0.6.2. Version 0.7.2 is a tag only.

## Web pages

- A button sends nothing until you [add one more line](clicks).
- Items in `SidebarNav` are plain blocks of text. They aren’t links or buttons, so a keyboard can’t reach them.
- The theme menu in the corner is 18 pixels high, and its edge is hard to see. That is below level AA.
- The page has no main heading for screen readers.
- Most controls need [styles that you add yourself](controls#include-its-styles).
- The script asks for `/api/realtime/sse` even if you don’t use live updates.

## Controls

- Many controls have example text built in, such as the columns in `TaskBoardView`. Look at one before you plan around it.
- In a terminal, some controls give only their name and title.

## Other outputs

- Terminal text is a list. It has no columns, and it doesn’t react to keys.
- Nothing in the repository draws the SwiftUI output.

## Licence

The repository has no licence file. Ask Helms AI before you use the package outside its own projects.
