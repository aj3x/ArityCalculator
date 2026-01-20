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

/// A complex value, composed of the real part (re) and the imaginary part (im).
/// Implemented as a Swift struct with value semantics.
public struct Complex: Equatable, CustomStringConvertible, Codable {
    /// The real component
    public var re: Double

    /// The imaginary component
    public var im: Double

    /// Empty constructor, complex value 0
    public init() {
        self.re = 0
        self.im = 0
    }

    /// Constructor taking the real and imaginary components
    public init(re: Double, im: Double) {
        self.re = re
        self.im = im
    }

    /// Formats the real and imaginary part into a string
    public var description: String {
        return im == 0 ? "\(re)" : "(\(re), \(im))"
    }

    /// Returns the real part if the imaginary part is zero, otherwise returns NaN
    public func asReal() -> Double {
        return im == 0 ? re : Double.nan
    }

    /// Complex conjugate (negates imaginary)
    public func conjugate() -> Complex {
        return Complex(re: re, im: -im)
    }

    /// Negate, i.e. multiply with -1
    public func negate() -> Complex {
        return Complex(re: -re, im: -im)
    }

    /// True if this is infinite (and not a NaN)
    public func isInfinite() -> Bool {
        return (re.isInfinite || im.isInfinite) && !isNaN()
    }

    /// True if both the real and the imaginary parts are finite (not infinite and not NaN)
    public func isFinite() -> Bool {
        return !isInfinite() && !isNaN()
    }

    /// True if either real or imaginary is NaN
    public func isNaN() -> Bool {
        return re.isNaN || im.isNaN
    }

    /// Equatable conformance with NaN-aware comparison
    public static func == (lhs: Complex, rhs: Complex) -> Bool {
        return ((lhs.re == rhs.re) || (lhs.re.isNaN && rhs.re.isNaN)) &&
               ((lhs.im == rhs.im) || (lhs.im.isNaN && rhs.im.isNaN))
    }

    /// The argument (angle) in polar coordinates
    public func arg() -> Double {
        return atan2(im, re)
    }

    /// The absolute value (length in polar coordinates)
    public func abs() -> Double {
        let a = Swift.abs(re)
        let b = Swift.abs(im)
        if a == 0 || b == 0 {
            return a + b
        }
        let aGreater = a > b
        let q = aGreater ? b / a : a / b
        return (aGreater ? a : b) * sqrt(1 + q * q)
    }

    /// The absolute value squared (re^2 + im^2)
    public func abs2() -> Double {
        return re * re + im * im
    }

    // MARK: - Arithmetic Operations

    /// Addition
    public func add(_ o: Complex) -> Complex {
        let ulp = re.ulp
        var newRe = re + o.re
        var newIm = im + o.im
        // Hack for "1.1-1-.1" to avoid floating point errors
        if Swift.abs(newRe) < ulp * 1024 {
            newRe = 0
        }
        return Complex(re: newRe, im: newIm)
    }

    /// Subtraction
    public func sub(_ o: Complex) -> Complex {
        let ulp = re.ulp
        var newRe = re - o.re
        var newIm = im - o.im
        // Hack for "1.1-1-.1" to avoid floating point errors
        if Swift.abs(newRe) < ulp * 1024 {
            newRe = 0
        }
        return Complex(re: newRe, im: newIm)
    }

    /// Multiplication by a real number
    public func mul(_ o: Double) -> Complex {
        return Complex(re: re * o, im: im * o)
    }

    /// Multiplication
    public func mul(_ o: Complex) -> Complex {
        let a = re, b = im, c = o.re, d = o.im
        if b == 0 && d == 0 {
            return Complex(re: a * c, im: 0)
        }

        let mre = a * c - b * d
        let mim = a * d + b * c

        var result = Complex(re: mre, im: mim)
        if !result.isNaN() {
            return result
        }

        // Handle infinities
        var aNorm = a, bNorm = b
        if Complex(re: a, im: b).isInfinite() {
            let normalized = Complex(re: a, im: b).normalizeInfinity()
            aNorm = normalized.re
            bNorm = normalized.im
        }

        var cNorm = c, dNorm = d
        if o.isInfinite() {
            let normalized = Complex(re: c, im: d).normalizeInfinity()
            cNorm = normalized.re
            dNorm = normalized.im
        }

        if bNorm == 0 {
            if dNorm == 0 {
                return Complex(re: aNorm * cNorm, im: 0)
            }
            if cNorm == 0 {
                return Complex(re: 0, im: aNorm * dNorm)
            }
            return Complex(re: aNorm * cNorm, im: aNorm * dNorm)
        }

        if aNorm == 0 {
            if cNorm == 0 {
                return Complex(re: -bNorm * dNorm, im: 0)
            }
            if dNorm == 0 {
                return Complex(re: 0, im: bNorm * cNorm)
            }
            return Complex(re: -bNorm * dNorm, im: bNorm * cNorm)
        }

        if dNorm == 0 {
            return Complex(re: aNorm * cNorm, im: bNorm * cNorm)
        }
        if cNorm == 0 {
            return Complex(re: -bNorm * dNorm, im: aNorm * dNorm)
        }
        return result
    }

    /// Division
    public func div(_ o: Complex) -> Complex {
        let c = o.re, d = o.im
        if im == 0 && d == 0 {
            return Complex(re: re / c, im: 0)
        }
        if o.isInfinite() && isFinite() {
            return Complex(re: 0, im: 0)
        }
        if d == 0 {
            if re == 0 {
                return Complex(re: 0, im: im / c)
            }
            return Complex(re: re / c, im: im / c)
        }
        if c == 0 {
            return Complex(re: im / d, im: -re / d)
        }
        if Swift.abs(c) > Swift.abs(d) {
            let q = d / c
            let down = c + d * q
            return Complex(re: (re + im * q) / down, im: (im - re * q) / down)
        } else {
            let q = c / d
            let down = c * q + d
            return Complex(re: (re * q + im) / down, im: (im * q - re) / down)
        }
    }

    // MARK: - Advanced Math Functions

    /// Complex square root
    public func sqrt() -> Complex {
        if im == 0 {
            if re >= 0 {
                return Complex(re: Foundation.sqrt(re), im: 0)
            } else {
                return Complex(re: 0, im: Foundation.sqrt(-re))
            }
        } else {
            let t = Foundation.sqrt((Swift.abs(re) + abs()) / 2)
            if re >= 0 {
                return Complex(re: t, im: im / (t + t))
            } else {
                return Complex(re: Swift.abs(im) / (t + t), im: im >= 0 ? t : -t)
            }
        }
    }

    /// Complex modulo (integer division remainder)
    public func mod(_ o: Complex) -> Complex {
        let a = re, b = im
        if b == 0 && o.im == 0 {
            return Complex(re: a.truncatingRemainder(dividingBy: o.re), im: 0)
        }
        let divided = div(o)
        let rounded = Complex(re: divided.re.rounded(), im: divided.im.rounded())
        let multiplied = rounded.mul(o)
        return Complex(re: a - multiplied.re, im: b - multiplied.im)
    }

    /// Complex GCD, Greatest Common Denominator
    public func gcd(_ o: Complex) -> Complex {
        if im == 0 && o.im == 0 {
            return Complex(re: MoreMath.gcd(re, o.re), im: 0)
        }
        var x = self
        var y = o
        var xabs2 = x.abs2()
        var yabs2 = y.abs2()
        while xabs2 < yabs2 * 1e30 {
            let yRe = y.re, yIm = y.im
            y = x.mod(y)
            x = Complex(re: yRe, im: yIm)
            xabs2 = yabs2
            yabs2 = y.abs2()
        }
        // Normalize to positive & larger real
        if Swift.abs(x.re) < Swift.abs(x.im) {
            x = Complex(re: -x.im, im: x.re)
        }
        if x.re < 0 {
            x = x.negate()
        }
        return x
    }

    /// Complex natural logarithm
    public func log() -> Complex {
        if im == 0 && re >= 0 {
            return Complex(re: Foundation.log(re), im: 0)
        }
        let newIm = atan2(im, re)
        return Complex(re: Foundation.log(abs()), im: newIm)
    }

    /// Complex exponential
    public func exp() -> Complex {
        let expRe = Foundation.exp(re)
        if im == 0 {
            return Complex(re: expRe, im: 0)
        } else {
            return Complex(re: expRe * MoreMath.cos(im), im: expRe * MoreMath.sin(im))
        }
    }

    /// Complex square (x^2)
    public func square() -> Complex {
        return Complex(re: re * re - im * im, im: 2 * re * im)
    }

    /// Complex power (x^y == exp(y*log(x)))
    public func pow(_ y: Complex) -> Complex {
        if y.im == 0 {
            if y.re == 0 {
                // anything^0==1, including NaN^0 (!)
                return Complex(re: 1, im: 0)
            }
            if im == 0 {
                let res = Foundation.pow(re, y.re)
                if !res.isNaN {
                    return Complex(re: res, im: 0)
                }
            }
            if y.re == 2 {
                return square()
            }
            if y.re == 0.5 {
                return sqrt()
            }
            let p = Foundation.pow(abs2(), y.re / 2)
            let a = arg() * y.re
            return Complex(re: p * MoreMath.cos(a), im: p * MoreMath.sin(a))
        }
        if im == 0 && re > 0 {
            let a = Foundation.pow(re, y.re)
            let temp = Complex(re: 0, im: y.im * Foundation.log(re)).exp()
            return Complex(re: a * temp.re, im: a * temp.im)
        }
        let logged = log()
        let multiplied = Complex(re: y.re * logged.re - y.im * logged.im,
                                im: y.re * logged.im + y.im * logged.re)
        return multiplied.exp()
    }

    /// Complex lgamma (log Gamma)
    public func lgamma() -> Complex {
        var sumRe = 0.99999999999999709182
        var sumIm = 0.0
        var down = re * re + im * im
        var xplusk = re
        let GAMMA = MoreMath.GAMMA
        for k in 0..<GAMMA.count {
            xplusk += 1
            down += xplusk + xplusk - 1
            let cc = GAMMA[k]
            sumRe += cc * xplusk / down
            sumIm -= cc * im / down
        }

        let a = re + 0.5
        let tmpRe = re + 5.2421875
        let saveIm = im

        let logged = Complex(re: tmpRe, im: im).log()
        let termRe = a * logged.re - saveIm * logged.im + 0.9189385332046727418 - tmpRe
        let termIm = a * logged.im + saveIm * logged.re - saveIm

        let sumLogged = Complex(re: sumRe, im: sumIm).log()
        return Complex(re: sumLogged.re + termRe, im: sumLogged.im + termIm)
    }

    /// Complex factorial, based on lgamma()
    public func factorial() -> Complex {
        return im == 0 ? Complex(re: MoreMath.factorial(re), im: 0) : lgamma().exp()
    }

    // MARK: - Trigonometric Functions

    /// sin(a+ib) = sin(a)*cosh(b) + i*cos(a)*sinh(b)
    public func sin() -> Complex {
        return im == 0 ?
            Complex(re: MoreMath.sin(re), im: 0) :
            Complex(re: MoreMath.sin(re) * Foundation.cosh(im),
                   im: MoreMath.cos(re) * Foundation.sinh(im))
    }

    /// sinh(a+ib) = sinh(a)*cos(b) + i*cosh(a)*sin(b)
    public func sinh() -> Complex {
        return im == 0 ? Complex(re: Foundation.sinh(re), im: 0) : swap().sin().swap()
    }

    /// cos(a+ib) = cos(a)cosh(b) - i*sin(a)sinh(b)
    public func cos() -> Complex {
        return im == 0 ?
            Complex(re: MoreMath.cos(re), im: 0) :
            Complex(re: MoreMath.cos(re) * Foundation.cosh(im),
                   im: -MoreMath.sin(re) * Foundation.sinh(im))
    }

    /// cosh(a+ib) = cosh(a)cos(b) + i*sinh(a)sin(b)
    public func cosh() -> Complex {
        return im == 0 ? Complex(re: Foundation.cosh(re), im: 0) : swap().cos().conjugate()
    }

    /// tan(a+ib) = sin(2a)/(cos(2a)+cosh(2b)) + i*sinh(2b)/(cos(2a)+cosh(2b))
    public func tan() -> Complex {
        if im == 0 {
            return Complex(re: MoreMath.tan(re), im: 0)
        }
        let aa = re + re
        let bb = im + im
        let down = MoreMath.cos(aa) + Foundation.cosh(bb)
        return Complex(re: MoreMath.sin(aa) / down, im: Foundation.sinh(bb) / down)
    }

    /// tanh(a+ib) = sinh(2a)/(cosh(2a) + cos(2b)) + i*sin(2b)/(cosh(2a)+cos(2b))
    public func tanh() -> Complex {
        return im == 0 ? Complex(re: Foundation.tanh(re), im: 0) : swap().tan().swap()
    }

    // MARK: - Inverse Trigonometric Functions

    /// asin(x) = -i*log(sqrt(1-x^2)+ix)
    public func asin() -> Complex {
        if im == 0 && Swift.abs(re) <= 1 {
            return Complex(re: Foundation.asin(re), im: 0)
        }
        let saveA = re, saveB = im
        let sqrtPart = sqrt1z()
        let logged = Complex(re: sqrtPart.re - saveB, im: sqrtPart.im + saveA).log()
        return Complex(re: logged.im, im: -logged.re)
    }

    /// acos(x) = -i*log(x + i*sqrt(1-x^2))
    public func acos() -> Complex {
        if im == 0 && Swift.abs(re) <= 1 {
            return Complex(re: Foundation.acos(re), im: 0)
        }
        let saveA = re, saveB = im
        let sqrtPart = sqrt1z()
        let logged = Complex(re: saveA - sqrtPart.im, im: saveB + sqrtPart.re).log()
        return Complex(re: logged.im, im: -logged.re)
    }

    /// atan(x) = i/2 * log((i+x)/(i-x))
    public func atan() -> Complex {
        if im == 0 {
            return Complex(re: Foundation.atan(re), im: 0)
        }
        let a2 = re * re
        let b2 = im * im
        let down = a2 + b2 - im - im + 1
        let logged = Complex(re: -(a2 + b2 - 1) / down, im: -(re + re) / down).log()
        return Complex(re: -logged.im / 2, im: logged.re / 2)
    }

    /// asinh(x) = log(x+sqrt(x^2+1))
    public func asinh() -> Complex {
        if im == 0 {
            return Complex(re: MoreMath.asinh(re), im: 0)
        }
        let a = re, b = im
        let squared = Complex(re: re * re - im * im + 1, im: 2 * re * im).sqrt()
        return Complex(re: squared.re + a, im: squared.im + b).log()
    }

    /// acosh(x) = log(x+sqrt(x^2-1))
    public func acosh() -> Complex {
        if im == 0 && re >= 1 {
            return Complex(re: MoreMath.acosh(re), im: 0)
        }
        let a = re, b = im
        let squared = Complex(re: re * re - im * im - 1, im: 2 * re * im).sqrt()
        return Complex(re: squared.re + a, im: squared.im + b).log()
    }

    /// atanh(x) = log((1+x)/(1-x))/2
    public func atanh() -> Complex {
        if im == 0 {
            return Complex(re: MoreMath.atanh(re), im: 0)
        }
        let a2 = re * re
        let b2 = im * im
        let down = a2 + 1 - re - re
        let logged = Complex(re: (1 - a2 - b2) / down, im: (im + im) / down).log()
        return Complex(re: logged.re / 2, im: logged.im / 2)
    }

    // MARK: - Combinatorial Functions

    /// Combinations: C(n, k) == exp(lgamma(n) - lgamma(k) - lgamma(n-k))
    public func combinations(_ o: Complex) -> Complex {
        if im == 0 && o.im == 0 {
            return Complex(re: MoreMath.combinations(re, o.re), im: 0)
        }

        let a = re, b = im
        let lg1 = lgamma()
        let c = lg1.re, d = lg1.im
        let lg2 = o.lgamma()
        let e = lg2.re, f = lg2.im
        let lg3 = Complex(re: a - o.re, im: b - o.im).lgamma()
        return Complex(re: c - e - lg3.re, im: d - f - lg3.im).exp()
    }

    /// Permutations: P(n, k) == exp(lgamma(n) - lgamma(n-k))
    public func permutations(_ o: Complex) -> Complex {
        if im == 0 && o.im == 0 {
            return Complex(re: MoreMath.permutations(re, o.re), im: 0)
        }

        let a = re, b = im
        let lg1 = lgamma()
        let c = lg1.re, d = lg1.im
        let lg2 = Complex(re: a - o.re, im: b - o.im).lgamma()
        return Complex(re: c - lg2.re, im: d - lg2.im).exp()
    }

    // MARK: - Private Helpers

    /// Swaps real and imaginary
    private func swap() -> Complex {
        return Complex(re: im, im: re)
    }

    /// Normalizes the finite components of an infinity to zero
    private func normalizeInfinity() -> Complex {
        var newRe = re, newIm = im
        if !newIm.isInfinite {
            newIm = 0
        } else if !newRe.isInfinite {
            newRe = 0
        }
        return Complex(re: newRe, im: newIm)
    }

    /// sqrt(1-x^2)
    private func sqrt1z() -> Complex {
        return Complex(re: 1 - re * re + im * im, im: -2 * re * im).sqrt()
    }
}

// MARK: - Operator Overloading

extension Complex {
    public static func + (lhs: Complex, rhs: Complex) -> Complex {
        return lhs.add(rhs)
    }

    public static func - (lhs: Complex, rhs: Complex) -> Complex {
        return lhs.sub(rhs)
    }

    public static func * (lhs: Complex, rhs: Complex) -> Complex {
        return lhs.mul(rhs)
    }

    public static func / (lhs: Complex, rhs: Complex) -> Complex {
        return lhs.div(rhs)
    }

    public static prefix func - (value: Complex) -> Complex {
        return value.negate()
    }
}
