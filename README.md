# Draw to Life

A game idea by Namking ♥

Draw a character, colour in one of 64 pages or open a PNG. Pinch with two fingers to zoom or pan, then use a pen for details. Choose **Make it move!** for silly faces, walking, jumping and backflips. Both editions work offline after installation. No account, website or ChatGPT session is needed.

### Android 1.3.0 · Animation setup

Tap **Make it move!** on a drawing, an imported PNG or a colouring page. Switch between **Moves** and **Funny faces** to combine a movement with an expression. Pause and play with the button at the right. Choose **Still** to animate just the face.

- **Body parts** opens five coloured dots. Put 1 on the head, 2 and 3 on the hands and 4 and 5 on the feet. Drag with a finger or pen. Select a part and choose how it moves. Heads can nod or shake, hands can wave or swing, and feet can kick or step. Choose **Still** to leave a part at rest. **Play my mix** plays your choices. **Apply** keeps the current preset if you only moved dots. If you changed a move, it plays the new mix. New mixes start with every part still. Each coloured button shows its part’s current move. Previously saved mixes keep their settings.
- **Fit face** appears for freehand drawings and PNGs. Drag the two eyes and mouth into place. Adjust the size from 50% to 180%. **Cover old eyes and mouth** samples the surrounding colour and masks the original features during playback. Switch it off on patterned backgrounds if needed. Choose **Try it!** to play. **Original** shows the original drawing. **Reset dots** starts placement again and **×** cancels pending changes.
- **Eyes + mouth** has six pictures in each row. Tap an eye style in the top row and a mouth in the bottom row. If the placement screen opens first, drag the features into place and tap **Try it!**. Pick **Funny faces → Original** to remove the overlay. The tongue curls up and down. **Shuffle** cycles through seven expressions.
- Tap the pink **heart** at the top right to save the drawing and animation together. A check inside the heart confirms the save. The yellow **Next** button on a colouring page opens the next character without saving. **New page** starts a blank sheet on freehand drawings. The app asks before discarding unsaved artwork. **My art → Save & next** saves and advances in one step. Blank pictures and untouched colouring pages cannot be saved. For artwork saved in 1.1.2, use **Fit face → Reset dots** to replace the old fixed face position. Reposition as needed and save. Android and Windows read the same placement data and render movement separately. The Android gallery and its backup keep the extra eye and mouth choices. Windows uses the base expression and can drop those choices when re-exporting a backup.

On Android use **Colour in** for a ready-made character. Fill a region by tapping inside its lines. Colouring pages have built-in facial features and separate moving pieces until you add pen or eraser strokes. These strokes turn the character into a flat picture for playback and saving. On flat pictures, the app estimates the ends of limbs from visible ink and looks for a closed outline around the head. The face and other dots have protected areas. Drag the dots if a drawing has unusual proportions. Touching or overlapping lines on a flat picture can still move together. The editor and PNG export always keep the original artwork.

Windows also includes drawing prompts and flood fill on freehand pictures.

## Install

| Device | File | Requirements |
| --- | --- | --- |
| Android phone or tablet | `Draw-to-Life-Android-1.3.0.apk` | Android 8 or newer, ARM or x86-64. Open the APK using the device's Files app and follow the installer. |
| Windows PC | `Draw-to-Life-Windows-x64-Setup.exe` | 64-bit Windows 10 or 11, .NET Framework 4.8, [Microsoft WebView2 Runtime](https://developer.microsoft.com/microsoft-edge/webview2/). Run Setup, then use the yellow star shortcut. |

The Windows installer runs for the current user and is unsigned. Check the file source and SHA-256 before running it. The Windows app offers the Microsoft download page if WebView2 is missing. Installing the runtime needs an internet connection. For Android updates install a new APK signed with the original release key over the existing app. The package name is `com.drawtolife.draw_to_life`.

## Keep your drawings

- Tap the heart on Android or **Save** on Windows and wait for confirmation. **My art** holds saved drawings on this device. Work since your last save can be lost if you close the app.
- **My art → Back up all** writes a JSON file with colours, saved faces, motion settings, and original drawings. Pick a local folder such as Downloads. Backups currently support up to 24 MiB each. If a gallery grows larger, keep individual PNG copies. Keep a spare copy somewhere safe.
- **My art → Restore art** adds missing drawings without replacing existing ones. Importing the same backup again skips drawings already there. Transfer the JSON file yourself to move a gallery between Android and Windows.
- **Keep PNG** saves a flat picture. **Open PNG** imports one. Tap the heart on Android or **Save** on Windows to put it in the gallery. To bring over work from the original website, use Keep PNG there, then Open PNG here. The installed apps cannot read the website's browser storage.
- No automatic cloud sync. The system file picker may offer cloud locations if you choose them. Android keeps saves in the app’s private files. Uninstalling the Android app or clearing its data removes local saves. Windows keeps the gallery in the WebView2 profile under `%LOCALAPPDATA%\DrawToLife\Gallery`, separate from program files. The uninstaller leaves it in place. Back up before uninstalling, clearing application data or changing devices.

## Build from source

The Android app uses Flutter widgets and CustomPainter in [lib](lib/). The Android platform code handles local files and the system document picker. The release manifest has no network permission. The Windows app uses a C# desktop host with WebView2 and the local HTML, CSS and JavaScript in [studio](studio/). Preserve the application ID, the WebView2 profile and the virtual origin when updating.

The artwork and the backup format are shared. After changing the vector pages in the studio, run `npm ci --prefix tests` and `node tools/flutter_pages.cjs` from the repository root, then commit the updated `assets/colouring.gz`. Keep template numbers and region IDs stable so older drawings still open. The generated asset is checked in, so a normal Flutter build needs no Node installation.

### Android

Use Flutter 3.38.9, JDK 21, Android SDK platform 36, build tools 35.0.0, NDK 28.2.13676358 and CMake 3.22.1. Run from this directory.

```sh
flutter pub get
dart analyze lib test
flutter test --no-pub
flutter build apk --release --no-pub
```

Output is `build/app/outputs/flutter-apk/app-release.apk`. By default the build uses a developer debug key for testing. For an update to the distributed APK supply the original PKCS12 keystore via the absolute path in `DTL_KEYSTORE` and its password via `DTL_PASSWORD`. The alias is `drawtolife`. Increment the build number in pubspec.yaml. Never commit the key, password, or a gallery. If you fork, use your own key and package ID.

### Windows

Use Python 3.10+, the .NET 8 SDK, and NSIS 3 with makensis on PATH. The build works from Linux as well as Windows. The script checks both NuGet package digests, builds the desktop program and creates a per-user installer.

```sh
python3 tools/windows.py
```

Output is `build/Draw-to-Life-Windows-x64-Setup.exe`. The unpacked program is in `build/win64`.

### Check a build

With Flutter, Node 22 or 24, Android build tools, Java, Python and 7-Zip on PATH, run the following commands. Each package can also be checked separately.

```sh
flutter pub get
npm ci --prefix tests
python3 tools/check.py
python3 tools/verify.py --apk build/app/outputs/flutter-apk/app-release.apk --exe build/Draw-to-Life-Windows-x64-Setup.exe
```

The Flutter tests cover all 36 eye and mouth combinations, tongue motion, a raised hand beside a stationary face, skipping all 64 untouched pages on two layouts, phone and tablet layouts, draggable face and body points, independent movement, pixel changes, save and reopen, malformed coordinates and a simulated file picker backed by a temporary directory. The Windows studio tests use a simulated DOM, Skia canvas and in-memory IndexedDB. The suites exchange two sample drawings in both directions, check for duplicate restores and verify saved data after restarting. A separate PNG decoder checks that the exported stroke is visible. The package checker compares the APK colouring book and extracted Windows studio files to source, runs the studio tests on the extracted copy, and checks APK signing, alignment, network permission and CPU architectures. These tests do not exercise the Windows installer UI or real hardware.

[GitHub Actions](.github/workflows/build.yml) builds both installers for testing on pushes to main, pull requests and manual runs. Test APKs use a temporary developer signing identity and cannot update the signed family build. Publish only APKs signed with the original release key. Check the Android signing certificate using `apksigner verify --print-certs`. The original release certificate SHA-256 is `2ba630b6115c1accc2d78a02d217dcb4d5ade2ef9920745cfd68166f9166a9bd`.

Before distributing an update, open a saved drawing, make another, export a backup, close and reopen the app, then restore the backup on a second device. Verify both drawings and the motion and face settings. Also test stylus input after zoom, screen rotation, the PNG picker and cancelling an export.

## Verify family installers

These SHA-256 hashes identify the supplied packages. Local and CI builds will have different hashes. Use `Get-FileHash .\Draw-to-Life-Android-1.3.0.apk` in PowerShell to check a download.

| Package | SHA-256 |
| --- | --- |
| Android 1.3.0 (7) | `6caebeab7a0f9deda21ba629d8ce1559f82235deaca50bf4a6dbeb67f4f08896` |
| Android 1.2.0 (6) | `15fc1b31ae27330aeb3a3a02c2b82c098a9f931b82d5342049857e837a043a55` |
| Android 1.1.2 (5) | `5f4f964390c40f3cd1f46c1ed08349ba500670d23a80d083ee8eaba19ce34331` |
| Windows 1.0.0 x64 | `886dc1b7a218c611dbe0f9a51ca80e9c9530a01440f4384c1a256fcd905416a6` |

## Licence

The original game and host code are available under the [MIT licence](LICENSE). Drawings belong to their creators. The bundled Nunito and Caveat fonts retain their SIL Open Font License notices in studio/index.html. Flutter and Gradle retain their respective licences. The Windows installer includes the WebView2 SDK licence and notices.
