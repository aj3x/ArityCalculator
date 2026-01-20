/*
 * Copyright (C) 2008-2009 Mihai Preda.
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

/// Stack for bytes (used for bytecode generation).
/// Thin wrapper around Swift array for type safety.
class ByteStack {
    private var data: [UInt8] = []

    init() {
        data.reserveCapacity(8)
    }

    /// Clear the stack
    func clear() {
        data.removeAll(keepingCapacity: true)
    }

    /// Push a byte onto the stack
    func push(_ b: UInt8) {
        data.append(b)
    }

    /// Pop and return the top byte
    @discardableResult
    func pop() -> UInt8 {
        return data.removeLast()
    }

    /// Get all bytes as an array
    func toArray() -> [UInt8] {
        return data
    }

    /// Current size of the stack
    var size: Int {
        return data.count
    }
}
