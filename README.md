# Native bookform

Amber's booking form, redesigned as a native iPhone app, written in Swift (SwiftUI). A clickable prototype: names, prices and dates are samples, and nothing is sent, saved or charged.

There are two versions, and the app switches between them with the small button on the right edge.

- **Step by step**: one part of the form per page
- **One long page**: the same form on one page that guides itself

## Folders

| Folder | What it is |
| --- | --- |
| `app` | The iPhone app (SwiftUI). Open `app/Bookform.xcodeproj` in Xcode |
| `web/site` | The same prototype as a web page. Open `web/site/index.html` |
| `web/src` | The files and scripts the web page is built from |
| `previews` | Every design option shown along the way, as pages to open in a browser |
| `figma-font-plugin` | Small Figma plugin that puts Open Sauce One on the design file |
| `earlier` | Two pieces of the app that were taken out, kept as text |

## Run the app

1. Open `app/Bookform.xcodeproj` in Xcode.
2. Under Signing & Capabilities, choose your own team.
3. Pick a simulator or your iPhone, and press Run.

## Design file

[Bookform in Figma](https://www.figma.com/design/NFQg5PATvTuMTuJNWV5k5c/Bookform)
