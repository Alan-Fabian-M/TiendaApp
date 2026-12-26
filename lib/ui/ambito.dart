import 'package:material_ui/material_ui.dart';

import '../datos/tienda.dart';
import '../servicios/reconocedor.dart';

/// Da a las pantallas acceso a la tienda y sus servicios.
class Ambito extends InheritedWidget {
  const Ambito({
    super.key,
    required this.tienda,
    required this.reconocedor,
    required super.child,
  });
  final Tienda tienda;
  final Reconocedor reconocedor;

  static Ambito de(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<Ambito>()!;

  @override
  bool updateShouldNotify(Ambito anterior) =>
      tienda != anterior.tienda || reconocedor != anterior.reconocedor;
}
