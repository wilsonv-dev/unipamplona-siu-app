import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/teacher/teacher_cubit.dart';
import 'grades_page.dart'; // Asegúrate de importar tu planilla de ráfaga si no usas GoRouter para ella
import 'student_detail_page.dart';

class GroupStudentsPage extends StatefulWidget {
  final int groupId;
  final String groupName;

  const GroupStudentsPage({
    super.key,
    required this.groupId,
    required this.groupName,
  });

  @override
  State<GroupStudentsPage> createState() => _GroupStudentsPageState();
}

class _GroupStudentsPageState extends State<GroupStudentsPage> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    // 📡 Notificamos al Cubit que cargue los estudiantes reales de este grupo al entrar
    context.read<TeacherCubit>().loadGroupStudents(widget.groupId);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryVinotinto = Color(0xFF6A1B29);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: primaryVinotinto),
          onPressed: () => context.pop(),
        ),
        title: Text(
          widget.groupName,
          style: const TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.w900,
            fontSize: 18,
          ),
        ),
      ),
      body: Column(
        children: [
          // 📊 SECCIÓN DE ACCIONES (Botones superiores grandes y minimalistas)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              children: [
                // Botón de Asistencia
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: primaryVinotinto,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                    ),
                    icon: const Icon(Icons.how_to_reg_rounded, size: 20),
                    label: const Text(
                      'Asistencia',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    onPressed: () {
                      context.push(
                        '/teacher/attendance',
                        extra: {
                          'groupId': widget.groupId,
                          'groupName': widget.groupName,
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(width: 12),

                // Botón de Calificar (¡Ahora sí conecta a la planilla de ráfaga!)
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryVinotinto,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(
                      Icons.playlist_add_check_circle_rounded,
                      size: 20,
                    ),
                    label: const Text(
                      'Calificar',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => BlocProvider.value(
                            value: context
                                .read<
                                  TeacherCubit
                                >(), // <-- Pasamos el mismo Cubit que ya lee los estudiantes
                            child: TeacherGradesPage(
                              groupId: widget.groupId,
                              groupName: widget.groupName,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),

          // 🔍 BARRA DE BÚSQUEDA MINIMALISTA
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              controller: _searchCtrl,
              onChanged: (val) =>
                  setState(() => _searchQuery = val.toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Buscar estudiante por nombre o código...',
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: Color(0xFF64748B),
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.clear_rounded,
                          size: 18,
                          color: Color(0xFF64748B),
                        ),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                fillColor: Colors.white,
                filled: true,
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // 👥 LISTADO DE ESTUDIANTES REAL CON BLOC
          Expanded(
            child: BlocBuilder<TeacherCubit, TeacherState>(
              builder: (context, state) {
                if (state is TeacherLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: primaryVinotinto),
                  );
                }

                if (state is TeacherError) {
                  return Center(
                    child: Text(
                      state.message,
                      style: const TextStyle(
                        color: primaryVinotinto,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  );
                }

                if (state is TeacherStudentsLoaded) {
                  final filteredStudents = state.students.where((item) {
                    final name = (item.fullName).toString().toLowerCase();
                    final code = (item.code).toString().toLowerCase();
                    return name.contains(_searchQuery) ||
                        code.contains(_searchQuery);
                  }).toList();

                  if (filteredStudents.isEmpty) {
                    return const Center(
                      child: Text(
                        'No se encontraron estudiantes.',
                        style: TextStyle(color: Colors.grey),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredStudents.length,
                    itemBuilder: (context, index) {
                      final student = filteredStudents[index];

                      final String studentName = student.fullName;
                      final String studentCode = student.code;

                      final double currentGrade = (student.score ?? 0.0)
                          .toDouble();

                      return Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.01),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          leading: CircleAvatar(
                            backgroundColor: const Color(0xFFF1F5F9),
                            child: Text(
                              studentName.isNotEmpty ? studentName[0] : 'E',
                              style: const TextStyle(
                                color: Color(0xFF475569),
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          title: Text(
                            studentName,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E293B),
                              fontSize: 14,
                            ),
                          ),
                          subtitle: Text(
                            'Código: $studentCode',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF64748B),
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  currentGrade.toStringAsFixed(1),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: currentGrade >= 3.0
                                        ? Colors.blue[700]
                                        : primaryVinotinto,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: Colors.grey,
                              ),
                            ],
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => StudentDetailPage(
                                  student: student, // ← pasa el modelo completo
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                }

                return const Center(
                  child: Text(
                    'Selecciona un grupo válido.',
                    style: TextStyle(color: Colors.grey),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
