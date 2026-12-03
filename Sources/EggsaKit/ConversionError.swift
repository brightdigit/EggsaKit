//
//  ConversionError.swift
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

/// Why a constant can't be converted to a numeric type.
internal enum ConversionError: Error, Equatable {
  /// The value has an imaginary part, like `i` or `1 + i`.
  case notReal
  /// The value has no exact fraction, like `π` or `√2`. Only from `exactly:`.
  case irrational
  /// The value is a fraction this type can't hold exactly, like `1/3` as a
  /// `Double` or `5/2` as an `Int`. Only from `exactly:`.
  case notRepresentable
  /// The value is too large in magnitude for this type.
  case outOfRange
  /// The value sits too close to a rounding boundary to decide within about
  /// 60 bits, like an unrecognized series that sums to exactly 2, rounded
  /// down. It may be exactly on the boundary.
  case precisionLimitReached
}
