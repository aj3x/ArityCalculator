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

/// Stack for complex numbers stored as separate real and imaginary arrays.
/// Used during code generation for constant folding.
class DoubleStack {
    private var re: [Double] = []
    private var im: [Double] = []

    init() {
        re.reserveCapacity(8)
        im.reserveCapacity(8)
    }

    /// Clear the stack
    func clear() {
        re.removeAll(keepingCapacity: true)
        im.removeAll(keepingCapacity: true)
    }

    /// Push a complex number (real and imaginary parts)
    func push(_ a: Double, _ b: Double) {
        re.append(a)
        im.append(b)
    }

    /// Pop multiple elements from the stack
    func pop(_ cnt: Int) {
        guard cnt <= re.count else {
            fatalError("pop \(cnt) from \(re.count)")
        }
        re.removeLast(cnt)
        im.removeLast(cnt)
    }

    /// Pop one element from the stack
    func pop() {
        re.removeLast()
        im.removeLast()
    }

    /// Get the real parts as an array
    func getRe() -> [Double] {
        return re
    }

    /// Get the imaginary parts as an array (returns nil if all zeros)
    func getIm() -> [Double]? {
        for value in im {
            if value != 0 {
                return im
            }
        }
        return nil
    }

    /// Current size of the stack
    var size: Int {
        return re.count
    }
}
