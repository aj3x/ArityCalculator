/*
 * Copyright (C) 2006-2009 Mihai Preda.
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

/// Extended mathematical functions not provided by Swift's standard library.
/// Implemented as an enum with static methods (namespace pattern).
enum MoreMath {
    private static let LOG2E = 1.4426950408889634074

    // MARK: - Hyperbolic Inverse Functions

    /// Inverse hyperbolic sine
    static func asinh(_ x: Double) -> Double {
        return (x < 0) ? -asinh(-x) : log(x + x + 1 / (sqrt(x * x + 1) + x))
    }

    /// Inverse hyperbolic cosine
    static func acosh(_ x: Double) -> Double {
        return log(x + x - 1 / (sqrt(x * x - 1) + x))
    }

    /// Inverse hyperbolic tangent
    static func atanh(_ x: Double) -> Double {
        return (x < 0) ? -atanh(-x) : 0.5 * log(1.0 + (x + x) / (1 - x))
    }

    // MARK: - Utility Functions

    /// Truncate toward zero
    static func trunc(_ x: Double) -> Double {
        return x >= 0 ? floor(x) : ceil(x)
    }

    /// Greatest common divisor
    static func gcd(_ x: Double, _ y: Double) -> Double {
        if x.isNaN || y.isNaN || x.isInfinite || y.isInfinite {
            return Double.nan
        }
        var a = abs(x)
        var b = abs(y)
        while a < b * 1e15 {
            let save = b
            b = a.truncatingRemainder(dividingBy: b)
            a = save
        }
        return a
    }

    // MARK: - Gamma Function

    /// Gamma function coefficients
    static let GAMMA: [Double] = [
        57.156235665862923517,
        -59.597960355475491248,
        14.136097974741747174,
        -0.49191381609762019978,
        0.33994649984811888699e-4,
        0.46523628927048575665e-4,
        -0.98374475304879564677e-4,
        0.15808870322491248884e-3,
        -0.21026444172410488319e-3,
        0.21743961811521264320e-3,
        -0.16431810653676389022e-3,
        0.84418223983852743293e-4,
        -0.26190838401581408670e-4,
        0.36899182659531622704e-5
    ]

    /// Log gamma function
    static func lgamma(_ x: Double) -> Double {
        let tmp = x + 5.2421875  // == 607/128. + .5
        var sum = 0.99999999999999709182
        var xVar = x
        for i in 0..<GAMMA.count {
            xVar += 1
            sum += GAMMA[i] / xVar
        }

        return 0.9189385332046727418  // LN_SQRT2PI, ln(sqrt(2*pi))
            + log(sum)
            + (tmp - 4.7421875) * log(tmp) - tmp
    }

    // MARK: - Factorial Function

    /// Precomputed factorial values for performance
    static let FACT: [Double] = [
        1.0,
        40320.0,
        2.0922789888E13,
        6.204484017332394E23,
        2.631308369336935E35,
        8.159152832478977E47,
        1.2413915592536073E61,
        7.109985878048635E74,
        1.2688693218588417E89,
        6.1234458376886085E103,
        7.156945704626381E118,
        1.8548264225739844E134,
        9.916779348709496E149,
        1.0299016745145628E166,
        1.974506857221074E182,
        6.689502913449127E198,
        3.856204823625804E215,
        3.659042881952549E232,
        5.5502938327393044E249,
        1.3113358856834524E267,
        4.7147236359920616E284,
        2.5260757449731984E302
    ]

    /// Factorial function
    static func factorial(_ x: Double) -> Double {
        if x < 0 {
            return Double.nan
        }
        if x <= 170 {
            if floor(x) == x {
                var n = Int(x)
                var extra = x
                switch n & 7 {
                case 7: extra *= (x - 1); fallthrough
                case 6: extra *= (x - 2); fallthrough
                case 5: extra *= (x - 3); fallthrough
                case 4: extra *= (x - 4); fallthrough
                case 3: extra *= (x - 5); fallthrough
                case 2: extra *= (x - 6); fallthrough
                case 1: return FACT[n >> 3] * extra
                case 0: return FACT[n >> 3]
                default: break
                }
            }
        }
        return exp(lgamma(x))
    }

    // MARK: - Combinatorial Functions

    /// Combinations C(n,k)
    static func combinations(_ n: Double, _ k: Double) -> Double {
        if n < 0 || k < 0 { return Double.nan }
        if n < k { return 0 }
        if floor(n) == n && floor(k) == k {
            let kOpt = min(k, n - k)
            if n <= 170 && 12 < kOpt && kOpt <= 170 {
                return factorial(n) / factorial(kOpt) / factorial(n - kOpt)
            } else {
                var r = 1.0
                let diff = n - kOpt
                var i = kOpt
                while i > 0.5 && r < Double.infinity {
                    r *= (diff + i) / i
                    i -= 1
                }
                return r
            }
        } else {
            return exp(lgamma(n) - lgamma(k) - lgamma(n - k))
        }
    }

    /// Permutations P(n,k)
    static func permutations(_ n: Double, _ k: Double) -> Double {
        if n < 0 || k < 0 { return Double.nan }
        if n < k { return 0 }
        if floor(n) == n && floor(k) == k {
            if n <= 170 && 10 < k && k <= 170 {
                return factorial(n) / factorial(n - k)
            } else {
                var r = 1.0
                let limit = n - k + 0.5
                var i = n
                while i > limit && r < Double.infinity {
                    r *= i
                    i -= 1
                }
                return r
            }
        } else {
            return exp(lgamma(n) - lgamma(n - k))
        }
    }

    // MARK: - Logarithms

    /// Base-2 logarithm
    static func log2(_ x: Double) -> Double {
        return log(x) * LOG2E
    }

    /// Integer part of log10
    static func intLog10(_ x: Double) -> Int {
        return Int(floor(Foundation.log10(x)))
    }

    /// 10^exp as Double
    static func intExp10(_ exp: Int) -> Double {
        return pow(10.0, Double(exp))
    }

    // MARK: - Trigonometric Functions with Pi Multiple Optimization

    /// Check if x is a multiple of pi
    private static func isPiMultiple(_ x: Double) -> Bool {
        let d = x / Double.pi
        return d == floor(d)
    }

    /// Sine with optimization for pi multiples
    static func sin(_ x: Double) -> Double {
        return isPiMultiple(x) ? 0 : Foundation.sin(x)
    }

    /// Cosine with optimization for pi/2 multiples
    static func cos(_ x: Double) -> Double {
        return isPiMultiple(x - Double.pi / 2) ? 0 : Foundation.cos(x)
    }

    /// Tangent with optimization for pi multiples
    static func tan(_ x: Double) -> Double {
        return isPiMultiple(x) ? 0 : Foundation.tan(x)
    }
}
