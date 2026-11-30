public enum Username {
    public static let minLength = 3
    public static let maxLength = 20

    /// lowercased, so @Sofia and @sofia can't be two people
    public static func normalized(_ input: String) -> String {
        let allowed = input.lowercased().filter { ("a"..."z").contains($0) || ("0"..."9").contains($0) || $0 == "_" }
        return String(allowed.prefix(maxLength))
    }

    public static func isValid(_ input: String) -> Bool {
        normalized(input) == input && input.count >= minLength
    }
}
