import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/students/student_cubit.dart';
import '../../../core/di/injection.dart';
import '../../../data/repositories/student_repository.dart';
import '../../../data/models/grade_model.dart';
import '../../widgets/app_drawer.dart'; // Importamos el menú lateral institucional

class GradesPage extends StatelessWidget {
  const GradesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => StudentCubit(sl<StudentRepository>())..loadGrades(),
      child: const _GradesView(),
    );
  }
}

class _GradesView extends StatelessWidget {
  const _GradesView();

  @override
  Widget build(BuildContext context) {
    const primaryVinotinto = Color(
      0xFF621926,
    ); // Vinotinto institucional limpio

    return Scaffold(
      backgroundColor: const Color(
        0xFFF8FAFC,
      ), // Fondo gris muy claro minimalista
      drawer: const AppDrawer(), // Agregamos el menú lateral aquí
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        // Agregamos el disparador seguro para abrir el Drawer
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: Color(0xFF1E293B)),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: const Text(
          'Mis Notas',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
            fontSize: 16, // Consistencia de tamaño de fuente a 16pt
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
                child: Text(
                  state.message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: primaryVinotinto,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            );
          }
          if (state is StudentGradesLoaded) {
            return _GradesContent(grades: state.grades, average: state.average);
          }
          return const SizedBox();
        },
      ),
    );
  }
}

class _GradesContent extends StatelessWidget {
  final List<GradeModel> grades;
  final double average;
  const _GradesContent({required this.grades, required this.average});

  Color _gradeColor(double? score) {
    if (score == null) return const Color(0xFF94A3B8); // Gris neutro
    if (score >= 4.0) return const Color(0xFF0F766E); // Verde ejecutivo calmo
    if (score >= 3.0) return const Color(0xFFB45309); // Ámbar / Oro quemado
    return const Color(0xFF941B2E); // Vinotinto / Alerta
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      physics: const BouncingScrollPhysics(),
      children: [
        // Tarjeta de promedio ejecutiva (estilo dashboard)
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
                'PROMEDIO SEMESTRAL',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF64748B),
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                average.toStringAsFixed(2),
                style: const TextStyle(
                  fontSize: 44,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF1E293B),
                  letterSpacing: -1,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                average >= 4.0
                    ? '▲ Excelente rendimiento'
                    : average >= 3.0
                    ? '● Buen rendimiento'
                    : '▼ Necesita mejorar',
                style: TextStyle(
                  color: _gradeColor(average),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Título de la lista
        const Text(
          'Por asignatura',
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 12),

        // Lista de notas mapeada directamente desde tus datos funcionales
        ...grades.map((g) => _GradeCard(grade: g, color: _gradeColor(g.score))),
      ],
    );
  }
}

class _GradeCard extends StatelessWidget {
  final GradeModel grade;
  final Color color;
  const _GradeCard({required this.grade, required this.color});

  @override
  Widget build(BuildContext context) {
    final score = grade.score;
    final pct = score != null ? (score / 5.0).clamp(0.0, 1.0) : 0.0;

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
                        grade.courseName,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        grade.courseCode.toUpperCase(),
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
                  score != null ? score.toStringAsFixed(1) : 'Sin nota',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Barra de progreso estilizada
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: pct,
                backgroundColor: const Color(0xFFF1F5F9),
                color: color,
                minHeight: 5,
              ),
            ),

            if (grade.remarks != null && grade.remarks!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Obs: ${grade.remarks}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
