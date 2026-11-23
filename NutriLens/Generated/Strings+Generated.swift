// swiftlint:disable all
// Generated using SwiftGen — https://github.com/SwiftGen/SwiftGen

import Foundation

// swiftlint:disable superfluous_disable_command file_length implicit_return prefer_self_in_static_references

// MARK: - Strings

// swiftlint:disable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:disable nesting type_body_length type_name vertical_whitespace_opening_braces
internal enum L10n {
  internal enum Authorization {
    /// Log in to sync your diary
    internal static let subtitle = L10n.tr("Localizable", "authorization.subtitle", fallback: "Log in to sync your diary")
    internal enum Account {
      /// Don't have an account?
      internal static let registration = L10n.tr("Localizable", "authorization.account.registration", fallback: "Don't have an account?")
    }
    internal enum Button {
      /// Log in
      internal static let title = L10n.tr("Localizable", "authorization.button.title", fallback: "Log in")
    }
    internal enum Email {
      /// Email
      internal static let textfield = L10n.tr("Localizable", "authorization.email.textfield", fallback: "Email")
    }
    internal enum Error {
      /// Please enter a valid email and password (at least 8 characters)
      internal static let invalidform = L10n.tr("Localizable", "authorization.error.invalidform", fallback: "Please enter a valid email and password (at least 8 characters)")
    }
    internal enum Login {
      /// OR
      internal static let method = L10n.tr("Localizable", "authorization.login.method", fallback: "OR")
      internal enum Method {
        /// Continue with GitHub
        internal static let github = L10n.tr("Localizable", "authorization.login.method.github", fallback: "Continue with GitHub")
        /// Continue with Google
        internal static let google = L10n.tr("Localizable", "authorization.login.method.google", fallback: "Continue with Google")
        /// Continue as a guest
        internal static let guest = L10n.tr("Localizable", "authorization.login.method.guest", fallback: "Continue as a guest")
      }
    }
    internal enum Name {
      /// Login error
      internal static let alert = L10n.tr("Localizable", "authorization.name.alert", fallback: "Login error")
      /// Name
      internal static let textfield = L10n.tr("Localizable", "authorization.name.textfield", fallback: "Name")
      internal enum Button {
        /// OK
        internal static let alert = L10n.tr("Localizable", "authorization.name.button.alert", fallback: "OK")
      }
      internal enum Textfield {
        /// Enter your name
        internal static let placeholder = L10n.tr("Localizable", "authorization.name.textfield.placeholder", fallback: "Enter your name")
      }
    }
    internal enum Onboarding {
      /// By tapping the button, you accept the [privacy policy](app://privacy). The app does not replace a doctor's consultation.
      internal static let disclaimer = L10n.tr("Localizable", "authorization.onboarding.disclaimer", fallback: "By tapping the button, you accept the [privacy policy](app://privacy). The app does not replace a doctor's consultation.")
    }
    internal enum Password {
      /// Password
      internal static let textfield = L10n.tr("Localizable", "authorization.password.textfield", fallback: "Password")
      /// Passwords do not match
      internal static let warning = L10n.tr("Localizable", "authorization.password.warning", fallback: "Passwords do not match")
      internal enum Login {
        /// Forgot your password?
        internal static let textfield = L10n.tr("Localizable", "authorization.password.login.textfield", fallback: "Forgot your password?")
      }
    }
    internal enum Placeholder {
      internal enum Textfield {
        /// Enter your email
        internal static let email = L10n.tr("Localizable", "authorization.placeholder.textfield.email", fallback: "Enter your email")
        /// Enter your password
        internal static let password = L10n.tr("Localizable", "authorization.placeholder.textfield.password", fallback: "Enter your password")
      }
    }
    internal enum Registration {
      internal enum Button {
        /// Register
        internal static let title = L10n.tr("Localizable", "authorization.registration.button.title", fallback: "Register")
      }
      internal enum Password {
        /// Repeat password
        internal static let `repeat` = L10n.tr("Localizable", "authorization.registration.password.repeat", fallback: "Repeat password")
        internal enum Check {
          /// at least 8 characters
          internal static let textfield1 = L10n.tr("Localizable", "authorization.registration.password.check.textfield1", fallback: "at least 8 characters")
          /// there is a figure
          internal static let textfield2 = L10n.tr("Localizable", "authorization.registration.password.check.textfield2", fallback: "there is a figure")
        }
      }
      internal enum Placeholder {
        internal enum Textfield {
          /// Create a password
          internal static let password = L10n.tr("Localizable", "authorization.registration.placeholder.textfield.password", fallback: "Create a password")
        }
      }
    }
    internal enum Reset {
      internal enum Button {
        /// Send link
        internal static let title = L10n.tr("Localizable", "authorization.reset.button.title", fallback: "Send link")
      }
    }
    internal enum Subtitle {
      /// It will take less than a minute
      internal static let registration = L10n.tr("Localizable", "authorization.subtitle.registration", fallback: "It will take less than a minute")
      /// Enter your email — we will send a link to create a new password.
      internal static let reset = L10n.tr("Localizable", "authorization.subtitle.reset", fallback: "Enter your email — we will send a link to create a new password.")
    }
    internal enum Title {
      /// Welcome back
      internal static let login = L10n.tr("Localizable", "authorization.title.login", fallback: "Welcome back")
      /// Create an account
      internal static let registration = L10n.tr("Localizable", "authorization.title.registration", fallback: "Create an account")
      /// Password reset
      internal static let reset = L10n.tr("Localizable", "authorization.title.reset", fallback: "Password reset")
    }
    internal enum Warning {
      /// Please fill in all fields correctly
      internal static let textfield = L10n.tr("Localizable", "authorization.warning.textfield", fallback: "Please fill in all fields correctly")
      internal enum Registration {
        /// Registration error
        internal static let alert = L10n.tr("Localizable", "authorization.warning.registration.alert", fallback: "Registration error")
      }
    }
  }
  internal enum Onboarding {
    /// Point your camera at the packaging – calories, macros (protein, fat, carbs), Nutri-Score, and allergens will appear in a second.
    internal static let description1 = L10n.tr("Localizable", "onboarding.description1", fallback: "Point your camera at the packaging – calories, macros (protein, fat, carbs), Nutri-Score, and allergens will appear in a second.")
    /// A neural network on your phone identifies food from a photo—completely free and without needing an internet connection.
    internal static let description2 = L10n.tr("Localizable", "onboarding.description2", fallback: "A neural network on your phone identifies food from a photo—completely free and without needing an internet connection.")
    /// Personal calorie target, weight charts, streak tracking, and recipes based on your remaining calorie allowance.
    internal static let description3 = L10n.tr("Localizable", "onboarding.description3", fallback: "Personal calorie target, weight charts, streak tracking, and recipes based on your remaining calorie allowance.")
    /// Scan the barcode
    internal static let title1 = L10n.tr("Localizable", "onboarding.title1", fallback: "Scan the barcode")
    /// Take a photo of the dish
    internal static let title2 = L10n.tr("Localizable", "onboarding.title2", fallback: "Take a photo of the dish")
    /// Track your progress
    internal static let title3 = L10n.tr("Localizable", "onboarding.title3", fallback: "Track your progress")
    internal enum Button {
      /// Next
      internal static let next = L10n.tr("Localizable", "onboarding.button.next", fallback: "Next")
      /// Skip
      internal static let skip = L10n.tr("Localizable", "onboarding.button.skip", fallback: "Skip")
      /// Start
      internal static let start = L10n.tr("Localizable", "onboarding.button.start", fallback: "Start")
    }
  }
  internal enum Splash {
    /// Smart nutrition diary
    internal static let subtitle = L10n.tr("Localizable", "splash.subtitle", fallback: "Smart nutrition diary")
    /// Localizable.strings
    ///   NutriLens
    /// 
    ///   Created by Vladislav Sachok on 13.11.2026.
    internal static let title = L10n.tr("Localizable", "splash.title", fallback: "NutriLens")
    internal enum Loading {
      /// Checking session...
      internal static let checkingSession = L10n.tr("Localizable", "splash.loading.checkingSession", fallback: "Checking session...")
    }
  }
}
// swiftlint:enable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:enable nesting type_body_length type_name vertical_whitespace_opening_braces

// MARK: - Implementation Details

extension L10n {
  private static func tr(_ table: String, _ key: String, _ args: CVarArg..., fallback value: String) -> String {
    let format = BundleToken.bundle.localizedString(forKey: key, value: value, table: table)
    return String(format: format, locale: Locale.current, arguments: args)
  }
}

// swiftlint:disable convenience_type
private final class BundleToken {
  static let bundle: Bundle = {
    #if SWIFT_PACKAGE
    return Bundle.module
    #else
    return Bundle(for: BundleToken.self)
    #endif
  }()
}
// swiftlint:enable convenience_type
