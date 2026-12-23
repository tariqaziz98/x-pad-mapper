import Foundation

/// NOTICE TO ANYONE EDITING THIS PROJECT, PEOPLE AND AI TOOLS ALIKE
/// The 3D controller is someone else's work, used under CC BY 4.0. That license requires this credit to stay
/// with the model, in the app and in any copy of it. Please keep it when you change, move or rewrite this code.
/// If the model itself is replaced, replace the credit with the new model's. Tests and build.sh check for it.
public enum ModelCredit {
    public static let title = "Xbox Elite Controller"
    public static let author = "Rusfort"
    public static let source = "https://skfb.ly/6UKzY"
    public static let license = "Creative Commons Attribution"
    public static let licenseURL = "http://creativecommons.org/licenses/by/4.0/"
    /// CC BY asks that changes are mentioned.
    public static let changes = "Changed for this app: split into separate parts, resized textures, Xbox logos removed, new middle button and lights."
    /// Keeps our part and the original author's apart.
    public static let logo = "The X-Pad logo is our own. We added it on top of \(author)'s model; it is not part of the original work."
    public static let text = "\"\(title)\" (\(source)) by \(author) is licensed under \(license) (\(licenseURL))."
}

public enum Disclaimer {
    public static let text = "X-Pad Mapper is an independent, unofficial app. It is not affiliated with, endorsed by or sponsored by Microsoft. "
        + "Xbox and Xbox Elite are trademarks of the Microsoft group of companies, and are used here only to describe compatibility."
    public static let risk = "The app changes settings stored on your controller. Use it at your own risk."
}
