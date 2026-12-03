//
//  ConstantConvertible.swift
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

/// A numeric type a `Constant` converts to: `Int`, `Double`, `Float`.
///
/// Two ways in, like the standard library's integer conversions:
/// `init(exactly:)` succeeds only when no information is lost, and
/// `init(_:rounding:)` rounds. Both throw a `ConversionError` naming the
/// problem instead of returning NaN or `nil`.
internal protocol ConstantConvertible {
  /// The constant, exactly.
  init(exactly constant: some Constant) throws(ConversionError)

  /// The constant rounded with `rule`.
  init(_ constant: some Constant, rounding rule: FloatingPointRoundingRule)
    throws(ConversionError)
}
