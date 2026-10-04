import 'package:flutter/widgets.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

const _categoryGlyphs = <String, IconData>{
  'african cuisine': LucideIcons.soup,
  'cuisine africaine': LucideIcons.soup,
  'grilled food': LucideIcons.flame,
  'grillades': LucideIcons.flame,
  'sandwiches': LucideIcons.hamburger,
  'sandwichs': LucideIcons.hamburger,
  'burgers': LucideIcons.hamburger,
  'desserts': LucideIcons.iceCreamCone,
  'drinks': LucideIcons.cupSoda,
  'boissons': LucideIcons.cupSoda,
  'breakfast': LucideIcons.coffee,
  'petit-déjeuner': LucideIcons.coffee,
  'coffee': LucideIcons.coffee,
  'café': LucideIcons.coffee,
  'fast food': LucideIcons.sandwich,
  'restauration rapide': LucideIcons.sandwich,
  'pizza': LucideIcons.pizza,
  'pizzas': LucideIcons.pizza,
  'seafood': LucideIcons.fish,
  'fruits de mer': LucideIcons.fish,
  'poisson': LucideIcons.fish,
  'vegetarian': LucideIcons.carrot,
  'végétarien': LucideIcons.carrot,
  'salads': LucideIcons.salad,
  'salades': LucideIcons.salad,
  'bakery': LucideIcons.croissant,
  'boulangerie': LucideIcons.croissant,
  'pastries': LucideIcons.cookie,
  'pâtisseries': LucideIcons.cookie,
  'chicken': LucideIcons.drumstick,
  'poulet': LucideIcons.drumstick,
  'juices': LucideIcons.citrus,
  'jus': LucideIcons.citrus,
  'dinner': LucideIcons.utensils,
  'lunch': LucideIcons.utensils,
};

IconData categoryIconFor(String name) {
  return _categoryGlyphs[name.trim().toLowerCase()] ?? LucideIcons.utensils;
}
