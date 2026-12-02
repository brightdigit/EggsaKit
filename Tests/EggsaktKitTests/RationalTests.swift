import Testing

@testable import EggsaktKit

@Suite("Rational")
struct RationalTests {
  @Test("reduces to lowest terms on init")
  func reducesOnInit() {
    let half = Rational(2, 4)
    #expect(half.numerator == 1)
    #expect(half.denominator == 2)
    #expect(Rational(2, 4) == Rational(1, 2))
  }

  @Test("keeps the denominator positive")
  func normalizesSign() {
    #expect(Rational(1, -2) == Rational(-1, 2))
    #expect(Rational(-1, -2) == Rational(1, 2))
    #expect(Rational(1, -2).denominator == 2)
  }

  @Test("zero has one canonical form")
  func canonicalZero() {
    #expect(Rational(0, 5) == Rational.zero)
    #expect(Rational(0, -7).denominator == 1)
  }

  @Test("equal values hash equally")
  func hashing() {
    let set: Set<Rational> = [Rational(1, 2), Rational(2, 4), Rational(-3, -6)]
    #expect(set.count == 1)
  }

  @Test("integer literals")
  func integerLiteral() {
    let three: Rational = 3
    #expect(three == Rational(3, 1))
    #expect(three.isInteger)
  }

  @Test(
    "arithmetic",
    arguments: [
      (Rational(1, 3) + Rational(1, 6), Rational(1, 2)),
      (Rational(1, 2) - Rational(1, 3), Rational(1, 6)),
      (Rational(2, 3) * Rational(3, 4), Rational(1, 2)),
      (Rational(1, 2) / Rational(1, 4), Rational(2)),
      (-Rational(1, 2), Rational(-1, 2)),
      (Rational(1, 2) - Rational(1, 2), Rational.zero),
    ]
  )
  func arithmetic(result: Rational, expected: Rational) {
    #expect(result == expected)
  }

  @Test("compound assignment")
  func compoundAssignment() {
    var sum: Rational = 0
    for k in 1...4 { sum += Rational(1, k * (k + 1)) }  // telescopes to 1 - 1/5
    #expect(sum == Rational(4, 5))
  }

  @Test("ordering")
  func ordering() {
    #expect(Rational(1, 3) < Rational(1, 2))
    #expect(Rational(-1, 2) < Rational(1, 3))
    #expect([Rational(1, 2), Rational(-1), Rational(1, 3)].sorted() == [-1, Rational(1, 3), Rational(1, 2)])
  }

  @Test("cross-reduces before multiplying, so large values don't overflow")
  func crossReduction() {
    #expect(Rational(Int.max, 2) * Rational(2, Int.max) == 1)
    #expect(Rational(1, Int.max) + Rational(1, Int.max) == Rational(2, Int.max))
  }

  @Test("reciprocal")
  func reciprocal() {
    #expect(Rational(-2, 3).reciprocal == Rational(-3, 2))
  }

  @Test("description")
  func description() {
    #expect(Rational(3).description == "3")
    #expect(Rational(-2, 4).description == "-1/2")
  }
}
