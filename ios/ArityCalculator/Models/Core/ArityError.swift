/*
 * Copyright (C) 2007-2009 Mihai Preda.
 * Swift port Copyright (C) 2026.
 *
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *      http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */

import Foundation

/// Errors that can occur during expression compilation and evaluation.
/// Combines ArityException, SyntaxException, and IsComplexException from the Java version.
public enum ArityError: Error, LocalizedError, Equatable {
    /// Wrong number of arguments provided to a function
    case wrongArity(expected: Int, got: Int)

    /// Syntax error in expression
    case syntaxError(message: String, expression: String, position: Int)

    /// Result is complex when real was expected (used internally)
    case complexResult

    /// Division by zero
    case divisionByZero

    /// Invalid function name or operation
    case invalidFunction(name: String)

    /// General evaluation error
    case evaluationError(message: String)

    /// Unsupported arity (too many arguments)
    case unsupportedArity(Int)

    /// User-friendly error description
    public var errorDescription: String? {
        switch self {
        case .wrongArity(let expected, let got):
            return "Expected \(expected) argument\(expected == 1 ? "" : "s"), got \(got)"

        case .syntaxError(let message, let expression, let position):
            return "Syntax error: \(message) in '\(expression)' at position \(position)"

        case .complexResult:
            return "Result is complex (has imaginary component)"

        case .divisionByZero:
            return "Division by zero"

        case .invalidFunction(let name):
            return "Invalid function: \(name)"

        case .evaluationError(let message):
            return "Evaluation error: \(message)"

        case .unsupportedArity(let arity):
            return "Unsupported number of arguments: \(arity)"
        }
    }

    /// Short error message for display
    public var shortMessage: String {
        switch self {
        case .wrongArity:
            return "Wrong number of arguments"

        case .syntaxError(let message, _, _):
            return message

        case .complexResult:
            return "Complex result"

        case .divisionByZero:
            return "Division by zero"

        case .invalidFunction(let name):
            return "Invalid function: \(name)"

        case .evaluationError(let message):
            return message

        case .unsupportedArity:
            return "Too many arguments"
        }
    }
}

// MARK: - Convenience Initializers

extension ArityError {
    /// Create a syntax error with just a message (position defaults to 0)
    static func syntax(_ message: String, in expression: String = "", at position: Int = 0) -> ArityError {
        return .syntaxError(message: message, expression: expression, position: position)
    }

    /// Create an arity error with just the number of arguments received
    static func arity(_ nArgs: Int) -> ArityError {
        return .evaluationError(message: "Didn't expect \(nArgs) arguments")
    }
}
