import 'package:material_ui/material_ui.dart';

import '../datos/tienda.dart';

/// Da a las pantallas acceso a la tienda.
class Ambito extends InheritedWidget {
  const Ambito({super.key, required this.tienda, required super.child});
  final Tienda tienda;

  static Ambito de(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Ambito>()!;

  @override
  bool updateShouldNotify(Ambito anterior) => tienda != anterior.tienda;
}
