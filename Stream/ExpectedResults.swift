// Stream scratch file: Result Builder Insanity, Wed Dec 2, 2026.
//
// SwiftPM doesn't compile this file: it sits outside Sources/ and Tests/.
// During the stream, copy each block into Tests/EggsaKitTests/ once the types
// it uses exist, and watch it go green.
//
// The API here is the plan, not a promise: rename freely while coding live.

import Testing

@testable import EggsaKit

// Steps 1–4 and the chat expressions now live in Tests/EggsaKitTests/.
//
// Known gap, expected to fail without extra work:
//   1/(1 + √2) == √2 − 1   needs division by a Value (rationalising with the conjugate)
