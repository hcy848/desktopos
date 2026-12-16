# Desktop OS — V1.0 (Phases 1–5 integrated)

Native SwiftUI/UIKit iPad desktop environment. Minimum deployment target: iPadOS 18.0. Distribution target: SideStore IPA after device signing/export.

## Included in this build

### Phase 1 — Foundation
- Adaptive iPad desktop, wallpaper, desktop app icons, top menu bar and floating Dock.
- Built-in app registry, settings persistence and manual external-app registry.

### Phase 2 — Window engine
- macOS-style red/yellow/green traffic lights: close, minimize to Dock, zoom/restore.
- Window focus and Z-order, title-bar dragging, bottom-right resizing, context menus.
- Multiple internal app windows and minimized-window restoration from Dock.

### Phase 3 — App Center / external app entries
- Searchable launcher for all built-in apps and user-added external launch entries.
- Add an external app by name, URL scheme or universal link, and SF Symbol icon.
- External entries can be launched from Launcher, desktop and Dock; entries can be removed.
- Important: iPadOS does not expose an unrestricted installed-app catalogue. This app cannot automatically enumerate every installed app. A target app must provide a supported URL scheme or universal link. External apps open as separate iPadOS apps and cannot be embedded or controlled as Desktop OS windows.

### Phase 4 — Built-in applications
- Finder: imports user-selected files into the app's Documents sandbox and lists them; share sheet support.
- Browser: WKWebView browser with URL/search field, reload and back/forward swipe gestures.
- Notes: locally persisted text editor and title.
- Music: imports user-authorized local audio files and plays them with AVAudioPlayer.
- Calculator: functional four-operation calculator with sign, percent, decimal and delete.
- Terminal: sandboxed command simulator (`help`, `about`, `date`, `pwd`, `ls`, `mkdir`, `touch`, `echo`, `clear`). It does not execute a system shell.
- Pet: locally persisted pet name, hunger, mood, feeding, interaction and experience.

### Phase 5 — Desktop interaction
- Mission Control overlay with window overview and desktop-space switching.
- Create/remove desktop spaces; windows are assigned to the active space.
- Keyboard shortcuts: Command+Space launcher, Command+Option+M Mission Control, Command+W close, Command+M minimize, Command+Comma settings, Command+Option+1/2/3 quick-open Finder/Notes/Browser.
- Trackpad pointer hover magnification on Dock, context menus and drag gestures.
- Desktop widgets overlay with clock/date and desktop status.
- Adaptive portrait and landscape layout; the desktop is designed to prioritize landscape.

## Platform boundaries
- This app does not replace iPadOS, its Home Screen, Dock, Control Center, or system multitasking.
- Red/yellow/green controls operate only on windows rendered inside Desktop OS.
- External apps cannot be embedded or controlled by this app.
- Finder access is limited to the app sandbox and files/folders explicitly selected by the user.
- The Terminal is a safe in-app simulator, not a shell with arbitrary system access.
- Widget data is local; the current widget is an in-app clock/status card, not a system widget extension.
- Spaces are virtual workspaces inside Desktop OS, not native iPadOS Stage Manager spaces.

## Build and SideStore
1. Open `DesktopOS.xcodeproj` in Xcode 16 or later.
2. Select an iPad simulator first and build the `DesktopOS` scheme.
3. Set a unique Bundle Identifier and signing team for device testing.
4. Test all app imports, audio playback, external URL schemes and keyboard/trackpad interactions on the actual iPad.
5. Archive/export and sign using the user's SideStore workflow. The source ZIP is not itself an IPA.

No Xcode build or device signing is claimed by this source package. Compile and device validation must be performed on macOS with Xcode.

## Validation performed in this delivery
- All Swift source files passed Swift frontend syntax parsing.
- `DesktopOS.xcodeproj/project.pbxproj` passed `plutil -lint`.
- Full iOS SDK type-check/build, simulator launch, physical iPad testing, archive/export and SideStore signing have **not** been performed in this Linux environment. Please run the Xcode build on macOS before treating the IPA as install-ready.
