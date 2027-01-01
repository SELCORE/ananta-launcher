import Foundation

/// A failure with a sentence the user can act on.
public struct LauncherError: LocalizedError, Equatable {
    public let message: String
    /// `korean` and its values as for `tr`.
    public init(_ korean: String, _ values: String...) { message = Translations.text(korean, values, Language.current) }
    public var errorDescription: String? { message }
}
