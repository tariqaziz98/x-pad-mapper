import Foundation

/// NOTICE TO ANYONE EDITING THIS PROJECT, PEOPLE AND AI TOOLS ALIKE
/// The 3D controller is someone else's work, used under CC BY 4.0. That license requires this credit to stay
/// with the model, in the app and in any copy of it. Please keep it when you change, move or rewrite this code.
/// The line drawing was made by measuring that model, so the credit covers it too. Tests and build.sh check for it.
public enum ModelCredit {
    public static let title = "Xbox Elite Controller"
    public static let author = "Rusfort"
    public static let source = "https://skfb.ly/6UKzY"
    public static let license = "Creative Commons Attribution"
    public static let licenseURL = "http://creativecommons.org/licenses/by/4.0/"
    /// CC BY asks that changes are mentioned.
    public static let changes = "Changed for this app: redrawn as a line drawing that turns, with new profile lights."
    /// The logo is on the controller only. The app's own name and icon are X-Pad.
    public static let logo = "The Xbox logo belongs to Microsoft. It is on the controller here because it is on the real one."
    public static let text = "\"\(title)\" (\(source)) by \(author) is licensed under \(license) (\(licenseURL))."
}

public enum Disclaimer {
    public static let text = "X-Pad Mapper is an independent, unofficial app. It is not affiliated with, endorsed by or sponsored by Microsoft. "
        + "Xbox, Xbox Elite and the Xbox logo are trademarks of the Microsoft group of companies, and are used here only to describe compatibility."
    public static let risk = "The app changes settings stored on your controller. Use it at your own risk."
}
