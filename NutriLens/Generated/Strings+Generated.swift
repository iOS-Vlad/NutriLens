// swiftlint:disable all
// Generated using SwiftGen — https://github.com/SwiftGen/SwiftGen

import Foundation

// swiftlint:disable superfluous_disable_command file_length implicit_return prefer_self_in_static_references

// MARK: - Strings

// swiftlint:disable explicit_type_interface function_parameter_count identifier_name line_length
// swiftlint:disable nesting type_body_length type_name vertical_whitespace_opening_braces
internal enum L10n {
  internal enum Authorization {
    /// .
    internal static let dot = L10n.tr("Localizable", "authorization.dot", fallback: ".")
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
      /// By tapping the button, you accept the **[Privacy Policy](app://privacy)**.
      /// The app does not replace medical advice.
      internal static let disclaimer = L10n.tr("Localizable", "authorization.onboarding.disclaimer", fallback: "By tapping the button, you accept the **[Privacy Policy](app://privacy)**.\nThe app does not replace medical advice.")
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
      internal enum Name {
        /// Error
        internal static let alert = L10n.tr("Localizable", "authorization.reset.name.alert", fallback: "Error")
      }
    }
    internal enum Subtitle {
      /// It will take less than a minute
      internal static let registration = L10n.tr("Localizable", "authorization.subtitle.registration", fallback: "It will take less than a minute")
      /// Enter your email — we will send a link to create a new password.
      internal static let reset = L10n.tr("Localizable", "authorization.subtitle.reset", fallback: "Enter your email — we will send a link to create a new password.")
      /// We have sent a link to 
      internal static let sentcontent1 = L10n.tr("Localizable", "authorization.subtitle.sentcontent1", fallback: "We have sent a link to ")
      /// If the email isn’t there, check your «Spam» folder.
      internal static let sentcontent2 = L10n.tr("Localizable", "authorization.subtitle.sentcontent2", fallback: "If the email isn’t there, check your «Spam» folder.")
    }
    internal enum Title {
      /// Welcome back
      internal static let login = L10n.tr("Localizable", "authorization.title.login", fallback: "Welcome back")
      /// Create an account
      internal static let registration = L10n.tr("Localizable", "authorization.title.registration", fallback: "Create an account")
      /// Password reset
      internal static let reset = L10n.tr("Localizable", "authorization.title.reset", fallback: "Password reset")
      /// Check your email
      internal static let sentcontent = L10n.tr("Localizable", "authorization.title.sentcontent", fallback: "Check your email")
      internal enum Button {
        /// Return to the entrance
        internal static let sentcontent = L10n.tr("Localizable", "authorization.title.button.sentcontent", fallback: "Return to the entrance")
        internal enum Sendagain {
          /// Send again
          internal static let sentcontent = L10n.tr("Localizable", "authorization.title.button.sendagain.sentcontent", fallback: "Send again")
        }
        internal enum Timer {
          /// Resend in %@
          internal static func sentcontent(_ p1: Any) -> String {
            return L10n.tr("Localizable", "authorization.title.button.timer.sentcontent", String(describing: p1), fallback: "Resend in %@")
          }
        }
      }
    }
    internal enum Warning {
      /// Please fill in all fields correctly
      internal static let textfield = L10n.tr("Localizable", "authorization.warning.textfield", fallback: "Please fill in all fields correctly")
      internal enum Registration {
        /// Registration error
        internal static let alert = L10n.tr("Localizable", "authorization.warning.registration.alert", fallback: "Registration error")
      }
      internal enum Textfield {
        /// Please enter a valid email address
        internal static let email = L10n.tr("Localizable", "authorization.warning.textfield.email", fallback: "Please enter a valid email address")
      }
    }
  }
  internal enum Diary {
    /// Breakfast
    internal static let breakfast = L10n.tr("Localizable", "diary.breakfast", fallback: "Breakfast")
    /// Dinner
    internal static let dinner = L10n.tr("Localizable", "diary.dinner", fallback: "Dinner")
    /// Lunch
    internal static let lunch = L10n.tr("Localizable", "diary.lunch", fallback: "Lunch")
    /// Snack
    internal static let snack = L10n.tr("Localizable", "diary.snack", fallback: "Snack")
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
  internal enum Questionnaire {
    /// Age
    internal static let age = L10n.tr("Localizable", "questionnaire.age", fallback: "Age")
    /// Save error
    internal static let alert = L10n.tr("Localizable", "questionnaire.alert", fallback: "Save error")
    /// Height
    internal static let height = L10n.tr("Localizable", "questionnaire.height", fallback: "Height")
    /// Weight
    internal static let weight = L10n.tr("Localizable", "questionnaire.weight", fallback: "Weight")
    /// year
    internal static let year1 = L10n.tr("Localizable", "questionnaire.year1", fallback: "year")
    /// years
    internal static let year2 = L10n.tr("Localizable", "questionnaire.year2", fallback: "years")
    /// years
    internal static let years = L10n.tr("Localizable", "questionnaire.years", fallback: "years")
    internal enum Button {
      /// Next
      internal static let next = L10n.tr("Localizable", "questionnaire.button.next", fallback: "Next")
    }
    internal enum Goal {
      /// At this pace, you'll reach your goal in about %@ (%@ kg per week)
      internal static func timelineBanner(_ p1: Any, _ p2: Any) -> String {
        return L10n.tr("Localizable", "questionnaire.goal.timelineBanner", String(describing: p1), String(describing: p2), fallback: "At this pace, you'll reach your goal in about %@ (%@ kg per week)")
      }
      internal enum Week {
        /// weeks
        internal static let few = L10n.tr("Localizable", "questionnaire.goal.week.few", fallback: "weeks")
        /// weeks
        internal static let many = L10n.tr("Localizable", "questionnaire.goal.week.many", fallback: "weeks")
        /// week
        internal static let one = L10n.tr("Localizable", "questionnaire.goal.week.one", fallback: "week")
      }
    }
    internal enum Height {
      /// cm
      internal static let unit = L10n.tr("Localizable", "questionnaire.height.unit", fallback: "cm")
    }
    internal enum Subtitle {
      /// Affects daily energy expenditure
      internal static let activity = L10n.tr("Localizable", "questionnaire.subtitle.activity", fallback: "Affects daily energy expenditure")
      /// You can change it later in your profile
      internal static let body = L10n.tr("Localizable", "questionnaire.subtitle.body", fallback: "You can change it later in your profile")
      /// We’ll determine a calorie deficit or surplus for you
      internal static let target = L10n.tr("Localizable", "questionnaire.subtitle.target", fallback: "We’ll determine a calorie deficit or surplus for you")
      /// DESIRED WEIGHT
      internal static let weight = L10n.tr("Localizable", "questionnaire.subtitle.weight", fallback: "DESIRED WEIGHT")
      internal enum Calorie {
        /// It is needed for the formula used to calculate the calorie norm
        internal static let norm = L10n.tr("Localizable", "questionnaire.subtitle.calorie.norm", fallback: "It is needed for the formula used to calculate the calorie norm")
      }
    }
    internal enum Title {
      /// Activity level
      internal static let activity = L10n.tr("Localizable", "questionnaire.title.activity", fallback: "Activity level")
      /// Body measurements
      internal static let body = L10n.tr("Localizable", "questionnaire.title.body", fallback: "Body measurements")
      /// Calculate the norm
      internal static let button = L10n.tr("Localizable", "questionnaire.title.button", fallback: "Calculate the norm")
      /// Your goal
      internal static let target = L10n.tr("Localizable", "questionnaire.title.target", fallback: "Your goal")
      internal enum Your {
        /// Your gender
        internal static let gender = L10n.tr("Localizable", "questionnaire.title.your.gender", fallback: "Your gender")
      }
    }
    internal enum Weight {
      /// kg
      internal static let unit = L10n.tr("Localizable", "questionnaire.weight.unit", fallback: "kg")
    }
  }
  internal enum Result {
    /// Carbohydrates
    internal static let carbohydrates = L10n.tr("Localizable", "result.carbohydrates", fallback: "Carbohydrates")
    /// Fats
    internal static let fats = L10n.tr("Localizable", "result.fats", fallback: "Fats")
    /// Proteins
    internal static let proteins = L10n.tr("Localizable", "result.proteins", fallback: "Proteins")
    /// Calculated using the Mifflin-St Jeor formula
    internal static let subtitle = L10n.tr("Localizable", "result.subtitle", fallback: "Calculated using the Mifflin-St Jeor formula")
    /// Your quota is ready
    internal static let title = L10n.tr("Localizable", "result.title", fallback: "Your quota is ready")
    internal enum Macros {
      /// %d g
      internal static func grams(_ p1: Int) -> String {
        return L10n.tr("Localizable", "result.macros.grams", p1, fallback: "%d g")
      }
    }
    internal enum Subtitle {
      /// The app does not replace a consultation with a doctor
      internal static let button = L10n.tr("Localizable", "result.subtitle.button", fallback: "The app does not replace a consultation with a doctor")
      /// KCAL PER DAY
      internal static let colorie = L10n.tr("Localizable", "result.subtitle.colorie", fallback: "KCAL PER DAY")
    }
    internal enum Title {
      /// Start a diary
      internal static let button = L10n.tr("Localizable", "result.title.button", fallback: "Start a diary")
    }
    internal enum Water {
      /// Water — %@ L per day
      internal static func daily(_ p1: Any) -> String {
        return L10n.tr("Localizable", "result.water.daily", String(describing: p1), fallback: "Water — %@ L per day")
      }
      /// ≈ %d %@ of 250 ml
      internal static func glasses(_ p1: Int, _ p2: Any) -> String {
        return L10n.tr("Localizable", "result.water.glasses", p1, String(describing: p2), fallback: "≈ %d %@ of 250 ml")
      }
      internal enum Glass {
        /// glasses
        internal static let few = L10n.tr("Localizable", "result.water.glass.few", fallback: "glasses")
        /// glasses
        internal static let many = L10n.tr("Localizable", "result.water.glass.many", fallback: "glasses")
        /// glass
        internal static let one = L10n.tr("Localizable", "result.water.glass.one", fallback: "glass")
      }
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
  internal enum Today {
    /// kcal
    internal static let calories = L10n.tr("Localizable", "today.calories", fallback: "kcal")
    internal enum Add {
      /// Add product
      internal static let product = L10n.tr("Localizable", "today.add.product", fallback: "Add product")
    }
    internal enum Alert {
      /// Loading error
      internal static let name = L10n.tr("Localizable", "today.alert.name", fallback: "Loading error")
    }
    internal enum Calories {
      /// Goal: %@ kcal
      internal static func norm(_ p1: Any) -> String {
        return L10n.tr("Localizable", "today.calories.norm", String(describing: p1), fallback: "Goal: %@ kcal")
      }
      /// of %@ kcal
      internal static func outOf(_ p1: Any) -> String {
        return L10n.tr("Localizable", "today.calories.outOf", String(describing: p1), fallback: "of %@ kcal")
      }
      /// LEFT
      internal static let remaining = L10n.tr("Localizable", "today.calories.remaining", fallback: "LEFT")
    }
    internal enum Day {
      /// The day is empty so far
      internal static let empty = L10n.tr("Localizable", "today.day.empty", fallback: "The day is empty so far")
    }
    internal enum Macros {
      /// %d / %d g
      internal static func progress(_ p1: Int, _ p2: Int) -> String {
        return L10n.tr("Localizable", "today.macros.progress", p1, p2, fallback: "%d / %d g")
      }
    }
    internal enum Meal {
      /// %d kcal
      internal static func calories(_ p1: Int) -> String {
        return L10n.tr("Localizable", "today.meal.calories", p1, fallback: "%d kcal")
      }
    }
    internal enum Subtitle {
      internal enum Day {
        /// Scan a barcode, take a photo of a dish, or search for a product by name
        internal static let empty = L10n.tr("Localizable", "today.subtitle.day.empty", fallback: "Scan a barcode, take a photo of a dish, or search for a product by name")
      }
    }
    internal enum Title {
      /// Today
      internal static let today = L10n.tr("Localizable", "today.title.today", fallback: "Today")
      /// Tomorrow
      internal static let tomorrow = L10n.tr("Localizable", "today.title.tomorrow", fallback: "Tomorrow")
      /// Yesterday
      internal static let yesterday = L10n.tr("Localizable", "today.title.yesterday", fallback: "Yesterday")
    }
  }
  internal enum UserProfile {
    /// Exercise 6–7 days a week
    internal static let exercise = L10n.tr("Localizable", "userProfile.exercise", fallback: "Exercise 6–7 days a week")
    /// Dial
    internal static let gain = L10n.tr("Localizable", "userProfile.gain", fallback: "Dial")
    /// High
    internal static let high = L10n.tr("Localizable", "userProfile.high", fallback: "High")
    /// Light activity
    internal static let light = L10n.tr("Localizable", "userProfile.light", fallback: "Light activity")
    /// Lose weight
    internal static let lose = L10n.tr("Localizable", "userProfile.lose", fallback: "Lose weight")
    /// Support
    internal static let maintain = L10n.tr("Localizable", "userProfile.maintain", fallback: "Support")
    /// Moderate
    internal static let moderate = L10n.tr("Localizable", "userProfile.moderate", fallback: "Moderate")
    /// Sedentary
    internal static let sedentary = L10n.tr("Localizable", "userProfile.sedentary", fallback: "Sedentary")
    /// Walking, 1–3 workouts per week
    internal static let walking = L10n.tr("Localizable", "userProfile.walking", fallback: "Walking, 1–3 workouts per week")
    /// 3–5 workouts per week
    internal static let workouts = L10n.tr("Localizable", "userProfile.workouts", fallback: "3–5 workouts per week")
    internal enum Gender {
      /// Female
      internal static let female = L10n.tr("Localizable", "userProfile.gender.female", fallback: "Female")
      /// Male
      internal static let male = L10n.tr("Localizable", "userProfile.gender.male", fallback: "Male")
    }
    internal enum Little {
      /// Office, little movement
      internal static let movement = L10n.tr("Localizable", "userProfile.little.movement", fallback: "Office, little movement")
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
