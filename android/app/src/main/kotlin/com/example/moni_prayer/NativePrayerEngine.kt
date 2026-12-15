package com.example.moni_prayer

import java.time.LocalDate
import java.time.chrono.HijrahChronology
import java.time.temporal.ChronoField
import kotlin.math.PI
import kotlin.math.acos
import kotlin.math.asin
import kotlin.math.atan
import kotlin.math.atan2
import kotlin.math.abs
import kotlin.math.cos
import kotlin.math.floor
import kotlin.math.pow
import kotlin.math.sin
import kotlin.math.tan

/**
 * ══ "নেটিভ ইঞ্জিন" — উইজেট যাতে মূল অ্যাপ ছাড়াই চিরকাল সঠিক থাকে ══
 *
 * আগে উইজেট Dart-এ (অ্যাপ খুললে) আগাম হিসাব করা ৯০ দিনের ডেটার উপর নির্ভর করত।
 * ডেটা ফুরালে বা কোনো কারণে সেভ না হলে উইজেট "অ্যাপ একবার খুলুন (E2)" দেখাত।
 *
 * এখন নামাজের সময় ও তারিখ উইজেট নিজেই হিসাব করতে পারে। এই ফাইলে
 * Dart-এর `adhan` প্যাকেজের (Karachi 18°/18° + হানাফি আসর) সূত্র লাইন-ধরে-লাইন
 * Kotlin-এ তোলা হয়েছে — তাই অ্যাপের সাথে একই সময় আসে। দরকার শুধু সর্বশেষ
 * জানা লোকেশন (lat/lng), যেটা অ্যাপ একবার চালু হলেই সেভ হয়ে যায়।
 *
 * এই ফাইলে কোনো Android API নেই (শুধু java.time) — তাই সহজেই টেস্ট করা যায়।
 */
object NativePrayerEngine {

    class DayTimes(
        val fajr: Long, val sunrise: Long, val dhuhr: Long,
        val asr: Long, val maghrib: Long, val isha: Long
    )

    // ── গাণিতিক সহায়ক (adhan: math.dart / double_util.dart) ──
    private fun rad(d: Double) = d * PI / 180.0
    private fun deg(r: Double) = r * 180.0 / PI
    private fun norm(v: Double, m: Double) = v - (m * floor(v / m))
    private fun unwind(v: Double) = norm(v, 360.0)
    private fun roundHalfAway(x: Double) = if (x >= 0) floor(x + 0.5) else -floor(-x + 0.5)
    private fun closest(a: Double): Double =
        if (a >= -180.0 && a <= 180.0) a else a - (360.0 * roundHalfAway(a / 360.0))

    // adhan: CalendricalHelper.julianDay (হোয়াইট-স্পেসসহ একই কাটছাঁট/ইনটিজার নিয়ম)
    private fun julianDay(year: Int, month: Int, day: Int): Double {
        val y = if (month > 2) year else year - 1
        val m = if (month > 2) month else month + 12
        val d = day.toDouble()
        val a = y / 100
        val b = (2 - a + (a / 4.0)).toInt()
        val i0 = (365.25 * (y + 4716)).toInt()
        val i1 = (30.6001 * (m + 1)).toInt()
        return i0 + i1 + d + b - 1524.5
    }

    private class SolarCoords(val declination: Double, val rightAscension: Double, val apparentSiderealTime: Double)

    // adhan: SolarCoordinates + Astronomical
    private fun solarCoords(jd: Double): SolarCoords {
        val t = (jd - 2451545.0) / 36525.0
        val l0 = unwind(280.4664567 + 36000.76983 * t + 0.0003032 * t.pow(2))
        val lp = unwind(218.3165 + 481267.8813 * t)
        val omega = unwind(125.04452 - 1934.136261 * t + 0.0020708 * t.pow(2) + t.pow(3) / 450000.0)
        val mAnom = unwind(357.52911 + 35999.05029 * t - 0.0001537 * t.pow(2))
        val mr = rad(mAnom)
        val center = (1.914602 - 0.004817 * t - 0.000014 * t.pow(2)) * sin(mr) +
                (0.019993 - 0.000101 * t) * sin(2 * mr) +
                0.000289 * sin(3 * mr)
        val longitude = l0 + center
        val o = 125.04 - 1934.136 * t
        val lambda = rad(unwind(longitude - 0.00569 - 0.00478 * sin(rad(o))))
        val jd2 = (t * 36525.0) + 2451545.0
        val theta0 = unwind(
            280.46061837 + 360.98564736629 * (jd2 - 2451545.0) +
                    0.000387933 * t.pow(2) - t.pow(3) / 38710000.0
        )
        val deltaPsi = (-17.2 / 3600) * sin(rad(omega)) - (1.32 / 3600) * sin(2 * rad(l0)) -
                (0.23 / 3600) * sin(2 * rad(lp)) + (0.21 / 3600) * sin(2 * rad(omega))
        val deltaEps = (9.2 / 3600) * cos(rad(omega)) + (0.57 / 3600) * cos(2 * rad(l0)) +
                (0.10 / 3600) * cos(2 * rad(lp)) - (0.09 / 3600) * cos(2 * rad(omega))
        val eps0 = 23.439291 - 0.013004167 * t - 0.0000001639 * t.pow(2) + 0.0000005036 * t.pow(3)
        val epsApp = rad(eps0 + (0.00256 * cos(rad(125.04 - 1934.136 * t))))
        val decl = deg(asin(sin(epsApp) * sin(lambda)))
        val ra = unwind(deg(atan2(cos(epsApp) * sin(lambda), cos(lambda))))
        val ast = theta0 + (((deltaPsi * 3600) * cos(rad(eps0 + deltaEps))) / 3600)
        return SolarCoords(decl, ra, ast)
    }

    private fun interpolate(y2: Double, y1: Double, y3: Double, n: Double): Double {
        val a = y2 - y1
        val b = y3 - y2
        val c = b - a
        return y2 + ((n / 2) * (a + b + (n * c)))
    }

    private fun interpolateAngles(y2: Double, y1: Double, y3: Double, n: Double): Double {
        val a = unwind(y2 - y1)
        val b = unwind(y3 - y2)
        val c = b - a
        return y2 + ((n / 2) * (a + b + (n * c)))
    }

    // adhan: SolarTime
    private class SolarTime(date: LocalDate, val lat: Double, val lng: Double) {
        private val prev: SolarCoords
        private val cur: SolarCoords
        private val next: SolarCoords
        private val m0: Double
        val transit: Double
        val sunrise: Double
        val sunset: Double

        init {
            val y = date.minusDays(1)
            val t = date.plusDays(1)
            prev = solarCoords(julianDay(y.year, y.monthValue, y.dayOfMonth))
            cur = solarCoords(julianDay(date.year, date.monthValue, date.dayOfMonth))
            next = solarCoords(julianDay(t.year, t.monthValue, t.dayOfMonth))
            m0 = norm((cur.rightAscension + (lng * -1) - cur.apparentSiderealTime) / 360.0, 1.0)
            val lw = lng * -1
            val theta = unwind(cur.apparentSiderealTime + (360.985647 * m0))
            val alpha = unwind(interpolateAngles(cur.rightAscension, prev.rightAscension, next.rightAscension, m0))
            val h = closest(theta - lw - alpha)
            transit = (m0 + (h / -360.0)) * 24
            val solarAltitude = -50.0 / 60.0
            sunrise = hourAngle(solarAltitude, false)
            sunset = hourAngle(solarAltitude, true)
        }

        fun hourAngle(h0: Double, afterTransit: Boolean): Double {
            val lw = lng * -1
            val term1 = sin(rad(h0)) - (sin(rad(lat)) * sin(rad(cur.declination)))
            val term2 = cos(rad(lat)) * cos(rad(cur.declination))
            val hh0 = deg(acos(term1 / term2))
            val m = if (afterTransit) m0 + (hh0 / 360.0) else m0 - (hh0 / 360.0)
            val theta = unwind(cur.apparentSiderealTime + (360.985647 * m))
            val alpha = unwind(interpolateAngles(cur.rightAscension, prev.rightAscension, next.rightAscension, m))
            val delta = interpolate(cur.declination, prev.declination, next.declination, m)
            val hAngle = theta - lw - alpha
            val alt = deg(
                asin(
                    sin(rad(lat)) * sin(rad(delta)) +
                            cos(rad(lat)) * cos(rad(delta)) * cos(rad(hAngle))
                )
            )
            val term3 = alt - h0
            val term4 = 360 * cos(rad(delta)) * cos(rad(lat)) * sin(rad(hAngle))
            return (m + (term3 / term4)) * 24
        }

        // হানাফি: ছায়ার দৈর্ঘ্য = ২
        fun afternoon(shadowLength: Double): Double {
            val tangent = abs(lat - cur.declination)
            val inverse = shadowLength + tan(rad(tangent))
            val angle = deg(atan(1.0 / inverse))
            return hourAngle(angle, true)
        }
    }

    // adhan: TimeComponents.fromDouble + dateComponents → UTC মধ্যরাত + ঘণ্টা/মিনিট/সেকেন্ড (মিলিসেকেন্ড)
    private fun comp(baseMs: Long, value: Double): Long {
        if (value.isNaN() || value.isInfinite()) throw IllegalStateException("nan")
        val h = floor(value)
        val mi = floor((value - h) * 60.0)
        val s = floor((value - (h + mi / 60.0)) * 60.0 * 60.0)
        return baseMs + h.toLong() * 3_600_000L + mi.toLong() * 60_000L + s.toLong() * 1_000L
    }

    // adhan: CalendarUtil.roundedMinute (সেকেন্ড ≥ ৩০ হলে পরের মিনিট)
    private fun roundMinute(ms: Long): Long {
        val sec = Math.floorMod(ms / 1000L, 60L)
        return Math.floorDiv(ms, 60_000L) * 60_000L + (if (sec >= 30L) 60_000L else 0L)
    }

    /**
     * একটা তারিখের (ফোনের লোকাল তারিখ) ছয় ওয়াক্তের সময় (epoch ms)।
     * Karachi (ফজর ১৮°, এশা ১৮°), হানাফি আসর, যোহরে +১ মিনিট (adhan-এর method adjustment)।
     * হিসাব ব্যর্থ হলে (যেমন মেরু অঞ্চল) null।
     */
    fun compute(date: LocalDate, lat: Double, lng: Double): DayTimes? {
        return try {
            val baseMs = date.toEpochDay() * 86_400_000L
            val st = SolarTime(date, lat, lng)
            val tomorrow = date.plusDays(1)
            val tomorrowSolar = SolarTime(tomorrow, lat, lng)
            val tBaseMs = baseMs + 86_400_000L

            val transit = comp(baseMs, st.transit)
            val sunrise = comp(baseMs, st.sunrise)
            val sunset = comp(baseMs, st.sunset)
            val asr = comp(baseMs, st.afternoon(2.0))
            val tomorrowSunrise = comp(tBaseMs, tomorrowSolar.sunrise)
            val night = tomorrowSunrise - sunset

            // ফজর — নিরাপদ সীমার সাথে তুলনা (middle_of_the_night নিয়ম)
            var fajr: Long? = null
            val fv = st.hourAngle(-18.0, false)
            if (!(fv.isNaN() || fv.isInfinite())) fajr = comp(baseMs, fv)
            val safeFajr = sunrise - (((0.5 * night) / 1000.0).toLong() * 1000L)
            if (fajr == null || fajr < safeFajr) fajr = safeFajr

            // এশা
            var isha: Long? = null
            val iv = st.hourAngle(-18.0, true)
            if (!(iv.isNaN() || iv.isInfinite())) isha = comp(baseMs, iv)
            val safeIsha = sunset + (((0.5 * night) / 1000.0).toLong() * 1000L)
            if (isha == null || isha > safeIsha) isha = safeIsha

            val min = 60_000L
            DayTimes(
                fajr = roundMinute(fajr),
                sunrise = roundMinute(sunrise),
                dhuhr = roundMinute(transit + 1 * min),
                asr = roundMinute(asr),
                maghrib = roundMinute(sunset),
                isha = roundMinute(isha)
            )
        } catch (e: Exception) {
            null
        }
    }

    // ══════════════ তারিখের লেখা (Dart DateHelper-এর হুবহু Kotlin রূপ) ══════════════

    private val BN_DIGITS = charArrayOf('০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯')

    fun toBnDigits(s: String): String {
        val sb = StringBuilder()
        for (c in s) sb.append(if (c in '0'..'9') BN_DIGITS[c - '0'] else c)
        return sb.toString()
    }

    private fun bn(n: Int) = toBnDigits(n.toString())

    fun dayName(date: LocalDate, isBn: Boolean): String {
        val bnNames = arrayOf("সোমবার", "মঙ্গলবার", "বুধবার", "বৃহস্পতিবার", "শুক্রবার", "শনিবার", "রবিবার")
        val enNames = arrayOf("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday")
        val i = date.dayOfWeek.value - 1 // সোমবার = 0
        return if (isBn) bnNames[i] else enNames[i]
    }

    fun gregorian(date: LocalDate, isBn: Boolean): String {
        val monthsBn = arrayOf(
            "জানুয়ারি", "ফেব্রুয়ারি", "মার্চ", "এপ্রিল", "মে", "জুন",
            "জুলাই", "আগস্ট", "সেপ্টেম্বর", "অক্টোবর", "নভেম্বর", "ডিসেম্বর"
        )
        val monthsEn = arrayOf(
            "January", "February", "March", "April", "May", "June",
            "July", "August", "September", "October", "November", "December"
        )
        return if (isBn) "${bn(date.dayOfMonth)} ${monthsBn[date.monthValue - 1]} ${bn(date.year)}"
        else "${date.dayOfMonth} ${monthsEn[date.monthValue - 1]} ${date.year}"
    }

    /** Dart toHijri(): (−১ + ব্যবহারকারীর adjust) দিন সরিয়ে উম্মুল-কুরা হিজরি তারিখ। */
    fun hijri(date: LocalDate, isBn: Boolean, userAdjust: Int): String? {
        return try {
            val d = date.plusDays((-1 + userAdjust).toLong())
            val h = HijrahChronology.INSTANCE.date(d)
            val hd = h.get(ChronoField.DAY_OF_MONTH)
            val hm = h.get(ChronoField.MONTH_OF_YEAR)
            val hy = h.get(ChronoField.YEAR)
            val monthsBn = arrayOf(
                "মুহাররম", "সফর", "রবিউল আউয়াল", "রবিউস সানি",
                "জুমাদাল উলা", "জুমাদাল উখরা", "রজব", "শা’বান",
                "রমাদান", "শাওয়াল", "জুলক্বা’দাহ", "জুলহিজ্জাহ"
            )
            val monthsEn = arrayOf(
                "Muharram", "Safar", "Rabi al-Awwal", "Rabi al-Thani",
                "Jumada al-Awwal", "Jumada al-Thani", "Rajab", "Sha'ban",
                "Ramadan", "Shawwal", "Dhu al-Qi'dah", "Dhu al-Hijjah"
            )
            if (isBn) "${bn(hd)} ${monthsBn[hm - 1]} ${bn(hy)}" else "$hd ${monthsEn[hm - 1]} $hy"
        } catch (e: Exception) {
            null
        }
    }

    private val BANGLA_MONTHS = arrayOf(
        "বৈশাখ", "জ্যৈষ্ঠ", "আষাঢ়", "শ্রাবণ", "ভাদ্র", "আশ্বিন",
        "কার্তিক", "অগ্রহায়ণ", "পৌষ", "মাঘ", "ফাল্গুন", "চৈত্র"
    )
    private val SEASONS = arrayOf(
        "গ্রীষ্মকাল", "গ্রীষ্মকাল", "বর্ষাকাল", "বর্ষাকাল", "শরৎকাল", "শরৎকাল",
        "হেমন্তকাল", "হেমন্তকাল", "শীতকাল", "শীতকাল", "বসন্তকাল", "বসন্তকাল"
    )

    // বাংলাদেশের সরকারি (বাংলা একাডেমি) বর্ষপঞ্জি — Dart-এর DateHelper._banglaMonthStarts()-এর সাথে হুবহু এক।
    // ১ কার্তিক = ১৭ অক্টোবর, ১ অগ্রহায়ণ = ১৬ নভেম্বর, ১ পৌষ = ১৬ ডিসেম্বর,
    // ১ মাঘ = ১৫ জানুয়ারি, ১ ফাল্গুন = ১৪ ফেব্রুয়ারি, ১ চৈত্র = ১৫ মার্চ।
    private fun banglaMonthStarts(startYear: Int): Array<LocalDate> = arrayOf(
        LocalDate.of(startYear, 4, 14), LocalDate.of(startYear, 5, 15),
        LocalDate.of(startYear, 6, 15), LocalDate.of(startYear, 7, 16),
        LocalDate.of(startYear, 8, 16), LocalDate.of(startYear, 9, 16),
        LocalDate.of(startYear, 10, 17), LocalDate.of(startYear, 11, 16),
        LocalDate.of(startYear, 12, 16), LocalDate.of(startYear + 1, 1, 15),
        LocalDate.of(startYear + 1, 2, 14), LocalDate.of(startYear + 1, 3, 15)
    )

    /** Dart toBanglaWithSeason(): "হেমন্তকাল, ২২ অগ্রহায়ণ ১৪৩৩" */
    fun banglaWithSeason(date: LocalDate): String {
        val year = date.year
        var bYear = year - 593
        val starts: Array<LocalDate>
        if (date.isBefore(LocalDate.of(year, 4, 14))) {
            bYear = year - 594
            starts = banglaMonthStarts(year - 1)
        } else {
            starts = banglaMonthStarts(year)
        }
        var bMonth = 0
        var bDay = 1
        for (i in starts.indices.reversed()) {
            if (!date.isBefore(starts[i])) {
                bMonth = i
                bDay = (date.toEpochDay() - starts[i].toEpochDay()).toInt() + 1
                break
            }
        }
        return "${SEASONS[bMonth]}, ${bn(bDay)} ${BANGLA_MONTHS[bMonth]} ${bn(bYear)}"
    }
}
