# FloatingTextField

A lightweight, UIKit‑native floating label text field with error messaging, theming, validation, accessibility, and correct first‑responder behavior. No private APIs or fragile subview poking.

- Taps anywhere focus the field.
- UIControl‑style events: `.editingChanged`, `.editingDidBegin`, `.editingDidEnd`, `.primaryActionTriggered`.
- Themeable (colors, fonts, insets, corner radius, etc.).
- Validation hooks with animated error message.
- DocC documentation included.
- Example iOS demo app in Example/ to try it quickly.

## Installation

Swift Package Manager (Xcode)

- File > Add Packages…
- Enter the repository URL of this package
- Add the library “FloatingTextField” to your app target

Swift Package Manager (Package.swift)

```swift
dependencies: [
    .package(url: "https://github.com/your-org/FloatingTextField.git", from: "1.0.0")
],
targets: [
    .target(
        name: "YourApp",
        dependencies: [.product(name: "FloatingTextField", package: "FloatingTextField")]
    )
]
```

## Usage

```swift
import FloatingTextField
import UIKit

final class ViewController: UIViewController {

    private let field: FloatingTextField = {
        let f = FloatingTextField()
        f.translatesAutoresizingMaskIntoConstraints = false
        f.placeholder = "Введите ПИН"
        f.keyboardType = .numberPad
        f.textContentType = .oneTimeCode

        var theme = f.theme
        theme.borderFocusedColor = .systemBlue
        theme.cursorColor = theme.borderFocusedColor
        f.theme = theme
        return f
    }()

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .systemBackground

        // Optional: basic validation (runs on editingDidEnd)
        field.validator = BlockValidator { text in
            let digits = (text ?? "").filter(\.isNumber)
            return digits.count == 14 ? .success : .failure(message: "Должно быть 14 цифр")
        }

        view.addSubview(field)
        NSLayoutConstraint.activate([
            field.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 20),
            field.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -20),
            field.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 40)
        ])

        // Events
        field.addTarget(self, action: #selector(change(_:)), for: .editingChanged)
    }

    @objc private func change(_ sender: FloatingTextField) {
        // Example: clear error while typing
        if let t = sender.text, !t.isEmpty {
            sender.setError(nil, animated: true)
        }
    }
}
```

## Theming

```swift
var theme = field.theme
theme.cornerRadius = 8
theme.borderWidth = 1.5
theme.borderColor = UIColor(red: 223/255, green: 225/255, blue: 229/255, alpha: 1)
theme.borderFocusedColor = .systemIndigo
theme.borderErrorColor = .systemRed
theme.textFont = .preferredFont(forTextStyle: .body)
theme.floatingLabelFont = .preferredFont(forTextStyle: .footnote)
theme.errorFont = .preferredFont(forTextStyle: .footnote)
theme.contentInsets = UIEdgeInsets(top: 12, left: 12, bottom: 12, right: 12)
theme.floatingLabelInsets = UIEdgeInsets(top: 0, left: 12, bottom: 0, right: 12)
field.theme = theme
```

## Validation

Provide any `FloatingTextFieldValidating` implementation, or use `BlockValidator`:

```swift
field.validator = BlockValidator { text in
    let digits = (text ?? "").filter(\.isNumber)
    return digits.count == 14 ? .success : .failure(message: "Должно быть 14 цифр")
}
```

You can also show/hide errors manually:

```swift
field.setError("Должно быть 14 цифр", animated: true)
field.setError(nil, animated: true)
```

## Accessibility

- `placeholder` is used as `accessibilityLabel`.
- When visible, `errorText` is announced via `accessibilityHint`.
- Dynamic Type supported through preferred fonts if you use the default theme.

## Documentation

Open the DocC documentation in Xcode:
- Product > Build Documentation
- Or open the Documentation window and search for “FloatingTextField”.

## Example app

Open Example/FloatingTextFieldExample.xcodeproj and run the app target on iOS 13+.
The example project references the package sources directly so you can tweak the control and hot‑reload the demo.
