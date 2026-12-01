// =============================================================================
// pantalla_mis_reservas.dart
// -----------------------------------------------------------------------------
// Muestra las reservas confirmadas y permite consultar su detalle.
// Los datos se recuperan mediante ReservasModel desde el almacenamiento local.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../colores.dart';
import '../models/reserva.dart';
import '../models/reservas_model.dart';
import '../widgets/cabecera_train_away.dart';
import '../widgets/etiqueta.dart';
import '../widgets/menu_lateral.dart';

// =============================================================================
// PANTALLA MIS RESERVAS
// =============================================================================

class PantallaMisReservas extends StatelessWidget {
  const PantallaMisReservas({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CabeceraTrainAway(),
      endDrawer: const MenuLateral(),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
            child: Text(
              'Mis reservas',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: colorPrincipal,
              ),
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Reserva>>(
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

                // Estado vacío: el usuario todavía no tiene reservas.
                if (reservas.isEmpty) {
                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.confirmation_number_outlined,
                            size: 64,
                            color: colorPrincipal,
                          ),
                          SizedBox(height: 20),
                          Text(
                            'Todavía no tienes reservas guardadas.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: colorPrincipal,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Cuando confirmes una reserva, podrás '
                            'consultarla desde esta sección.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                // Listado de reservas confirmadas.
                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  itemCount: reservas.length,
                  itemBuilder: (context, index) {
                    final reserva = reservas[index];

                    return Card(
                      color: Colors.white,
                      elevation: 1,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(color: Colors.grey.shade300),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        leading: const Icon(
                          Icons.train_outlined,
                          color: colorPrincipal,
                          size: 30,
                        ),
                        title: Text(
                          '${reserva.origen.nombre} → '
                          '${reserva.destino.nombre}',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: colorPrincipal,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              const Icon(
                                Icons.calendar_today_outlined,
                                size: 16,
                                color: colorPrincipal,
                              ),
                              Text(reserva.fechaComoTexto()),
                              const Icon(
                                Icons.access_time,
                                size: 16,
                                color: colorPrincipal,
                              ),
                              Text('${reserva.hora}'),
                            ],
                          ),
                        ),
                        trailing: const Icon(
                          Icons.chevron_right,
                          color: colorPrincipal,
                        ),

                        // Se pasa únicamente el identificador de la reserva.
                        onTap: () {
                          context.push('/mis-reservas/${reserva.id}');
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================================
// PANTALLA DETALLE DE RESERVA
// =============================================================================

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
              Row(
                children: [
                  IconButton(
                    tooltip: 'Volver a mis reservas',
                    icon: const Icon(Icons.arrow_back, color: colorPrincipal),
                    onPressed: () {
                      if (context.canPop()) {
                        context.pop();
                      } else {
                        context.go('/mis-reservas');
                      }
                    },
                  ),
                  const Expanded(
                    child: Text(
                      'Detalle de reserva',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: colorPrincipal,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              const Row(
                children: [
                  Icon(Icons.check_circle_outline, color: colorPrincipal),
                  SizedBox(width: 8),
                  Text(
                    'Reserva confirmada',
                    style: TextStyle(
                      color: colorPrincipal,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 8),

              _CampoDetalle(etiqueta: 'Origen', valor: reserva.origen.nombre),

              _CampoDetalle(etiqueta: 'Destino', valor: reserva.destino.nombre),

              _CampoDetalle(
                etiqueta: 'Fecha y hora',
                valor: '${reserva.fechaComoTexto()} - ${reserva.hora}',
              ),

              _CampoDetalle(
                etiqueta: 'Número de pasajeros',
                valor: '${reserva.pasajeros}',
              ),

              _CampoDetalle(
                etiqueta: 'Categoría',
                valor: reserva.categoria.nombre,
              ),

              const Etiqueta('Opciones de viaje'),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (reserva.opciones.isEmpty)
                      const Text(
                        'Sin opciones extra',
                        style: TextStyle(
                          color: colorPrincipal,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    for (final opcion in reserva.opciones)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3),
                        child: Text(
                          opcion.nombre,
                          style: const TextStyle(
                            color: colorPrincipal,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }
}

// =============================================================================
// COMPONENTE VISUAL REUTILIZABLE PARA LOS CAMPOS DEL DETALLE
// =============================================================================

class _CampoDetalle extends StatelessWidget {
  const _CampoDetalle({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Etiqueta(etiqueta),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              valor,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: colorPrincipal,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
