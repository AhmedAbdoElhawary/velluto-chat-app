public enum Password {
    public static let minLength = 8

    public static func isValid(_ input: String) -> Bool {
        input.count >= minLength
    }
}
