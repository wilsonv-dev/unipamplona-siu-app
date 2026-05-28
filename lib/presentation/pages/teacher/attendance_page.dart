import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/teacher/teacher_cubit.dart';
import '../../../core/config/theme.dart';
import '../../../core/di/injection.dart';
import '../../../data/repositories/teacher_repository.dart';

class TeacherAttendancePage extends StatelessWidget {
  final int groupId;
  final String groupName;

  const TeacherAttendancePage({
    super.key,
    required this.groupId,
    required this.groupName,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final today = DateTime.now();
        final date =
            '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
        return TeacherCubit(sl<TeacherRepository>())
          ..loadAttendance(groupId, date);
      },
      child: _AttendanceView(groupId: groupId, groupName: groupName),
    );
  }
}

class _AttendanceView extends StatefulWidget {
  final int groupId;
  final String groupName;

  const _AttendanceView({required this.groupId, required this.groupName});

  @override
  State<_AttendanceView> createState() => _AttendanceViewState();
}

class _AttendanceViewState extends State<_AttendanceView> {
  late DateTime _selectedDate;
  // Mapa de enrollmentId → status seleccionado
  final Map<int, String> _statusMap = {};

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  String get _dateString =>
      '${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}';

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
      builder: (ctx, child) => Theme(
        data: Theme.of(ctx).copyWith(
          colorScheme: const ColorScheme.light(
            primary: AppTheme.navyBlue,
            onPrimary: Colors.white,
            surface: Colors.white,
          ),
        ),
        child: child!,
      ),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _statusMap.clear();
      });
      if (mounted) {
        context.read<TeacherCubit>().loadAttendance(
          widget.groupId,
          _dateString,
        );
      }
    }
  }

  void _saveAttendance() {
    if (_statusMap.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Marca la asistencia de al menos un estudiante'),
          backgroundColor: AppTheme.gold,
        ),
      );
      return;
    }

    final records = _statusMap.entries
        .map((e) => {'enrollmentId': e.key, 'status': e.value})
        .toList();

    context.read<TeacherCubit>().saveAttendance(
      widget.groupId,
      _dateString,
      records,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white, // Fondo plano y limpio
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppTheme.navyBlue,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Pasar Lista',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppTheme.navyBlue,
              ),
            ),
            Text(
              widget.groupName,
              style: TextStyle(
                fontSize: 12,
                color: AppTheme.navyBlue.withValues(alpha: 0.6),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          // Selector de fecha minimalista
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: TextButton.icon(
              onPressed: _pickDate,
              style: TextButton.styleFrom(
                backgroundColor: const Color(0xFFF1F5F9),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
              ),
              icon: const Icon(
                Icons.calendar_today_rounded,
                color: AppTheme.navyBlue,
                size: 14,
              ),
              label: Text(
                '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                style: const TextStyle(
                  color: AppTheme.navyBlue,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
      body: BlocConsumer<TeacherCubit, TeacherState>(
        listener: (context, state) {
          if (state is TeacherAttendanceSaved) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Asistencia guardada correctamente ✓'),
                backgroundColor: AppTheme.navyBlue,
              ),
            );
            context.read<TeacherCubit>().loadAttendance(
              widget.groupId,
              _dateString,
            );
          }
          if (state is TeacherError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.darkRed,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is TeacherLoading || state is TeacherInitial) {
            return const Center(
              child: CircularProgressIndicator(color: AppTheme.navyBlue),
            );
          }
          if (state is TeacherAttendanceLoaded) {
            for (final s in state.students) {
              final id = s['enrollmentId'] as int;
              if (!_statusMap.containsKey(id) && s['status'] != null) {
                _statusMap[id] = s['status'] as String;
              }
            }
            return _AttendanceList(
              students: state.students,
              statusMap: _statusMap,
              onStatusChanged: (enrollmentId, status) {
                setState(() => _statusMap[enrollmentId] = status);
              },
            );
          }
          return const SizedBox();
        },
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.shade100)),
        ),
        child: ElevatedButton.icon(
          onPressed: _saveAttendance,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.navyBlue,
            foregroundColor: Colors.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(Icons.save_rounded, size: 20),
          label: const Text(
            'Guardar asistencia',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }
}

class _AttendanceList extends StatelessWidget {
  final List<dynamic> students;
  final Map<int, String> statusMap;
  final void Function(int enrollmentId, String status) onStatusChanged;

  const _AttendanceList({
    required this.students,
    required this.statusMap,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (students.isEmpty) {
      return const Center(
        child: Text(
          'No hay estudiantes en este grupo',
          style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500),
        ),
      );
    }

    final present = statusMap.values.where((s) => s == 'PRESENT').length;
    final absent = statusMap.values.where((s) => s == 'ABSENT').length;
    final late = statusMap.values.where((s) => s == 'LATE').length;
    final excused = statusMap.values.where((s) => s == 'EXCUSED').length;
    return Column(
      children: [
        // Resumen Superior Neutro y Elegante
        Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC), // Gris ultra-suave neutro
            border: Border(
              bottom: BorderSide(color: Colors.grey.shade100),
            ), // 🛠️ Movido dentro de BoxDecoration
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _SummaryChip('$present', 'Presentes', Colors.green),
              _SummaryChip('$absent', 'Ausentes', AppTheme.darkRed),
              _SummaryChip('$late', 'Tardanzas', AppTheme.gold),
              _SummaryChip('$excused', 'Excusados', Colors.grey.shade600),
            ],
          ),
        ),

        // Lista de estudiantes
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            itemCount: students.length,
            itemBuilder: (_, i) {
              final s = students[i];
              final enrollmentId = s['enrollmentId'] as int;
              final currentStatus = statusMap[enrollmentId];

              return Card(
                color: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(color: Colors.grey.shade200, width: 1),
                ),
                margin: const EdgeInsets.only(bottom: 10),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: const Color(0xFFF1F5F9),
                        radius: 18,
                        child: Text(
                          (s['firstName'] as String? ?? '?')[0].toUpperCase(),
                          style: const TextStyle(
                            color: AppTheme.navyBlue,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          '${s['firstName']} ${s['lastName']}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: AppTheme.navyBlue,
                          ),
                        ),
                      ),
                      // Fila de botones de estado refinados
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _StatusButton(
                            label: 'P',
                            tooltip: 'Presente',
                            color: Colors.green,
                            selected: currentStatus == 'PRESENT',
                            onTap: () =>
                                onStatusChanged(enrollmentId, 'PRESENT'),
                          ),
                          _StatusButton(
                            label: 'A',
                            tooltip: 'Ausente',
                            color: AppTheme.darkRed,
                            selected: currentStatus == 'ABSENT',
                            onTap: () =>
                                onStatusChanged(enrollmentId, 'ABSENT'),
                          ),
                          _StatusButton(
                            label: 'T',
                            tooltip: 'Tardanza',
                            color: AppTheme.gold,
                            selected: currentStatus == 'LATE',
                            onTap: () => onStatusChanged(enrollmentId, 'LATE'),
                          ),
                          _StatusButton(
                            label: 'E',
                            tooltip: 'Excusado',
                            color: Colors.grey.shade500,
                            selected: currentStatus == 'EXCUSED',
                            onTap: () =>
                                onStatusChanged(enrollmentId, 'EXCUSED'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _StatusButton extends StatelessWidget {
  final String label;
  final String tooltip;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _StatusButton({
    required this.label,
    required this.tooltip,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior
            .opaque, // Hace que toda la cajita sea sensible al toque
        child: Container(
          width: 32,
          height: 32,
          margin: const EdgeInsets.only(left: 6),
          decoration: BoxDecoration(
            // Reemplazamos withValues por withOpacity compatible con todas las versiones estables de Flutter
            color: selected ? color : color.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? color : color.withValues(alpha: 0.3),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : color,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryChip extends StatelessWidget {
  final String count;
  final String label;
  final Color color;

  const _SummaryChip(this.count, this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          count,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}
