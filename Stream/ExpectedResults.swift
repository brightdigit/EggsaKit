// Stream scratch file: Result Builder Insanity, Wed Dec 2, 2026.
//
// SwiftPM doesn't compile this file: it sits outside Sources/ and Tests/.
// During the stream, copy each block into Tests/EggsaKitTests/ once the types
// it uses exist, and watch it go green.
//
// The API here is the plan, not a promise: rename freely while coding live.

import Testing

@testable import EggsaKit

// MARK: - Step 1: Rational
//
// Two edge cases CodeRabbit raised on the prep PR (#1); worth knowing about
// when writing Rational live, fine to leave as known gaps.

@Test("2/4 reduces to 1/2")
func rationalReduces() {
  #expect(Rational(2, 4) == Rational(1, 2))
  #expect(Rational(1, -2) == Rational(-1, 2))
  #expect(Rational(1, 3) + Rational(1, 6) == Rational(1, 2))
}

@Test("comparing large fractions doesn't overflow")
func rationalComparesLargeValues() {
  // Naive cross-multiplication traps: Int.max * 2 overflows.
  let large = Rational(Int.max, 2)
  #expect(!(large < large))
}

@Test("Int.min boundary pairs that have representable results")
func rationalIntMinBoundaries() {
  // gcd(Int.min, Int.min) is 2^63, which doesn't fit in Int.
  #expect(Rational(0, Int.min) == Rational(0))
  #expect(Rational(Int.min, Int.min) == Rational(1))
}

// MARK: - Step 2: Atom, with the smart constructor that pulls out squares

@Test("√8 == 2·√2")
func sqrtPullsOutSquares() {
  #expect(Value.sqrt(8) == 2 * Value.sqrt(2))
}

// MARK: - Step 3: Term and Value, + and ×

@Test("π + 2π == 3π")
func likeTermsCombine() {
  #expect(Value.pi + 2 * Value.pi == 3 * Value.pi)
}

@Test("√2 − √2 == 0")
func zeroCoefficientsDrop() {
  #expect(Value.sqrt(2) - Value.sqrt(2) == 0)
}

@Test("i · i == −1")
func iSquared() {
  #expect(Value.i * Value.i == -1)
}

@Test("√2 · √2 == 2")
func rootSquared() {
  #expect(Value.sqrt(2) * Value.sqrt(2) == 2)
}

@Test("1/3 + 1/6 == 1/2")
func rationalsStillReduce() {
  #expect(Value(Rational(1, 3)) + Value(Rational(1, 6)) == Value(Rational(1, 2)))
}

// MARK: - Step 4: the builders

@Test("Sum and Product")
func builders() {
  let value = Sum {
    Rational(1, 3)
    Product {
      2
      Atom.pi
    }
    Value.sqrt(8)
  }
  #expect(value == Value(Rational(1, 3)) + 2 * Value.pi + 2 * Value.sqrt(2))
}

@Test("buildArray: partial Basel sum")
func baselPartialSum() {
  let value = Sum {
    for k in 1...5 {
      Rational(1, k * k)
    }
  }
  #expect(value == Value(Rational(5269, 3600)))  // π²/6 ≈ 1.6449; Int overflows past n ≈ 20
}

@Test("buildOptional / buildEither")
func conditionals() {
  let includePi = true
  let value = Sum {
    1
    if includePi {
      Atom.pi
    } else {
      Atom.e
    }
  }
  #expect(value == 1 + Value.pi)
}

// MARK: - Option 5: chat picks the expressions
//
// Run these after the dry run. Mark each that fails as a known gap to explain on
// stream, not to debug live.

@Test(
  "chat expressions",
  arguments: [
    ("√12 · √3", Value.sqrt(12) * Value.sqrt(3), Value(6)),
    ("i⁴", Value.i * Value.i * Value.i * Value.i, Value(1)),
    ("(1 + √2)²", (1 + Value.sqrt(2)) * (1 + Value.sqrt(2)), 3 + 2 * Value.sqrt(2)),
    ("π − π", Value.pi - Value.pi, Value(0)),
    ("√2 · √8", Value.sqrt(2) * Value.sqrt(8), Value(4)),
    ("e · e", Value.e * Value.e, Value.e * Value.e),  // stays e²; check it prints that way
    ("0 · π", 0 * Value.pi, Value(0)),
    ("(π + 1)²", (Value.pi + 1) * (Value.pi + 1), Value.pi * Value.pi + 2 * Value.pi + 1),
  ]
)
func chatExpressions(label: String, result: Value, expected: Value) {
  #expect(result == expected, "\(label)")
}

// Known gaps, expected to fail without extra work:
//   1/(1 + √2) == √2 − 1   needs division by a Value (rationalising with the conjugate)
//   √(−4) == 2i            needs Value.sqrt to accept negatives and emit i
