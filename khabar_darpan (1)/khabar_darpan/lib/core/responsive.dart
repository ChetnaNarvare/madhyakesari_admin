import 'package:flutter/material.dart';

/// Breakpoints used across the site.
class Bp {
  static double width(BuildContext c) => MediaQuery.sizeOf(c).width;
  static bool wide(BuildContext c) => width(c) >= 1000; // sidebar visible
  static bool narrow(BuildContext c) => width(c) < 760; // phone layout
}
