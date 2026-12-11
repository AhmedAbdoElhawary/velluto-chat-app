public enum Email {
    /// loose on purpose, the emailed code is the real check
    public static func isValid(_ input: String) -> Bool {
        input.wholeMatch(of: /[^@\s]+@[^@\s]+\.[^@\s]+/) != nil
    }
}
