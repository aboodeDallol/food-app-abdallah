import 'package:material_ui/material_ui.dart';

import '../data/food_menu.dart';
import '../models/cart_line.dart';
import '../models/food_item.dart';
import 'cart_screen.dart';
import 'food_style.dart';
import 'item_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _categoryIds = {
    'All': '',
    'Burgers': 'burger',
    'Pizza': 'pizza',
    'Pasta': 'pasta',
    'Salads': 'bowl',
  };
  final _searchFocus = FocusNode();
  final _scroll = ScrollController();
  final _favorites = <String>{};
  final _cart = <CartLine>[];
  String _query = '';
  String _category = 'All';

  @override
  void dispose() {
    _searchFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  // Any repeat of the same choices changes quantity instead of adding a row.
  void _addToCart(CartLine choice) {
    setState(() {
      final index = _cart.indexWhere(choice.sameChoice);
      if (index < 0) {
        _cart.add(choice);
      } else {
        _cart[index] =
            _cart[index].withQuantity(_cart[index].quantity + choice.quantity);
      }
    });
  }

  Future<void> _openDetails(FoodItem item) async {
    _searchFocus.unfocus();
    final choice = await Navigator.of(context).push<CartLine>(
      MaterialPageRoute(
          builder: (_) => ItemDetailsScreen(
                item: item,
                initiallyFavorite: _favorites.contains(item.id),
                onFavoriteChanged: (favorite) {
                  if (!mounted) return;
                  setState(() {
                    if (favorite) {
                      _favorites.add(item.id);
                    } else {
                      _favorites.remove(item.id);
                    }
                  });
                },
              )),
    );
    if (!mounted || choice == null) return;
    _addToCart(choice);
  }

  void _openCart() {
    _searchFocus.unfocus();
    Navigator.of(context).push<void>(MaterialPageRoute(
        builder: (_) => CartScreen(
              lines: _cart,
              onChanged: (updated) {
                if (!mounted) return;
                setState(() => _cart
                  ..clear()
                  ..addAll(updated));
              },
            )));
  }

  Widget _roundButton(String label, IconData icon, VoidCallback? onPressed) =>
      DecoratedBox(
        decoration: BoxDecoration(
            color: foodPaper,
            shape: BoxShape.circle,
            border: Border.all(color: foodBorder)),
        child: IconButton(
          tooltip: onPressed == null ? null : label,
          onPressed: onPressed,
          icon: Icon(icon),
          iconSize: 22,
          color: foodInk,
          disabledColor: foodInk,
          padding: EdgeInsets.zero,
          style: foodIconSize(40, 40),
        ),
      );

  Widget _header(int count) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
        child: Row(children: [
          const Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text('Good Morning',
                    style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: foodInk)),
                SizedBox(height: 5),
                Row(children: [
                  Icon(Icons.location_on_outlined, size: 16, color: foodOrange),
                  SizedBox(width: 5),
                  Flexible(
                      child: Text('42 Maple Ave',
                          style: TextStyle(fontSize: 14, color: foodMuted))),
                  Icon(Icons.keyboard_arrow_down, size: 16, color: foodMuted),
                ]),
              ])),
          const SizedBox(width: 8),
          Badge.count(
            count: count,
            isLabelVisible: count > 0,
            backgroundColor: foodOrange,
            textColor: Colors.white,
            child: _roundButton(
                'Open cart', Icons.shopping_cart_outlined, _openCart),
          ),
          const SizedBox(width: 8),
          _roundButton('Notifications', Icons.notifications_none, null),
        ]),
      );

  Widget _search() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: TextField(
          focusNode: _searchFocus,
          onChanged: (value) =>
              setState(() => _query = value.trim().toLowerCase()),
          style: const TextStyle(fontSize: 15, color: foodInk),
          decoration: InputDecoration(
            hintText: 'Search dishes...',
            hintStyle: const TextStyle(color: foodMuted),
            prefixIcon: const Icon(Icons.search, color: foodMuted, size: 22),
            isDense: true,
            filled: true,
            fillColor: foodPaper,
            contentPadding: const EdgeInsets.symmetric(vertical: 12),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: foodBorder)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: foodOrange)),
          ),
        ),
      );

  Widget _categories() => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
        child: Row(children: [
          for (final category in _categoryIds.keys)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: ChoiceChip(
                label: Text(category),
                selected: _category == category,
                showCheckmark: false,
                labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                selectedColor: foodOrange,
                backgroundColor: foodBackground,
                labelStyle: TextStyle(
                    fontSize: 14,
                    color: _category == category ? Colors.white : foodInk),
                shape: const StadiumBorder(),
                side: BorderSide(
                    color: _category == category
                        ? Colors.transparent
                        : foodBorder),
                onSelected: (_) => setState(() => _category = category),
              ),
            ),
        ]),
      );

  Widget _offerBanner() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: DecoratedBox(
          decoration: BoxDecoration(
              color: foodOrange, borderRadius: BorderRadius.circular(14)),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
            child: LayoutBuilder(builder: (context, space) {
              final wideText = MediaQuery.textScalerOf(context).scale(14) > 21;
              return Row(children: [
                const Expanded(
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                      Text('20% OFF',
                          style: TextStyle(
                              fontSize: 22,
                              color: Colors.white,
                              fontWeight: FontWeight.w700)),
                      Text("Today's Special",
                          style: TextStyle(
                              fontSize: 22,
                              color: Colors.white,
                              fontWeight: FontWeight.w700)),
                      SizedBox(height: 4),
                      Text('Truffle Burger & Fries • Limited Time',
                          style: TextStyle(fontSize: 11, color: Colors.white)),
                    ])),
                const SizedBox(width: 8),
                SizedBox(
                  width: (space.maxWidth * (wideText ? .24 : .36))
                      .clamp(0, 112)
                      .toDouble(),
                  height: 92,
                  child: foodPhoto('burger', radius: 12),
                ),
              ]);
            }),
          ),
        ),
      );

  Widget _mealCard(FoodItem item) => DecoratedBox(
        decoration: foodCardDecoration(),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => _openDetails(item),
            child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: foodPhoto(item.id)),
                      const SizedBox(height: 5),
                      Text(item.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: foodInk)),
                      const SizedBox(height: 3),
                      Row(children: [
                        const Icon(Icons.star, size: 14, color: foodStar),
                        const SizedBox(width: 4),
                        Flexible(
                            child: Text(item.rating.toStringAsFixed(1),
                                style: const TextStyle(
                                    fontSize: 12, color: foodMuted))),
                      ]),
                      Row(children: [
                        Expanded(
                            child: Text(money((item.price * 100).round()),
                                style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: foodInk))),
                        IconButton(
                          tooltip: 'Add ${item.name} to cart',
                          onPressed: () =>
                              _addToCart(CartLine(item: item, quantity: 1)),
                          icon: const Icon(Icons.add_circle, color: foodOrange),
                          iconSize: 24,
                          padding: EdgeInsets.zero,
                          style: foodIconSize(28, 28),
                        ),
                      ]),
                    ])),
          ),
        ),
      );

  Widget _navTab(String label, IconData icon, VoidCallback? onTap,
      {bool selected = false}) {
    final color = selected ? foodOrange : foodMuted;
    return Expanded(
        child: Semantics(
            selected: selected,
            child: InkWell(
              canRequestFocus: onTap != null,
              onTap: onTap,
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(icon, color: color, size: 22),
                  const SizedBox(height: 3),
                  Text(label,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11, color: color)),
                ]),
              ),
            )));
  }

  void _goToTop() {
    if (_scroll.hasClients) {
      _scroll.animateTo(0,
          duration: const Duration(milliseconds: 220), curve: Curves.easeOut);
    }
  }

  Widget _bottomBar() => Material(
      color: foodPaper,
      child: SafeArea(
        top: false,
        child: Row(children: [
          _navTab('Home', Icons.home_outlined, () {
            _searchFocus.unfocus();
            _goToTop();
          }, selected: true),
          _navTab('Explore', Icons.explore_outlined, () {
            _goToTop();
            _searchFocus.requestFocus();
          }),
          _navTab('Orders', Icons.receipt_long_outlined, null),
          _navTab('Profile', Icons.person_outline, null),
        ]),
      ));

  @override
  Widget build(BuildContext context) {
    final count = _cart.fold<int>(0, (sum, line) => sum + line.quantity);
    final visible = foodMenu
        .where((item) =>
            item.name.toLowerCase().contains(_query) &&
            (_category == 'All' || item.id == _categoryIds[_category]))
        .toList();
    return phoneFrame(Scaffold(
      backgroundColor: foodBackground,
      bottomNavigationBar: _bottomBar(),
      body: SafeArea(
          bottom: false,
          child: LayoutBuilder(builder: (context, space) {
            final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
            final columns = space.maxWidth >= 310 && scale <= 1.35 ? 2 : 1;
            final cardWidth =
                (space.maxWidth - 48 - (columns - 1) * 16) / columns;
            final photoHeight =
                ((cardWidth - 24) / 1.54).clamp(45, 195).toDouble();
            final cardHeight = photoHeight +
                96 +
                (scale > 1 ? (scale - 1) * 100 : 0) +
                (columns == 2 && cardWidth < 150 ? 18 : 0);
            return CustomScrollView(
                controller: _scroll,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                slivers: [
                  SliverToBoxAdapter(
                      child: Column(children: [
                    _header(count),
                    _search(),
                    const SizedBox(height: 4),
                    _categories(),
                    const SizedBox(height: 12),
                    _offerBanner(),
                  ])),
                  if (visible.isEmpty)
                    const SliverToBoxAdapter(
                        child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Text('No dishes found',
                                style: TextStyle(color: foodMuted))))
                  else
                    SliverPadding(
                        padding: const EdgeInsets.all(24),
                        sliver: SliverGrid.builder(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: columns,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                  mainAxisExtent: cardHeight),
                          itemCount: visible.length,
                          itemBuilder: (context, i) => _mealCard(visible[i]),
                        )),
                ]);
          })),
    ));
  }
}

