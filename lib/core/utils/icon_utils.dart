import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class IconUtils {
  static const Map<String, IconData> icons = {
    // --- Beverages & Coffee ---
    'coffee': FontAwesomeIcons.coffee,
    'mug-hot': FontAwesomeIcons.mugHot,
    'mug-saucer': FontAwesomeIcons.mugSaucer,
    'tea': FontAwesomeIcons.leaf,
    'glass-water': FontAwesomeIcons.glassWater,
    'bottle-water': FontAwesomeIcons.bottleWater,
    'wine-glass': FontAwesomeIcons.wineGlass,
    'beer-mug': FontAwesomeIcons.beerMugEmpty,
    'cocktail': FontAwesomeIcons.cocktail,
    'jar': FontAwesomeIcons.jar,
    'blender': FontAwesomeIcons.blender,

    // --- Food & Breakfast ---
    'utensils': FontAwesomeIcons.utensils,
    'bowl-food': FontAwesomeIcons.bowlFood,
    'bowl-rice': FontAwesomeIcons.bowlRice,
    'chinese-dishes': FontAwesomeIcons.bowlRice, // Alias for search
    'pizza-slice': FontAwesomeIcons.pizzaSlice,
    'hamburger': FontAwesomeIcons.hamburger,
    'hotdog': FontAwesomeIcons.hotdog,
    'fries': FontAwesomeIcons.boxOpen, // Best available placeholder for fries
    'egg': FontAwesomeIcons.egg,
    'bacon': FontAwesomeIcons.bacon,
    'cheese': FontAwesomeIcons.cheese,
    'carrot': FontAwesomeIcons.carrot,
    'apple-whole': FontAwesomeIcons.appleWhole,
    'lemon': FontAwesomeIcons.lemon,
    'pepper-hot': FontAwesomeIcons.pepperHot,
    'bread-slice': FontAwesomeIcons.breadSlice,

    // --- Bakery & Desserts ---
    'cake-candles': FontAwesomeIcons.cakeCandles,
    'birthday-cake': FontAwesomeIcons.birthdayCake,
    'ice-cream': FontAwesomeIcons.iceCream,
    'cookie': FontAwesomeIcons.cookie,
    'cookie-bite': FontAwesomeIcons.cookieBite,
    'candy-cane': FontAwesomeIcons.candyCane,
    'stroopwafel': FontAwesomeIcons.stroopwafel,

    // --- Cafe Amenities ---
    'wifi': FontAwesomeIcons.wifi,
    'music': FontAwesomeIcons.music,
    'newspaper': FontAwesomeIcons.newspaper,
    'chair': FontAwesomeIcons.chair,
    'couch': FontAwesomeIcons.couch,
    'plug': FontAwesomeIcons.plug,
    'clock': FontAwesomeIcons.clock,
    'store': FontAwesomeIcons.store,
    'shop': FontAwesomeIcons.shop,
    'book-open': FontAwesomeIcons.bookOpen,

    // --- Retail ---
    'tag': FontAwesomeIcons.tag,
    'tags': FontAwesomeIcons.tags,
    'cart-shopping': FontAwesomeIcons.cartShopping,
    'basket-shopping': FontAwesomeIcons.basketShopping,
    'bag-shopping': FontAwesomeIcons.bagShopping,
    'gift': FontAwesomeIcons.gift,
    'barcode': FontAwesomeIcons.barcode,
    'credit-card': FontAwesomeIcons.creditCard,
    'wallet': FontAwesomeIcons.wallet,
    'money-bill': FontAwesomeIcons.moneyBill,
    'coins': FontAwesomeIcons.coins,

    // --- Symbols ---
    'heart': FontAwesomeIcons.heart,
    'star': FontAwesomeIcons.star,
    'thumbs-up': FontAwesomeIcons.thumbsUp,
    'fire': FontAwesomeIcons.fire,
    'leaf': FontAwesomeIcons.leaf,
    'sun': FontAwesomeIcons.sun,
    'moon': FontAwesomeIcons.moon,
    'bolt': FontAwesomeIcons.bolt,
    'paw': FontAwesomeIcons.paw,
  };

  static IconData getIcon(String? name) {
    if (name == null) return FontAwesomeIcons.tag;
    return icons[name] ?? FontAwesomeIcons.tag;
  }

  static List<String> search(String query) {
    if (query.isEmpty) return icons.keys.toList();
    final lowerQuery = query.toLowerCase();
    return icons.keys.where((key) => key.contains(lowerQuery)).toList();
  }
}
