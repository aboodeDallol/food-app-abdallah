import 'package:material_ui/material_ui.dart';

import '../models/food_item.dart';

const foodBackground = Color(0xFFF8F5F0);
const foodPaper = Color(0xFFFFFFFF);
const foodInk = Color(0xFF191614);
const foodMuted = Color(0xFF706963);
const foodBorder = Color(0xFFE6DED5);
const foodOrange = Color(0xFFF97316);
const foodStar = Color(0xFFF5A019);

const _photos = {
  'burger': 'assets/images/Truffle Burger.png',
  'pizza': 'assets/images/pizza.png',
  'pasta': 'assets/images/pasta.png',
  'bowl': 'assets/images/bowl.png',
};

String dishTitle(FoodItem item) =>
    item.id == 'burger' ? 'Truffle Smash Burger' : item.name;

// All three screens share the same surface and stay phone-sized on desktop.
Widget phoneFrame(Widget child) => ColoredBox(
      color: foodBackground,
      child: Center(
          child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420), child: child)),
    );

Widget foodPhoto(String id, {double radius = 10}) {
  const fallback = ColoredBox(
    color: foodBorder,
    child: Center(child: Icon(Icons.restaurant, color: foodMuted)),
  );
  final asset = _photos[id];
  return ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: asset == null
        ? fallback
        : Image.asset(
            asset,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            excludeFromSemantics: true,
            errorBuilder: (context, error, trace) => fallback,
          ),
  );
}

BoxDecoration foodCardDecoration() => BoxDecoration(
      color: foodPaper,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: foodBorder),
      boxShadow: const [
        BoxShadow(color: Color(0x110F0B09), blurRadius: 9, offset: Offset(0, 3))
      ],
    );

AppBar foodHeader(BuildContext context, String title,
        {Widget? action, bool divider = false}) =>
    AppBar(
      title: Text(title,
          style: const TextStyle(
              fontSize: 18, fontWeight: FontWeight.w700, color: foodInk)),
      centerTitle: true,
      backgroundColor: foodBackground,
      foregroundColor: foodInk,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: IconButton(
          tooltip: 'Back',
          onPressed: () => Navigator.maybePop(context),
          icon: const Icon(Icons.chevron_left)),
      actions: action == null
          ? null
          : [Padding(padding: const EdgeInsets.only(right: 8), child: action)],
      bottom: divider
          ? const PreferredSize(
              preferredSize: Size.fromHeight(1),
              child: ColoredBox(
                  color: foodBorder,
                  child: SizedBox(width: double.infinity, height: 1)))
          : null,
    );

Widget foodFooter(String label, VoidCallback? onPressed) => DecoratedBox(
      decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: foodBorder))),
      child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Builder(
                builder: (context) => FilledButton(
                      onPressed: onPressed,
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(double.infinity, 44),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 8),
                        backgroundColor: foodOrange,
                        disabledBackgroundColor: foodOrange,
                        foregroundColor: Colors.white,
                        disabledForegroundColor: Colors.white,
                        textStyle: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(
                                fontSize: 16, fontWeight: FontWeight.w700),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: Text(label, textAlign: TextAlign.center),
                    )),
          )),
    );

// A shared minus/number/plus control keeps both screens consistent.
class FoodCounter extends StatelessWidget {
  const FoodCounter(
      {super.key,
      required this.quantity,
      required this.onPlus,
      required this.onMinus,
      this.compact = false});
  final int quantity;
  final VoidCallback onPlus;
  final VoidCallback? onMinus;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final button = compact ? 30.0 : 43.0;
    return DecoratedBox(
      decoration: BoxDecoration(
          color: foodPaper,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: foodBorder)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxWidth: compact ? 150 : 170, minHeight: compact ? 30 : 42),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          _control('Decrease quantity', Icons.remove, onMinus, button),
          Flexible(
              child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 11),
                  child: Text(
                    '$quantity',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: compact ? 14 : 15,
                        color: foodInk),
                    softWrap: true,
                  ))),
          _control('Increase quantity', Icons.add, onPlus, button),
        ]),
      ),
    );
  }

  Widget _control(
          String label, IconData icon, VoidCallback? onPressed, double width) =>
      IconButton(
        tooltip: label,
        onPressed: onPressed,
        color: foodInk,
        iconSize: compact ? 16 : 17,
        visualDensity: VisualDensity.standard,
        padding: EdgeInsets.zero,
        style: foodIconSize(width, compact ? 30 : 42),
        icon: Icon(icon),
      );
}

ButtonStyle foodIconSize(double width, double height) => IconButton.styleFrom(
      minimumSize: Size(width, height),
      fixedSize: Size(width, height),
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.standard,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );

