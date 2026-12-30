enum BusinessType {
  restaurant('RESTAURANT'),
  fastFood('FAST_FOOD'),
  coffeeShop('COFFEE_SHOP'),
  bakery('BAKERY_PATISSERIE'),
  dessertShop('DESSERT_SHOP'),
  foodTruck('FOOD_TRUCK'),
  groceryStore('GROCERY_STORE'),
  freshMarket('FRESH_MARKET'),
  floristGiftShop('FLORIST_GIFT_SHOP'),
  other('OTHER');

  const BusinessType(this.code);

  final String code;
}
