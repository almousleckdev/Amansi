package com.amansi.catalog.application;

import com.amansi.sharedkernel.BusinessType;
import com.amansi.vendormanagement.application.SampleBusinessSeed;

import java.util.List;

final class DevelopmentRestaurantSamples {

    private DevelopmentRestaurantSamples() {
    }

    static List<SampleRestaurantSeed> all() {
        return List.of(
            restaurant(
                "Le Teranga Bamako SARL", "Le Teranga Bamako", "+22370010001", "contact@teranga-bamako.ml",
                BusinessType.RESTAURANT, "food-and-dining", "Avenue de l'OUA, Hippodrome", 12.6452, -7.9978,
                "le-teranga-bamako",
                List.of(
                    group("Plats principaux", List.of(
                        item("Riz au gras", "Riz parfumé mijoté avec viande de bœuf et légumes.", 2500, "Main Dishes",
                            "teranga-riz-gras", List.of()),
                        item("Poulet yassa", "Poulet mariné au citron et à l'oignon, sauce yassa.", 3000, "Main Dishes",
                            "teranga-yassa", List.of()))),
                    group("Salades", List.of(
                        item("Salade de concombre", "Concombre frais, tomate et oignon rouge.", 1000, "Salads",
                            "teranga-salade", List.of()))),
                    group("Boissons", List.of(
                        item("Jus de bissap", "Jus d'hibiscus glacé fait maison.", 800, "Beverages",
                            "teranga-bissap", List.of())))
                )),
            restaurant(
                "Chez Aminata SARL", "Chez Aminata", "+22370010002", "contact@chez-aminata.ml",
                BusinessType.RESTAURANT, "food-and-dining", "Rue 421, Badalabougou", 12.6278, -8.0006,
                "chez-aminata",
                List.of(
                    group("Plats principaux", List.of(
                        item("Tô sauce gombo", "Pâte de mil servie avec une sauce gombo relevée.", 2000, "Main Dishes",
                            "aminata-to", List.of()),
                        item("Fakoye", "Sauce à base de feuilles de dah et viande de mouton.", 2200, "Main Dishes",
                            "aminata-fakoye", List.of()))),
                    group("Desserts", List.of(
                        item("Beignets", "Beignets sucrés traditionnels, servis chauds.", 600, "Desserts",
                            "aminata-beignets", List.of()))),
                    group("Boissons", List.of(
                        item("Jus de gingembre", "Jus de gingembre frais, légèrement pimenté.", 800, "Beverages",
                            "aminata-gingembre", List.of())))
                )),
            restaurant(
                "La Terrasse du Djoliba SARL", "La Terrasse du Djoliba", "+22370010003", "contact@terrasse-djoliba.ml",
                BusinessType.RESTAURANT, "food-and-dining", "Quartier du Fleuve, en bord du Niger", 12.6481, -8.0049,
                "terrasse-djoliba",
                List.of(
                    group("Grillades", List.of(
                        item("Capitaine braisé", "Capitaine du Niger braisé, servi avec piment et oignon.", 4000,
                            "Grills", "djoliba-capitaine", List.of()),
                        item("Brochettes de bœuf", "Brochettes de bœuf marinées, grillées au charbon.", 3000, "Grills",
                            "djoliba-brochettes", List.of()))),
                    group("Accompagnements", List.of(
                        item("Frites maison", "Frites fraîches coupées et cuites sur place.", 1000, "Sides",
                            "djoliba-frites", List.of()))),
                    group("Desserts", List.of(
                        item("Dégué", "Dessert à base de mil et de lait caillé sucré.", 1000, "Desserts",
                            "djoliba-degue", List.of())))
                )),
            restaurant(
                "Tiga Fast Food SARL", "Tiga Fast Food", "+22370010004", "contact@tiga-fastfood.ml",
                BusinessType.FAST_FOOD, "food-and-dining", "Marché de Sogoniko", 12.5998, -7.9603,
                "tiga-fast-food",
                List.of(
                    group("Sandwichs & Burgers", List.of(
                        item("Cheeseburger", "Steak haché, cheddar, salade et sauce maison.", 2000,
                            "Sandwiches & Burgers", "tiga-cheeseburger", List.of()),
                        item("Sandwich poulet", "Filet de poulet pané, salade et mayonnaise.", 1800,
                            "Sandwiches & Burgers", "tiga-sandwich-poulet", List.of()))),
                    group("Accompagnements", List.of(
                        item("Frites", "Frites croustillantes servies en portion généreuse.", 800, "Sides",
                            "tiga-frites", List.of()))),
                    group("Boissons", List.of(
                        item("Coca-Cola", "Canette de Coca-Cola 33cl bien fraîche.", 500, "Beverages", "tiga-coca",
                            List.of())))
                )),
            restaurant(
                "Le Bogolan Restaurant SARL", "Le Bogolan", "+22370010005", "contact@le-bogolan.ml",
                BusinessType.RESTAURANT, "food-and-dining", "Rue 108, Niaréla", 12.6428, -8.0017,
                "le-bogolan",
                List.of(
                    group("Plats principaux", List.of(
                        item("Maffé", "Ragoût de viande à la pâte d'arachide, servi avec riz.", 2500, "Main Dishes",
                            "bogolan-maffe", List.of()),
                        item("Thiéboudienne", "Riz au poisson et légumes, spécialité ouest-africaine.", 3000,
                            "Main Dishes", "bogolan-thieb", List.of()))),
                    group("Accompagnements", List.of(
                        item("Alloco", "Bananes plantains frites, légèrement épicées.", 1200, "Sides",
                            "bogolan-alloco", List.of()))),
                    group("Boissons", List.of(
                        item("Bissap glacé", "Boisson d'hibiscus glacée, légèrement sucrée.", 700, "Beverages",
                            "bogolan-bissap", List.of())))
                )),
            restaurant(
                "Saveurs du Sahel SARL", "Saveurs du Sahel", "+22370010006", "contact@saveurs-sahel.ml",
                BusinessType.RESTAURANT, "food-and-dining", "Avenue Cheick Zayed, Lafiabougou", 12.6547, -8.0453,
                "saveurs-du-sahel",
                List.of(
                    group("Entrées", List.of(
                        item("Soupe kandia", "Soupe de gombo épicée, servie chaude en entrée.", 1500, "Starters",
                            "sahel-soupe", List.of()))),
                    group("Grillades", List.of(
                        item("Poulet braisé", "Demi-poulet braisé aux épices sahéliennes.", 3200, "Grills",
                            "sahel-poulet", List.of()))),
                    group("Accompagnements", List.of(
                        item("Riz blanc", "Riz blanc nature, portion individuelle.", 800, "Sides", "sahel-riz",
                            List.of()))),
                    group("Boissons", List.of(
                        item("Jus de tamarin", "Jus de tamarin frais, légèrement acidulé.", 700, "Beverages",
                            "sahel-tamarin", List.of())))
                )),
            restaurant(
                "Pizza Bamako SARL", "Pizza Bamako", "+22370010007", "contact@pizza-bamako.ml",
                BusinessType.FAST_FOOD, "food-and-dining", "Rue 310, Magnambougou", 12.6103, -7.9498,
                "pizza-bamako",
                List.of(
                    group("Pizzas", List.of(
                        item("Pizza Margherita", "Tomate, mozzarella et basilic frais.", 2500, "Pizza",
                            "pizza-margherita", List.of(
                                new SampleSizeOption("S", 0), new SampleSizeOption("M", 1000),
                                new SampleSizeOption("L", 2000))),
                        item("Pizza Quatre Fromages", "Mozzarella, chèvre, gorgonzola et parmesan.", 3000, "Pizza",
                            "pizza-quatre-fromages", List.of(
                                new SampleSizeOption("S", 0), new SampleSizeOption("M", 1000),
                                new SampleSizeOption("L", 2000))))),
                    group("Salades", List.of(
                        item("Salade César", "Laitue, poulet grillé, parmesan et croûtons.", 1500, "Salads",
                            "pizza-cesar", List.of()))),
                    group("Boissons", List.of(
                        item("Limonade", "Limonade artisanale, servie bien fraîche.", 600, "Beverages",
                            "pizza-limonade", List.of())))
                )),
            restaurant(
                "Café Mandé SARL", "Café Mandé", "+22370010008", "contact@cafe-mande.ml",
                BusinessType.COFFEE_SHOP, "coffee-and-tea", "Rue 312, ACI 2000", 12.6193, -7.9873,
                "cafe-mande",
                List.of(
                    group("Boissons chaudes", List.of(
                        item("Café touareg", "Café malien traditionnel, servi en trois tournées.", 1000, "Beverages",
                            "mande-cafe", List.of(
                                new SampleSizeOption("S", 0), new SampleSizeOption("M", 300))),
                        item("Thé à la menthe", "Thé vert à la menthe fraîche, sucré.", 800, "Beverages",
                            "mande-the", List.of()))),
                    group("Desserts", List.of(
                        item("Croissant", "Croissant pur beurre, cuit sur place chaque matin.", 700, "Desserts",
                            "mande-croissant", List.of()))),
                    group("Boissons fraîches", List.of(
                        item("Jus d'orange pressé", "Jus d'orange fraîchement pressé.", 1000, "Beverages",
                            "mande-orange", List.of())))
                )),
            restaurant(
                "Douceurs de Bamako SARL", "Douceurs de Bamako", "+22370010009", "contact@douceurs-bamako.ml",
                BusinessType.DESSERT_SHOP, "coffee-and-tea", "Route de Sotuba", 12.6353, -7.9448,
                "douceurs-de-bamako",
                List.of(
                    group("Pâtisseries", List.of(
                        item("Gâteau au chocolat", "Part de gâteau au chocolat fondant.", 1500, "Desserts",
                            "douceurs-gateau", List.of()),
                        item("Tarte à la mangue", "Tarte garnie de mangues fraîches de saison.", 1800, "Desserts",
                            "douceurs-tarte", List.of()))),
                    group("Desserts glacés", List.of(
                        item("Dégué glacé", "Dégué traditionnel servi bien frais.", 1000, "Desserts",
                            "douceurs-degue", List.of()))),
                    group("Boissons", List.of(
                        item("Smoothie mangue-ananas", "Smoothie frais à la mangue et à l'ananas.", 1200, "Beverages",
                            "douceurs-smoothie", List.of())))
                )),
            restaurant(
                "Grill Djenné SARL", "Grill Djenné", "+22370010010", "contact@grill-djenne.ml",
                BusinessType.FOOD_TRUCK, "food-and-dining", "Marché de Kalaban Coura", 12.5947, -8.0148,
                "grill-djenne",
                List.of(
                    group("Grillades", List.of(
                        item("Brochettes d'agneau", "Brochettes d'agneau marinées aux épices locales.", 3500,
                            "Grills", "djenne-agneau", List.of()),
                        item("Poisson grillé", "Poisson entier grillé, servi avec piment.", 3000, "Grills",
                            "djenne-poisson", List.of()))),
                    group("Accompagnements", List.of(
                        item("Attiéké", "Semoule de manioc fermentée, accompagnement traditionnel.", 1000, "Sides",
                            "djenne-attieke", List.of()))),
                    group("Boissons", List.of(
                        item("Jus de baobab", "Jus de pain de singe, riche et rafraîchissant.", 800, "Beverages",
                            "djenne-baobab", List.of())))
                ))
        );
    }

    private static SampleRestaurantSeed restaurant(
            String legalName, String displayName, String phoneNumber, String email, BusinessType businessType,
            String cuisineCategorySlug, String address, double latitude, double longitude, String imageSeed,
            List<SampleMenuGroupSeed> menuGroups) {
        var business = new SampleBusinessSeed(
            legalName, displayName, phoneNumber, email, businessType, image(imageSeed + "-logo", 400, 400),
            image(imageSeed + "-cover", 1200, 600), address, "Bamako", "Bamako Capital District", latitude, longitude,
            cuisineCategorySlug);
        return new SampleRestaurantSeed(business, menuGroups);
    }

    private static SampleMenuGroupSeed group(String name, List<SampleMenuItemSeed> items) {
        return new SampleMenuGroupSeed(name, items);
    }

    private static SampleMenuItemSeed item(
            String name, String description, long priceMinorUnits, String productCategoryName, String imageSeed,
            List<SampleSizeOption> sizeOptions) {
        return new SampleMenuItemSeed(
            name, description, priceMinorUnits, productCategoryName,
            List.of(image(imageSeed + "-1", 800, 600), image(imageSeed + "-2", 800, 600)), sizeOptions);
    }

    private static String image(String seed, int width, int height) {
        return "https://picsum.photos/seed/" + seed + "/" + width + "/" + height;
    }
}
