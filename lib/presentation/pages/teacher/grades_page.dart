import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../data/models/group_student_model.dart';
import '../../blocs/teacher/teacher_cubit.dart';

class TeacherGradesPage extends StatefulWidget {
  final int groupId;
  final String groupName;

  const TeacherGradesPage({
    super.key,
    required this.groupId,
    required this.groupName,
  });

  @override
  State<TeacherGradesPage> createState() => _TeacherGradesPageState();
}

class _TeacherGradesPageState extends State<TeacherGradesPage> {
  int _selectedCut = 1;
  bool _needsReset = false; // ← flag para saber cuándo reiniciar controladores

  final Map<int, TextEditingController> _followControllers = {};
  final Map<int, TextEditingController> _examControllers = {};

  static const Color primaryColor = Color(0xFF0B2463);
  static const Color goldColor = Color(0xFFC8922A);

  @override
  void initState() {
    super.initState();
    context.read<TeacherCubit>().loadGroupStudents(widget.groupId);
  }

  @override
  void dispose() {
    for (var c in _followControllers.values) c.dispose();
    for (var c in _examControllers.values) c.dispose();
    super.dispose();
  }

  String _followValue(GroupStudentModel s) {
    switch (_selectedCut) {
      case 1:
        return s.cut1Follow?.toStringAsFixed(1) ?? '0.0';
      case 2:
        return s.cut2Follow?.toStringAsFixed(1) ?? '0.0';
      case 3:
        return s.cut3Follow?.toStringAsFixed(1) ?? '0.0';
      default:
        return '0.0';
    }
  }

  String _examValue(GroupStudentModel s) {
    switch (_selectedCut) {
      case 1:
        return s.cut1Exam?.toStringAsFixed(1) ?? '0.0';
      case 2:
        return s.cut2Exam?.toStringAsFixed(1) ?? '0.0';
      case 3:
        return s.cut3Exam?.toStringAsFixed(1) ?? '0.0';
      default:
        return '0.0';
    }
  }

  void _resetControllers(List<GroupStudentModel> students) {
    for (var c in _followControllers.values) c.dispose();
    for (var c in _examControllers.values) c.dispose();
    _followControllers.clear();
    _examControllers.clear();
    for (var s in students) {
      _followControllers[s.enrollmentId] = TextEditingController(
        text: _followValue(s),
      );
      _examControllers[s.enrollmentId] = TextEditingController(
        text: _examValue(s),
      );
    }
  }

  Future<void> _saveGrades(List<GroupStudentModel> students) async {
    int updatedCount = 0;

    for (var student in students) {
      final id = student.enrollmentId;
      final followVal =
          double.tryParse(_followControllers[id]?.text ?? '') ?? 0.0;
      final examVal = double.tryParse(_examControllers[id]?.text ?? '') ?? 0.0;

      if (followVal < 0 || followVal > 5) {
        _showError(
          'Seguimiento de ${student.firstName} debe estar entre 0.0 y 5.0',
        );
        return;
      }
      if (examVal < 0 || examVal > 5) {
        _showError('Examen de ${student.firstName} debe estar entre 0.0 y 5.0');
        return;
      }

      // ← FIX: solo enviar el corte seleccionado, los demás como null
      // El backend conserva los valores anteriores cuando recibe null
      final Map<String, dynamic> gradeData = {
        'cut1Follow': _selectedCut == 1 ? followVal : null,
        'cut1Exam': _selectedCut == 1 ? examVal : null,
        'cut2Follow': _selectedCut == 2 ? followVal : null,
        'cut2Exam': _selectedCut == 2 ? examVal : null,
        'cut3Follow': _selectedCut == 3 ? followVal : null,
        'cut3Exam': _selectedCut == 3 ? examVal : null,
      };

      // ← FIX: eliminar los null antes de enviar para que el backend
      // detecte correctamente qué campos actualizar
      gradeData.removeWhere((key, value) => value == null);

      await context.read<TeacherCubit>().submitGrade(
        enrollmentId: id,
        groupId: widget.groupId,
        gradeData: gradeData,
      );
      updatedCount++;
    }

    if (updatedCount > 0 && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Corte $_selectedCut guardado para $updatedCount estudiantes ✓',
          ),
          backgroundColor: primaryColor,
        ),
      );

      _needsReset = true;
      // ← FIX: recargar y esperar para que el BlocBuilder
      // reciba los datos actualizados antes de resetear controladores
      await context.read<TeacherCubit>().loadGroupStudents(widget.groupId);
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Calificar',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            Text(
              widget.groupName,
              style: TextStyle(
                fontSize: 11,
                color: Colors.white.withValues(alpha: 0.8),
              ),
            ),
          ],
        ),
      ),
      body: BlocBuilder<TeacherCubit, TeacherState>(
        builder: (context, state) {
          if (state is TeacherLoading) {
            return const Center(
              child: CircularProgressIndicator(color: primaryColor),
            );
          }

          if (state is TeacherError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Colors.red),
                  const SizedBox(height: 12),
                  Text(
                    state.message,
                    style: const TextStyle(color: Colors.red),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context
                        .read<TeacherCubit>()
                        .loadGroupStudents(widget.groupId),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          if (state is TeacherStudentsLoaded) {
            if (state.students.isEmpty) {
              return const Center(
                child: Text('No hay estudiantes en este grupo.'),
              );
            }

            // Primera carga O después de guardar → reiniciar controladores
            if (_followControllers.isEmpty || _needsReset) {
              _needsReset = false;
              _resetControllers(state.students);
            }

            return Column(
              children: [
                // ── Banner de ponderación ──────────────────
                Container(
                  color: const Color(0xFFFFF8EC),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        size: 16,
                        color: goldColor,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _selectedCut < 3
                              ? 'Corte $_selectedCut: Seguimiento 15% + Parcial 20% — escala 0 a 5'
                              : 'Corte 3: Seguimiento 10% + Parcial 20% — escala 0 a 5',
                          style: const TextStyle(
                            fontSize: 11,
                            color: goldColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Selector de corte ──────────────────────
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    border: Border(
                      bottom: BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                  child: Row(
                    children: [1, 2, 3].map((cut) {
                      final isSelected = _selectedCut == cut;
                      return Expanded(
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              _selectedCut = cut;
                              _resetControllers(state.students);
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              border: Border(
                                bottom: BorderSide(
                                  color: isSelected
                                      ? primaryColor
                                      : Colors.transparent,
                                  width: 2.5,
                                ),
                              ),
                            ),
                            child: Text(
                              'Corte $cut',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: isSelected
                                    ? primaryColor
                                    : Colors.grey.shade500,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                // ── Lista de estudiantes ───────────────────
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    itemCount: state.students.length,
                    itemBuilder: (context, i) {
                      final student = state.students[i];
                      final id = student.enrollmentId;

                      // Crear controlador si no existe
                      if (!_followControllers.containsKey(id)) {
                        _followControllers[id] = TextEditingController(
                          text: _followValue(student),
                        );
                        _examControllers[id] = TextEditingController(
                          text: _examValue(student),
                        );
                      }

                      return GestureDetector(
                        onTap: () => _showStudentDetail(context, student),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Row(
                            children: [
                              CircleAvatar(
                                backgroundColor: const Color(0xFFEFF3FF),
                                radius: 20,
                                child: Text(
                                  student.firstName.isNotEmpty
                                      ? student.firstName[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                    color: primaryColor,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${student.firstName} ${student.lastName}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      ),
                                    ),
                                    Text(
                                      'Cód: ${student.code}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey.shade500,
                                      ),
                                    ),
                                    if (student.score != null)
                                      Text(
                                        'Definitiva: ${student.score!.toStringAsFixed(2)}',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: student.score! >= 3.0
                                              ? Colors.green
                                              : Colors.red,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              // Toca el icono para ver detalle
                              IconButton(
                                icon: const Icon(
                                  Icons.info_outline,
                                  size: 18,
                                  color: goldColor,
                                ),
                                onPressed: () =>
                                    _showStudentDetail(context, student),
                                tooltip: 'Ver detalle',
                              ),
                              _buildGradeField(
                                controller: _followControllers[id]!,
                                label: 'Seg.',
                              ),
                              const SizedBox(width: 6),
                              _buildGradeField(
                                controller: _examControllers[id]!,
                                label: 'Examen',
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // ── Botón guardar ──────────────────────────
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(color: Colors.grey.shade100),
                    ),
                  ),
                  child: ElevatedButton.icon(
                    onPressed: () => _saveGrades(state.students),
                    icon: const Icon(Icons.save_outlined),
                    label: Text(
                      'Guardar Corte $_selectedCut',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          return const Center(child: Text('Cargando estudiantes...'));
        },
      ),
    );
  }

  // ── Dialog de detalle del estudiante con todos los cortes ──
  void _showStudentDetail(BuildContext context, GroupStudentModel student) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),

            // Nombre
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFEFF3FF),
                  radius: 24,
                  child: Text(
                    student.firstName[0].toUpperCase(),
                    style: const TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${student.firstName} ${student.lastName}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: primaryColor,
                        ),
                      ),
                      Text(
                        'Cód: ${student.code}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Cortes
            _CutRow(
              'Corte 1 (35%)',
              follow: student.cut1Follow,
              exam: student.cut1Exam,
              pct: [0.15, 0.20],
            ),
            const SizedBox(height: 10),
            _CutRow(
              'Corte 2 (35%)',
              follow: student.cut2Follow,
              exam: student.cut2Exam,
              pct: [0.15, 0.20],
            ),
            const SizedBox(height: 10),
            _CutRow(
              'Corte 3 (30%)',
              follow: student.cut3Follow,
              exam: student.cut3Exam,
              pct: [0.10, 0.20],
            ),
            const Divider(height: 24),

            // Definitiva
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'NOTA DEFINITIVA',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    letterSpacing: 0.5,
                  ),
                ),
                Text(
                  student.score != null
                      ? student.score!.toStringAsFixed(2)
                      : '—',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                    color: student.score != null && student.score! >= 3.0
                        ? Colors.green
                        : Colors.red,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildGradeField({
    required TextEditingController controller,
    required String label,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        SizedBox(
          width: 52,
          height: 36,
          child: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: primaryColor,
            ),
            decoration: InputDecoration(
              contentPadding: EdgeInsets.zero,
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ── Widget de fila de corte ────────────────────────────────────
class _CutRow extends StatelessWidget {
  final String title;
  final double? follow;
  final double? exam;
  final List<double> pct;

  const _CutRow(
    this.title, {
    required this.follow,
    required this.exam,
    required this.pct,
  });

  double get _aporte => ((follow ?? 0) * pct[0]) + ((exam ?? 0) * pct[1]);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 11,
              color: Color(0xFF0B2463),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _SubItem('Seguimiento', follow?.toStringAsFixed(1) ?? '0.0'),
              _SubItem('Examen', exam?.toStringAsFixed(1) ?? '0.0'),
              _SubItem('Aporte', _aporte.toStringAsFixed(2), isTotal: true),
            ],
          ),
        ],
      ),
    );
  }
}

class _SubItem extends StatelessWidget {
  final String label, value;
  final bool isTotal;
  const _SubItem(this.label, this.value, {this.isTotal = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 10, color: Colors.grey.shade500),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.w500,
            color: isTotal ? Colors.green.shade700 : Colors.black87,
          ),
        ),
      ],
    );
  }
}
