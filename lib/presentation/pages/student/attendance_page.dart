import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/students/student_cubit.dart';
import '../../../core/di/injection.dart';
import '../../../data/repositories/student_repository.dart';
import '../../../data/models/attendance_model.dart';
import '../../widgets/app_drawer.dart'; // Importamos el menú lateral

class AttendancePage extends StatelessWidget {
  const AttendancePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => StudentCubit(sl<StudentRepository>())..loadAttendance(),
      child: const _AttendanceView(),
    );
  }
}

class _AttendanceView extends StatelessWidget {
  const _AttendanceView();

  @override
  Widget build(BuildContext context) {
    const primaryVinotinto = Color(0xFF621926);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      drawer: const AppDrawer(), // Agregamos el Drawer institucional aquí
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        // Reemplazamos el botón nativo por el ícono de menú integrado de forma segura
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: Color(0xFF1E293B)),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: const Text(
          'Mi Asistencia',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
            fontSize: 16, // Ajustado a 16 para unificar la escala visual
          ),
        ),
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
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline_rounded,
                      size: 48,
                      color: primaryVinotinto,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      state.message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: primaryVinotinto,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryVinotinto,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        elevation: 0,
                      ),
                      onPressed: () =>
                          context.read<StudentCubit>().loadAttendance(),
                      child: const Text(
                        'Reintentar',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }
          if (state is StudentAttendanceLoaded) {
            return _AttendanceContent(attendance: state.attendance);
          }
          return const SizedBox();
        },
      ),
    );
  }
}

class _AttendanceContent extends StatelessWidget {
  final List<AttendanceModel> attendance;
  const _AttendanceContent({required this.attendance});

  Color _color(int? pct) {
    if (pct == null) return const Color(0xFF94A3B8);
    if (pct >= 80) return const Color(0xFF0F766E);
    if (pct >= 70) return const Color(0xFFB45309);
    return const Color(0xFF941B2E);
  }

  @override
  Widget build(BuildContext context) {
    if (attendance.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.fact_check_outlined, size: 56, color: Color(0xFF94A3B8)),
            SizedBox(height: 12),
            Text(
              'Sin registros de asistencia',
              style: TextStyle(
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      );
    }

    final withData = attendance.where((a) => a.percentage != null).toList();
    final avgPct = withData.isEmpty
        ? null
        : withData.fold(0, (s, a) => s + a.percentage!) ~/ withData.length;

    return ListView(
      padding: const EdgeInsets.all(20),
      physics: const BouncingScrollPhysics(),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFEDF2F7)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              const Text(
                'ASISTENCIA GENERAL',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF64748B),
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                avgPct != null ? '$avgPct%' : '—',
                style: TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w900,
                  color: avgPct != null
                      ? _color(avgPct)
                      : const Color(0xFF1E293B),
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                avgPct == null
                    ? 'Sin registros aún'
                    : avgPct >= 80
                    ? '✓ Asistencia al día'
                    : avgPct >= 70
                    ? '⚠ Riesgo de pérdida'
                    : '✗ Asistencia crítica',
                style: TextStyle(
                  color: _color(avgPct),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Por asignatura',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 12),
        ...attendance.map(
          (a) => _AttendanceCard(item: a, color: _color(a.percentage)),
        ),
      ],
    );
  }
}

class _AttendanceCard extends StatelessWidget {
  final AttendanceModel item;
  final Color color;
  const _AttendanceCard({required this.item, required this.color});

  @override
  Widget build(BuildContext context) {
    final pct = item.percentage;
    final progress = pct != null ? (pct / 100).clamp(0.0, 1.0) : 0.0;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDF2F7)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.01),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.courseName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.courseCode.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  pct != null ? '$pct%' : '—',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: progress,
                backgroundColor: const Color(0xFFF1F5F9),
                color: color,
                minHeight: 5,
              ),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _StatChip('${item.present} presentes', const Color(0xFF0F766E)),
                _StatChip('${item.absent} ausentes', const Color(0xFF941B2E)),
                _StatChip('${item.excused} excusadas', const Color(0xFFB45309)),
                _StatChip('${item.total} totales', const Color(0xFF64748B)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final Color color;
  const _StatChip(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
