//
//  BuilderPlayground.swift
//  EggsaKit
//
//  Created by Leo Dion.
//  Copyright © 2026 BrightDigit.
//
//  Permission is hereby granted, free of charge, to any person
//  obtaining a copy of this software and associated documentation
//  files (the “Software”), to deal in the Software without
//  restriction, including without limitation the rights to use,
//  copy, modify, merge, publish, distribute, sublicense, and/or
//  sell copies of the Software, and to permit persons to whom the
//  Software is furnished to do so, subject to the following
//  conditions:
//
//  The above copyright notice and this permission notice shall be
//  included in all copies or substantial portions of the Software.
//
//  THE SOFTWARE IS PROVIDED “AS IS”, WITHOUT WARRANTY OF ANY KIND,
//  EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES
//  OF MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND
//  NONINFRINGEMENT. IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT
//  HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
//  WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
//  FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR
//  OTHER DEALINGS IN THE SOFTWARE.
//

#if canImport(Playgrounds)
  import Playgrounds

  #Playground("Builders") {
    let mixed = Sum {
      Rational(1, 3)
      Product {
        2
        Pi()
      }
      SquareRoot(8)
    }
    print("mixed:", mixed, (try? Double(mixed)) ?? .nan)

    let basel = Sum {
      for index in 1...5 {
        Rational(1, index * index)
      }
    }
    let baselFraction = (try? Rational(exactly: basel)).map { "\($0.numerator)/\($0.denominator)" }
    print("basel:", basel, baselFraction ?? "-")

    let includePi = true
    let conditional = Sum {
      1
      if includePi {
        Pi()
      } else {
        Euler()
      }
    }
    print("either:", conditional)

    let skipped = Product {
      3
      if !includePi {
        Pi()
      }
    }
    print("optional:", skipped, (try? Int(exactly: skipped)) ?? -1)

    print("empty:", Sum {}, Product {})

    print("φ:", GoldenRatio().value, (try? Double(GoldenRatio())) ?? .nan)

    let iSquared = Product {
      ImaginaryUnit()
      ImaginaryUnit()
    }
    print("i · i:", iSquared, (try? Double(iSquared)) ?? .nan)
    print("i:", Result { () throws(ConversionError) in try Double(ImaginaryUnit()) })
  }

  #Playground("Series and conversions") {
    print("π:", Pi().value, (try? Double(Pi())) ?? .nan, "vs", Double.pi)
    let threePi = Sum {
      Pi()
      Product {
        2
        Pi()
      }
    }
    print("π + 2π:", threePi)
    print("e:", Euler().value, (try? Double(Euler())) ?? .nan)
    print("series:", PowersOfHalf().value, (try? Double(PowersOfHalf())) ?? .nan)
    let twoSeries = Sum {
      PowersOfHalf()
      PowersOfHalf()
    }
    print("series + series:", twoSeries)

    print("π (BBP):", (try? Double(Pi(.bbp))) ?? .nan, "same atom:", Pi(.bbp) == Pi())
    print("Int(π):", (try? Int(Pi())) ?? 0, "up:", (try? Int(Pi(), rounding: .up)) ?? 0)
    let fiveHalves = Rational(5, 2)
    print(
      "Int(5/2):",
      (try? Int(fiveHalves)) ?? 0,
      "even:",
      (try? Int(fiveHalves, rounding: .toNearestOrEven)) ?? 0
    )
    print(
      "Int(exactly: 6/3):",
      (try? Int(exactly: Rational(6, 3))) ?? -1,
      "π:",
      (try? Int(exactly: Pi())) ?? -1
    )
    print(
      "Double(exactly: 3/4):",
      (try? Double(exactly: Rational(3, 4))) ?? .nan,
      "1/3:",
      (try? Double(exactly: Rational(1, 3))) ?? .nan
    )
    print("Float(e):", (try? Float(Euler())) ?? .nan)
    print("Int(exactly: π):", Result { () throws(ConversionError) in try Int(exactly: Pi()) })
    print(
      "Int(exactly: 5/2):",
      Result { () throws(ConversionError) in try Int(exactly: fiveHalves) }
    )
    print(
      "Double(exactly: 1/3):",
      Result { () throws(ConversionError) in try Double(exactly: Rational(1, 3)) }
    )
  }
#endif
