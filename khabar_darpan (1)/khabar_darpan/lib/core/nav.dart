import 'package:flutter/material.dart';

void goToNav(NavigatorState nav, String route) {
  if (route == '/') {
    nav.pushNamedAndRemoveUntil('/', (_) => false);
  } else {
    nav.pushNamed(route);
  }
}

void goTo(BuildContext context, String route) =>
    goToNav(Navigator.of(context), route);
