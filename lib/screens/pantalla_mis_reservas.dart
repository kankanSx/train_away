import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../models/reserva.dart';
import '../models/reservas_model.dart';
import '../widgets/cabecera_train_away.dart';
import '../widgets/menu_lateral.dart';

class PantallaMisReservas extends StatelessWidget {
  const PantallaMisReservas({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CabeceraTrainAway(),
      endDrawer: const MenuLateral(),
      body: FutureBuilder<List<Reserva>>(
        future: context.watch<ReservasModel>().listar(),
        builder: (context, consulta) {
          if (consulta.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (consulta.hasError) {
            return const Center(
              child: Text('No se pudieron cargar las reservas.'),
            );
          }
          final reservas = consulta.data!;
          if (reservas.isEmpty) {
            return const Center(
              child: Text('Todavía no tienes reservas guardadas.'),
            );
          }
          return ListView(
            children: [
              for (final reserva in reservas)
                ListTile(
                  title: Text(
                    '${reserva.origen.nombre} → ${reserva.destino.nombre}',
                  ),
                  subtitle: Text(
                    '${reserva.fechaComoTexto()} · ${reserva.hora}',
                  ),
                  onTap: () => context.push('/mis-reservas/${reserva.id}'),
                ),
            ],
          );
        },
      ),
    );
  }
}

class PantallaDetalleReserva extends StatefulWidget {
  const PantallaDetalleReserva({super.key, required this.id});

  final int? id;

  @override
  State<PantallaDetalleReserva> createState() => _PantallaDetalleReservaState();
}

class _PantallaDetalleReservaState extends State<PantallaDetalleReserva> {
  late final _consulta = _buscarReserva();

  Future<Reserva?> _buscarReserva() async {
    final id = widget.id;
    if (id == null) return null;
    return context.read<ReservasModel>().buscarPorId(id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CabeceraTrainAway(),
      endDrawer: const MenuLateral(),
      body: FutureBuilder<Reserva?>(
        future: _consulta,
        builder: (context, consulta) {
          if (consulta.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (consulta.hasError) {
            return const Center(
              child: Text('No se pudo consultar la reserva.'),
            );
          }
          final reserva = consulta.data;
          if (reserva == null) {
            return const Center(child: Text('No se encontró esta reserva.'));
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text('Origen: ${reserva.origen.nombre}'),
              Text('Destino: ${reserva.destino.nombre}'),
              Text('Salida: ${reserva.fechaComoTexto()} a las ${reserva.hora}'),
              Text('Pasajeros: ${reserva.pasajeros}'),
              Text('Categoría: ${reserva.categoria.nombre}'),
              const Text('Opciones de viaje:'),
              if (reserva.opciones.isEmpty) const Text('Sin opciones extra'),
              for (final opcion in reserva.opciones) Text(opcion.nombre),
            ],
          );
        },
      ),
    );
  }
}
