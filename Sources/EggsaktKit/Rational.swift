/// An exact fraction, always stored in lowest terms with a positive denominator.
///
/// `Rational(2, 4)` and `Rational(1, 2)` are the same value, so `==` and hashing
/// are plain field comparisons. This is the canonical-form idea the rest of
/// EggsaktKit builds on.
///
/// Backed by `Int`. Every operation is overflow-checked and traps with a clear
/// message instead of wrapping; a `BigInt`-backed version comes later.
public struct Rational: Hashable, Sendable {
  public let numerator: Int
  /// Always greater than zero.
  public let denominator: Int

  /// Creates `numerator / denominator`, reduced to lowest terms.
  ///
  /// - Precondition: `denominator != 0`.
  public init(_ numerator: Int, _ denominator: Int = 1) {
    precondition(denominator != 0, "Rational: denominator is zero")
    let divisor = Self.gcd(numerator, denominator)
    var num = numerator / divisor
    var den = denominator / divisor
    if den < 0 {
      num = Self.checked(num.multipliedReportingOverflow(by: -1), "negation")
      den = Self.checked(den.multipliedReportingOverflow(by: -1), "negation")
    }
    self.numerator = num
    self.denominator = den
  }

  public static let zero = Rational(0)
  public static let one = Rational(1)

  public var isZero: Bool { numerator == 0 }
  public var isInteger: Bool { denominator == 1 }

  /// `1 / self`.
  ///
  /// - Precondition: `self` is not zero.
  public var reciprocal: Rational {
    precondition(!isZero, "Rational: reciprocal of zero")
    return Rational(denominator, numerator)
  }
}

// MARK: - Arithmetic

extension Rational {
  public static prefix func - (value: Rational) -> Rational {
    Rational(checked(value.numerator.multipliedReportingOverflow(by: -1), "negation"), value.denominator)
  }

  public static func + (lhs: Rational, rhs: Rational) -> Rational {
    // Use the lcm of the denominators to keep intermediates small.
    let divisor = gcd(lhs.denominator, rhs.denominator)
    let lhsScale = rhs.denominator / divisor
    let rhsScale = lhs.denominator / divisor
    let left = checked(lhs.numerator.multipliedReportingOverflow(by: lhsScale), "+")
    let right = checked(rhs.numerator.multipliedReportingOverflow(by: rhsScale), "+")
    return Rational(
      checked(left.addingReportingOverflow(right), "+"),
      checked(lhs.denominator.multipliedReportingOverflow(by: lhsScale), "+")
    )
  }

  public static func - (lhs: Rational, rhs: Rational) -> Rational {
    lhs + -rhs
  }

  public static func * (lhs: Rational, rhs: Rational) -> Rational {
    // Cross-reduce first so (a/b)·(b/a) never overflows on the way to 1.
    let first = gcd(lhs.numerator, rhs.denominator)
    let second = gcd(rhs.numerator, lhs.denominator)
    return Rational(
      checked((lhs.numerator / first).multipliedReportingOverflow(by: rhs.numerator / second), "*"),
      checked((lhs.denominator / second).multipliedReportingOverflow(by: rhs.denominator / first), "*")
    )
  }

  /// - Precondition: `rhs` is not zero.
  public static func / (lhs: Rational, rhs: Rational) -> Rational {
    precondition(!rhs.isZero, "Rational: division by zero")
    return lhs * rhs.reciprocal
  }

  public static func += (lhs: inout Rational, rhs: Rational) { lhs = lhs + rhs }
  public static func -= (lhs: inout Rational, rhs: Rational) { lhs = lhs - rhs }
  public static func *= (lhs: inout Rational, rhs: Rational) { lhs = lhs * rhs }
  public static func /= (lhs: inout Rational, rhs: Rational) { lhs = lhs / rhs }
}

// MARK: - Conformances

extension Rational: Comparable {
  public static func < (lhs: Rational, rhs: Rational) -> Bool {
    // Denominators are positive, so cross-multiplying keeps the order.
    let left = checked(lhs.numerator.multipliedReportingOverflow(by: rhs.denominator), "<")
    let right = checked(rhs.numerator.multipliedReportingOverflow(by: lhs.denominator), "<")
    return left < right
  }
}

extension Rational: ExpressibleByIntegerLiteral {
  public init(integerLiteral value: Int) {
    self.init(value)
  }
}

extension Rational: CustomStringConvertible {
  /// `"3"` for integers, `"-1/2"` otherwise.
  public var description: String {
    isInteger ? "\(numerator)" : "\(numerator)/\(denominator)"
  }
}

// MARK: - Helpers

extension Rational {
  /// Greatest common divisor, always positive, with `gcd(0, 0) == 1` so it is
  /// always safe to divide by.
  static func gcd(_ lhs: Int, _ rhs: Int) -> Int {
    var a = lhs.magnitude
    var b = rhs.magnitude
    while b != 0 {
      (a, b) = (b, a % b)
    }
    guard a != 0 else { return 1 }
    precondition(a <= UInt(Int.max), "Rational: gcd overflow")
    return Int(a)
  }

  static func checked(_ result: (partialValue: Int, overflow: Bool), _ operation: String) -> Int {
    precondition(!result.overflow, "Rational: Int overflow in \(operation); BigInt support comes later")
    return result.partialValue
  }
}
