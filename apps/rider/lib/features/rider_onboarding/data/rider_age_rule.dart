class RiderAgeRule {
  const RiderAgeRule._();

  static const minimumAge = 18;

  static DateTime latestBirthDate(DateTime today) => DateTime(today.year - minimumAge, today.month, today.day);

  static bool isOldEnough(DateTime dateOfBirth, DateTime today) => !dateOfBirth.isAfter(latestBirthDate(today));
}
