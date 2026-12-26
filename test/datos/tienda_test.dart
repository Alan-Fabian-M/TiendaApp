import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mi_tienda/datos/modelos.dart';
import 'package:mi_tienda/datos/tienda.dart';

import 'apoyo.dart';

FotoNueva foto(double v) => FotoNueva(
  jpg: Uint8List.fromList([1, 2, 3]),
  vector: Float32List.fromList([v, 1 - v]),
);

void main() {
  late Tienda t;
  var ahora = DateTime(2027, 1, 10, 12);
  setUp(() async {
    ahora = DateTime(2027, 1, 10, 12);
    t = await tiendaDePrueba(reloj: () => ahora);
  });

  Future<int> arroz({int cantidad = 10, int minimo = 5}) => t.crearProducto(
    nombre: 'Arroz',
    precio: 1250,
    cantidad: cantidad,
    stockMinimo: minimo,
  );

  group('productos', () {
    test('se crea con su stock y se busca sin tildes', () async {
      await t.crearProducto(nombre: 'Azúcar blanca', precio: 700, cantidad: 3);
      final x = (await t.productos(buscar: 'blanca AZUCAR')).single;
      expect((x.stock, x.precio, x.stockBajo), (3, 700, true));
      expect(await t.productos(buscar: 'sal'), isEmpty);
    });

    test('las fotos guardan archivo y vector; quitarlas borra ambos', () async {
      final id = await t.crearProducto(
        nombre: 'Té',
        precio: 100,
        fotos: [foto(0.25), foto(0.5)],
      );
      var x = (await t.producto(id))!;
      expect(x.fotos.length, 2);
      expect(await t.archivoFoto(x.fotos.first).exists(), isTrue);
      expect((await t.vectores()).first.$2, [0.25, 0.75]);

      final quitada = x.fotos.first;
      await t.actualizarProducto(
        id,
        nombre: 'Té verde',
        precio: 150,
        stockMinimo: 2,
        quitar: [quitada],
      );
      x = (await t.producto(id))!;
      expect((x.nombre, x.fotos.length), ('Té verde', 1));
      expect(await t.archivoFoto(quitada).exists(), isFalse);
    });

    test('aprende fotos confirmadas hasta el máximo', () async {
      final id = await t.crearProducto(
        nombre: 'Mouse',
        precio: 1500,
        fotos: [foto(0.25)],
      );
      for (var i = 0; i < maximoDeFotos + 3; i++) {
        await t.aprenderFoto(id, foto(0.5));
      }
      expect((await t.producto(id))!.fotos.length, maximoDeFotos);
      expect((await t.vectores()).length, maximoDeFotos);
    });

    test('encuentra y actualiza los vectores de otra versión', () async {
      final id = await t.crearProducto(
        nombre: 'Mouse',
        precio: 1500,
        fotos: [foto(0.25)],
      );
      expect(await t.fotosPorRecalcular(2), isEmpty);
      final vieja = (await t.fotosPorRecalcular(3)).single;
      expect(vieja.productoId, id);
      await t.cambiarVector(vieja.id, Float32List.fromList([1, 2, 3]));
      expect(await t.fotosPorRecalcular(3), isEmpty);
      expect((await t.vectores()).single.$2, [1, 2, 3]);
    });

    test('archivado sale de listas, fotos y avisos', () async {
      final id = await t.crearProducto(
        nombre: 'Pan',
        precio: 100,
        cantidad: 1,
        vence: DateTime(2027, 1, 11),
        fotos: [foto(1)],
      );
      await t.archivarProducto(id);
      expect(await t.productos(), isEmpty);
      expect(await t.vectores(), isEmpty);
      expect(await t.porVencer(), isEmpty);
    });
  });

  group('ventas', () {
    test('descuenta stock y separa efectivo de QR', () async {
      final id = await arroz();
      expect((await t.vender({id: 2}, Pago.efectivo)).total, 2500);
      await t.vender({id: 1}, Pago.qr);
      final r = await t.resumen();
      expect((r.efectivo, r.qr, r.total, r.ventas), (2500, 1250, 3750, 2));
      expect((await t.producto(id))!.stock, 7);
    });

    test('si no alcanza un producto no se guarda nada', () async {
      final a = await arroz();
      final b = await t.crearProducto(nombre: 'Sal', precio: 200, cantidad: 1);
      await expectLater(
        t.vender({a: 1, b: 2}, Pago.efectivo),
        throwsA(isA<StockInsuficiente>()),
      );
      expect((await t.producto(a))!.stock, 10);
      expect(await t.ventas(), isEmpty);
    });

    test('sale primero lo que vence antes y al final lo vencido', () async {
      final id = await arroz(cantidad: 2); // sin vencimiento
      await t.guardarLote(id, cantidad: 2, vence: DateTime(2027, 3, 1));
      await t.guardarLote(id, cantidad: 2, vence: DateTime(2027, 2, 1));
      await t.guardarLote(id, cantidad: 2, vence: DateTime(2027, 1, 1));
      await t.vender({id: 3}, Pago.qr);
      expect(
        [for (final l in await t.lotes(id)) (l.vence?.month, l.cantidad)],
        [(1, 2), (3, 1), (null, 2)],
      );
      await t.vender({id: 3}, Pago.qr);
      expect((await t.lotes(id)).single.vence, DateTime(2027, 1, 1));
    });

    test('anular devuelve cada unidad a su lote, una sola vez', () async {
      final id = await arroz(cantidad: 2);
      await t.guardarLote(id, cantidad: 3, vence: DateTime(2027, 2, 1));
      final v = await t.vender({id: 4}, Pago.efectivo);
      await t.anularVenta(v.id);
      await t.anularVenta(v.id);
      expect([for (final l in await t.lotes(id)) l.cantidad], [3, 2]);
      expect((await t.resumen()).total, 0);
      expect((await t.ventas()).single.anulada, isTrue);
    });

    test('cambiar el precio no cambia las ventas ya hechas', () async {
      final id = await arroz();
      await t.vender({id: 1}, Pago.qr);
      await t.actualizarProducto(
        id,
        nombre: 'Arroz grano',
        precio: 9900,
        stockMinimo: 5,
      );
      final l = (await t.ventas()).single.lineas.single;
      expect((l.nombre, l.precio), ('Arroz', 1250));
    });

    test('avisa stock bajo solo en la venta que lo provoca', () async {
      final id = await arroz(cantidad: 7);
      expect((await t.vender({id: 1}, Pago.qr)).quedaronBajos, isEmpty);
      expect((await t.vender({id: 1}, Pago.qr)).quedaronBajos.single.stock, 5);
      expect((await t.vender({id: 1}, Pago.qr)).quedaronBajos, isEmpty);
    });

    test('el día empieza a medianoche', () async {
      final id = await arroz();
      ahora = DateTime(2027, 1, 9, 23, 59);
      await t.vender({id: 1}, Pago.qr);
      ahora = DateTime(2027, 1, 10, 0, 1);
      expect(await t.ventas(), isEmpty);
      expect((await t.ventas(dias: 2)).length, 1);
      expect((await t.resumen(dias: 7)).total, 1250);
    });
  });

  group('compras', () {
    LineaCompra linea(int id, int n, {DateTime? vence}) =>
        LineaCompra(productoId: id, nombre: '', cantidad: n, vence: vence);

    test('por llegar no suma; al recibirla suma una sola vez', () async {
      final id = await arroz(cantidad: 0);
      final c = await t.crearCompra(
        proveedor: ' ',
        lineas: [linea(id, 12)],
        yaLlego: false,
      );
      expect((await t.producto(id))!.stock, 0);
      final llego = [linea(id, 10, vence: DateTime(2027, 5, 1))];
      await t.recibirCompra(c, llego);
      await t.recibirCompra(c, llego);
      final x = (await t.producto(id))!;
      expect((x.stock, x.vence), (10, DateTime(2027, 5, 1)));
      final compra = (await t.compras()).single;
      expect(
        (compra.estado, compra.unidades, compra.proveedor),
        (EstadoCompra.recibida, 10, null),
      );
    });

    test('ya llegó suma enseguida; cancelada no se puede recibir', () async {
      final id = await arroz(cantidad: 0);
      await t.crearCompra(lineas: [linea(id, 4)], yaLlego: true);
      expect((await t.producto(id))!.stock, 4);
      final c = await t.crearCompra(lineas: [linea(id, 4)], yaLlego: false);
      await t.cancelarCompra(c);
      await t.recibirCompra(c, [linea(id, 4)]);
      expect((await t.producto(id))!.stock, 4);
    });
  });

  test('por vencer incluye hoy, 7 días y vencidos; no 8 ni vendidos', () async {
    final id = await arroz(cantidad: 0);
    for (final d in [9, 10, 17, 18]) {
      await t.guardarLote(id, cantidad: 1, vence: DateTime(2027, 1, d));
    }
    expect([for (final v in await t.porVencer()) v.vence.day], [9, 10, 17]);
    expect((await t.producto(id))!.vencidas, 1);
    await t.vender({id: 4}, Pago.qr);
    expect(await t.porVencer(), isEmpty);
  });

  test('los datos siguen al cerrar y volver a abrir', () async {
    await arroz();
    await t.guardarAjuste('guia', 'vista');
    await t.conBaseCerrada(() async {});
    expect((await t.productos()).single.nombre, 'Arroz');
    expect(await t.ajuste('guia'), 'vista');
  });
}
