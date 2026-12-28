/// Julian Day and Dynamical Time (Meeus ch. 7 and 10).
abstract final class Julian {
  static const double j2000 = 2451545.0;

  /// Julian Day for a calendar date (Gregorian after 1582-10-15, Julian
  /// before). [day] may carry a fraction. Meeus ch. 7.
  static double fromCalendar(int year, int month, double day) {
    var y = year, m = month;
    if (m <= 2) {
      y -= 1;
      m += 12;
    }
    final gregorian =
        year > 1582 ||
        (year == 1582 && (month > 10 || (month == 10 && day >= 15)));
    var b = 0;
    if (gregorian) {
      final a = (y / 100).floor();
      b = 2 - a + (a / 4).floor();
    }
    return (365.25 * (y + 4716)).floorToDouble() +
        (30.6001 * (m + 1)).floorToDouble() +
        day +
        b -
        1524.5;
  }

  /// Julian Day for a UTC [DateTime].
  static double fromDateTime(DateTime t) {
    final u = t.toUtc();
    final dayFraction =
        (u.hour + (u.minute + (u.second + u.millisecond / 1000) / 60) / 60) /
        24;
    return fromCalendar(u.year, u.month, u.day + dayFraction);
  }

  /// Inverse of [fromDateTime] (Gregorian era only), returns UTC.
  static DateTime toDateTime(double jd) {
    final j = jd + 0.5;
    final z = j.floor();
    final f = j - z;
    var a = z;
    if (z >= 2299161) {
      final alpha = ((z - 1867216.25) / 36524.25).floor();
      a = z + 1 + alpha - (alpha / 4).floor();
    }
    final b = a + 1524;
    final c = ((b - 122.1) / 365.25).floor();
    final d = (365.25 * c).floor();
    final e = ((b - d) / 30.6001).floor();
    final day = b - d - (30.6001 * e).floor();
    final month = e < 14 ? e - 1 : e - 13;
    final year = month > 2 ? c - 4716 : c - 4715;
    final ms = (f * 86400000).round();
    return DateTime.utc(year, month, day).add(Duration(milliseconds: ms));
  }

  /// Julian centuries since J2000.0.
  static double centuries(double jde) => (jde - j2000) / 36525;

  /// ΔT = TD − UT in seconds, using the Espenak & Meeus polynomial
  /// expressions (NASA eclipse site) for the decimal year [year].
  /// Accurate to about a second for 1961–2050; coarser elsewhere.
  static double deltaT(double year) {
    double poly(List<double> c, double t) {
      var r = 0.0;
      for (var i = c.length - 1; i >= 0; i--) {
        r = r * t + c[i];
      }
      return r;
    }

    if (year >= 2150) {
      final u = (year - 1820) / 100;
      return -20 + 32 * u * u - 0.5628 * (2150 - year);
    }
    if (year >= 2050) {
      final u = (year - 1820) / 100;
      return -20 + 32 * u * u - 0.5628 * (2150 - year);
    }
    if (year >= 2005) {
      return poly([62.92, 0.32217, 0.005589], year - 2000);
    }
    if (year >= 1986) {
      return poly([
        63.86,
        0.3345,
        -0.060374,
        0.0017275,
        0.000651814,
        0.00002373599,
      ], year - 2000);
    }
    if (year >= 1961) {
      return poly([45.45, 1.067, -1 / 260, -1 / 718], year - 1975);
    }
    final u = (year - 1820) / 100;
    return -20 + 32 * u * u;
  }

  /// ΔT in seconds for a Julian Day.
  static double deltaTForJd(double jd) => deltaT(2000 + (jd - j2000) / 365.25);

  /// Julian Ephemeris Day (TD) for a UT Julian Day.
  static double toJde(double jdUt) => jdUt + deltaTForJd(jdUt) / 86400;
}
