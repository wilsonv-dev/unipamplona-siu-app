import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../widgets/app_drawer.dart';
import '../../blocs/students/student_cubit.dart';
import '../../../core/di/injection.dart';
import '../../../data/repositories/student_repository.dart';
import '../../../data/models/schedule_model.dart';

class SchedulePage extends StatelessWidget {
  const SchedulePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => StudentCubit(sl<StudentRepository>())..loadSchedule(),
      child: const _ScheduleView(),
    );
  }
}

class _ScheduleView extends StatefulWidget {
  const _ScheduleView();

  @override
  State<_ScheduleView> createState() => _ScheduleViewState();
}

class _ScheduleViewState extends State<_ScheduleView> {
  String _selectedDay = 'LUN';

  final _days = const [
    ('LUN', 'Lun'),
    ('MAR', 'Mar'),
    ('MIÉ', 'Mié'),
    ('JUE', 'Jue'),
    ('VIE', 'Vie'),
    ('SÁB', 'Sáb'), // Agregamos Sábado por si tienes laboratorios o electivas
  ];

  @override
  Widget build(BuildContext context) {
    const primaryVinotinto = Color.fromARGB(255, 98, 25, 38);

    return Scaffold(
      backgroundColor: const Color(
        0xFFF8FAFC,
      ), // Mismo fondo limpio del Dashboard
      drawer: const AppDrawer(), // Integrado tu menú inteligente global
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: primaryVinotinto),
        title: const Text(
          'Mi Horario',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.w800,
            fontSize: 20,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              backgroundColor: primaryVinotinto.withValues(alpha: 0.1),
              child: const Icon(
                Icons.calendar_today_rounded,
                color: primaryVinotinto,
                size: 20,
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<StudentCubit, StudentState>(
        builder: (context, state) {
          if (state is StudentLoading || state is StudentInitial) {
            return const Center(
              child: CircularProgressIndicator(color: primaryVinotinto),
            );
          }
          if (state is StudentError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 54,
                    color: primaryVinotinto,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    state.message,
                    style: const TextStyle(
                      color: primaryVinotinto,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            );
          }
          if (state is StudentScheduleLoaded) {
            // Filtrado exacto basado en tu ScheduleModel
            final List<ScheduleModel> filtered = state.schedule
                .where(
                  (s) => s.dayOfWeek.toString().toUpperCase() == _selectedDay,
                )
                .toList();

            // Ordenamiento cronológico seguro
            filtered.sort((a, b) => a.startTime.compareTo(b.startTime));

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // 1. Selector de Días Ejecutivo en Fila Horizontal Estilo Cápsula
                SliverToBoxAdapter(
                  child: Container(
                    height: 56,
                    margin: const EdgeInsets.symmetric(vertical: 16),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: _days.length,
                      itemBuilder: (context, index) {
                        final day = _days[index];
                        final isSelected = _selectedDay == day.$1;

                        return GestureDetector(
                          onTap: () => setState(() => _selectedDay = day.$1),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 65,
                            margin: const EdgeInsets.only(right: 10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? primaryVinotinto
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? Colors.transparent
                                    : const Color(0xFFE2E8F0),
                                width: 1,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: primaryVinotinto.withValues(
                                          alpha: 0.25,
                                        ),
                                        blurRadius: 8,
                                        offset: const Offset(0, 4),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Center(
                              child: Text(
                                day.$2,
                                style: TextStyle(
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF475569),
                                  fontWeight: isSelected
                                      ? FontWeight.bold
                                      : FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                // 2. Título de la jornada elegida
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 8,
                    ),
                    child: Text(
                      'Clases programadas',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF1E293B).withValues(alpha: 0.6),
                      ),
                    ),
                  ),
                ),

                // 3. Listado Desplegado de la Agenda del Día
                SliverPadding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 8,
                  ),
                  sliver: filtered.isEmpty
                      ? const SliverToBoxAdapter(
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.all(60),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.event_busy_rounded,
                                    size: 56,
                                    color: Color(0xFF94A3B8),
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    'No tienes compromisos este día.',
                                    style: TextStyle(
                                      color: Color(0xFF64748B),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) => _ScheduleItem(
                              schedule: filtered[index],
                              accentColor: primaryVinotinto,
                            ),
                            childCount: filtered.length,
                          ),
                        ),
                ),
              ],
            );
          }
          return const SizedBox();
        },
      ),
    );
  }
}

// Tarjeta con diseño estilizado a juego con el Dashboard
class _ScheduleItem extends StatelessWidget {
  final ScheduleModel schedule;
  final Color accentColor;

  const _ScheduleItem({required this.schedule, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    final String courseName = schedule.courseName;
    final String startTime = schedule.startTime;
    final String endTime = schedule.endTime;

    String classroom = 'Por asignar';
    try {
      classroom =
          (schedule as dynamic).room ??
          (schedule as dynamic).classroom ??
          'Por asignar';
    } catch (_) {}

    String teacher = 'Docente por asignar';
    try {
      teacher = (schedule as dynamic).teacherName ?? 'Docente por asignar';
    } catch (_) {}

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: .015),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border(left: BorderSide(color: accentColor, width: 4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bloque Superior: Nombre de la Materia
            Text(
              courseName,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 15,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 10),

            // Fila de Atributos Secundarios: Horas y Salón
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.access_time_rounded,
                        size: 14,
                        color: Color(0xFF475569),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '$startTime – $endTime',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF475569),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.room_rounded, size: 14, color: accentColor),
                      const SizedBox(width: 4),
                      Text(
                        'Aula: $classroom',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: accentColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(color: Color(0xFFF1F5F9), height: 1),
            const SizedBox(height: 8),

            // Bloque Inferior: Docente a cargo
            Row(
              children: [
                const Icon(
                  Icons.person_outline_rounded,
                  size: 14,
                  color: Color(0xFF94A3B8),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    teacher,
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
