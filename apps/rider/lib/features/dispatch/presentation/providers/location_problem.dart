enum LocationProblem {
  mockedLocation,
  wrongPhoneClock;

  static LocationProblem? fromCode(String? code) => switch (code) {
    'LOCATION_MOCKED' => LocationProblem.mockedLocation,
    'LOCATION_CLOCK_SKEW' => LocationProblem.wrongPhoneClock,
    _ => null,
  };
}
