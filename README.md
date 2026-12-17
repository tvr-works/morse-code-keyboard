# Morse Code Keyboard

Morse Code Keyboard is an iPhone and iPad app by [TVR Works](https://tvr.works). Its keyboard appears as **Morse Code** in the globe menu. The tree starts at the diamond between **T** and **E**. Each node shows the last symbol on its branch.

- Tap any letter on the tree to type it.
- Tap the Morse key for a dot or hold it for a dash. Release to add the symbol, then pause to insert the highlighted letter. For example, three quick taps trace E → I → S.
- Backspace removes a pending Morse symbol first. Space and Return insert the pending letter before adding whitespace. Shift capitalizes the next letter.
- Hold Space and drag left or right to move the cursor.

The keyboard covers A–Z and works offline. It uses a full-width tree with the controls beneath it on narrow screens, and places the controls beside the tree in wider keyboard windows.

The Morse key registers a dash at 200 ms and inserts a letter after 600 ms without another press. Use Space between words.

[Setup and support](SUPPORT.md) · [Privacy policy](PRIVACY.md)

## Build and try it

Open `MorseCodeKeyboard.xcodeproj` in Xcode and run the **MorseCodeKeyboard** scheme on an iOS 17 or newer simulator or device. For a physical device, select a signing team for both targets. The containing app shows how to enable the keyboard.

To use the extension in other apps, go to **Settings → General → Keyboard → Keyboards → Add New Keyboard → Morse Code Keyboard**. Open a note in Notes, tap where you want to type, then touch and hold the globe key and choose **Morse Code**.

iOS uses its own keyboard for secure text fields and certain phone-number fields. Apps can also opt out of third-party keyboards.

Use **Product → Test** in the MorseCodeKeyboard scheme to run the input and timing tests on an iOS simulator. The Xcode project is included. If you change the target configuration in `project.yml`, run `xcodegen generate` to update it.
