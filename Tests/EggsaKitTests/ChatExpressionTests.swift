//
//  ChatExpressionTests.swift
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

import Testing

@testable import EggsaKit

@Suite("Chat expressions")
internal struct ChatExpressionTests {
  @Test(
    "chat expressions",
    arguments: [
      ("√12 · √3", Value.sqrt(12) * Value.sqrt(3), Value(6)),
      ("i⁴", Value.i * Value.i * Value.i * Value.i, Value(1)),
      ("(1 + √2)²", (1 + Value.sqrt(2)) * (1 + Value.sqrt(2)), 3 + 2 * Value.sqrt(2)),
      ("π − π", Value.pi - Value.pi, Value(0)),
      ("√2 · √8", Value.sqrt(2) * Value.sqrt(8), Value(4)),
      ("e · e", Value.e * Value.e, Value.e * Value.e),
      ("0 · π", 0 * Value.pi, Value(0)),
      ("(π + 1)²", (Value.pi + 1) * (Value.pi + 1), Value.pi * Value.pi + 2 * Value.pi + 1),
      ("√−4", Value.sqrt(-4), 2 * Value.i),
    ]
  )
  internal func evaluates(label: String, result: Value, expected: Value) {
    #expect(result == expected, "\(label)")
  }
}
