enum NewRestaurantReason {
  likedCategory,
  veryClose,
  delivers;

  static NewRestaurantReason fromName(String name) => switch (name) {
    'LIKED_CATEGORY' => likedCategory,
    'VERY_CLOSE' => veryClose,
    _ => delivers,
  };
}
