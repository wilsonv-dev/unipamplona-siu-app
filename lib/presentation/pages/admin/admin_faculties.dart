import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/admin/admin_cubit.dart';
import '../../../core/config/theme.dart';
import '../../../core/di/injection.dart';
import '../../../data/repositories/admin_repository.dart';
import '../../widgets/app_drawer.dart'; // 👈 Importamos tu Drawer institucional

class AdminFacultiesPage extends StatelessWidget {
  const AdminFacultiesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminCubit(sl<AdminRepository>())..loadAcademicStats(),
      child: const _AcademicStatsView(),
    );
  }
}

class _AcademicStatsView extends StatelessWidget {
  const _AcademicStatsView();

  @override
  Widget build(BuildContext context) {
    final globalKey =
        GlobalKey<
          ScaffoldState
        >(); // 👈 Llave para controlar el Drawer libremente
    const textDark = Color(0xFF1E293B);
    const primaryVinotinto = Color(0xFF6A1B29);

    return Scaffold(
      key: globalKey, // 👈 Asignamos la llave al Scaffold
      backgroundColor: const Color(0xFFF8FAFC),
      drawer: const AppDrawer(), // 👈 Agregamos tu menú lateral
      // 🏛 APPBAR ULTRA MINIMALISTA CON MENÚ HAMBURGUESA
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAFC),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.menu,
            color: textDark,
          ), // 👈 Cambiado por el icono de menú
          onPressed: () =>
              globalKey.currentState?.openDrawer(), // 👈 Abre el Drawer
        ),
        title: const Text(
          'Estructura Académica',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: textDark,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: false,
      ),

      body: BlocBuilder<AdminCubit, AdminState>(
        builder: (context, state) {
          if (state is AdminLoading || state is AdminInitial) {
            return const Center(
              child: CircularProgressIndicator(color: primaryVinotinto),
            );
          }
          if (state is AdminError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline_rounded,
                    size: 48,
                    color: AppTheme.darkRed,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    state.message,
                    style: const TextStyle(
                      color: AppTheme.darkRed,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryVinotinto,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: () =>
                        context.read<AdminCubit>().loadAcademicStats(),
                    child: const Text(
                      'Reintentar',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            );
          }
          if (state is AdminAcademicStatsLoaded) {
            return _StatsContent(data: state.data);
          }
          return const SizedBox();
        },
      ),
      // 🗺 Barra inferior eliminada por completo para darle más aire y espacio a las listas.
    );
  }
}

class _StatsContent extends StatelessWidget {
  final Map<String, dynamic> data;
  const _StatsContent({required this.data});

  @override
  Widget build(BuildContext context) {
    final summary = data['summary'] as Map<String, dynamic>? ?? {};
    final faculties = data['faculties'] as List? ?? [];
    const primaryVinotinto = Color(0xFF6A1B29);

    return RefreshIndicator(
      color: primaryVinotinto,
      onRefresh: () => context.read<AdminCubit>().loadAcademicStats(),
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        children: [
          const _SectionTitle('Resumen General'),
          const SizedBox(height: 4),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              _SummaryCard(
                label: 'Facultades',
                value: summary['faculties']?.toString() ?? '0',
                icon: Icons.account_balance_rounded,
                color: const Color(0xFF475569),
                bgColor: const Color(0xFFF1F5F9),
              ),
              _SummaryCard(
                label: 'Departamentos',
                value: summary['departments']?.toString() ?? '0',
                icon: Icons.business_rounded,
                color: const Color(0xFFB45309),
                bgColor: const Color(0xFFFEF3C7),
              ),
              _SummaryCard(
                label: 'Programas',
                value: summary['programs']?.toString() ?? '0',
                icon: Icons.school_rounded,
                color: primaryVinotinto,
                bgColor: const Color(0xFFFEE2E2),
              ),
              _SummaryCard(
                label: 'Estudiantes',
                value: summary['students']?.toString() ?? '0',
                icon: Icons.people_rounded,
                color: const Color(0xFF0D9488),
                bgColor: const Color(0xFFF0FDF4),
              ),
            ],
          ),
          const SizedBox(height: 28),
          const _SectionTitle('Facultades y Programas'),
          const SizedBox(height: 8),
          ...faculties.map((f) => _FacultyCard(faculty: f)),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final Color color;
  final Color bgColor;

  const _SummaryCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CircleAvatar(
            backgroundColor: bgColor,
            radius: 18,
            child: Icon(icon, color: color, size: 18),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: color,
                  letterSpacing: -0.5,
                ),
              ),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FacultyCard extends StatefulWidget {
  final dynamic faculty;
  const _FacultyCard({required this.faculty});

  @override
  State<_FacultyCard> createState() => _FacultyCardState();
}

class _FacultyCardState extends State<_FacultyCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final f = widget.faculty as Map<String, dynamic>;
    final name = f['name'] as String? ?? '';
    final code = f['code'] as String? ?? '';
    final departments = f['departments'] as List? ?? [];
    const textDark = Color(0xFF1E293B);

    final totalPrograms = departments.fold<int>(
      0,
      (sum, d) => sum + ((d['programs'] as List?)?.length ?? 0),
    );
    final totalStudents = departments.fold<int>(
      0,
      (sum, d) =>
          sum +
          ((d['programs'] as List?) ?? []).fold<int>(
            0,
            (s, p) => s + ((p['students'] as int?) ?? 0),
          ),
    );

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const CircleAvatar(
                    backgroundColor: Color(0xFFF0F9FF),
                    radius: 20,
                    child: Icon(
                      Icons.account_balance_rounded,
                      color: Color(0xFF0284C7),
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: textDark,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Código: $code',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _MiniStat(
                        '$totalPrograms prog.',
                        const Color(0xFF0284C7),
                      ),
                      const SizedBox(height: 2),
                      _MiniStat('$totalStudents est.', const Color(0xFF0D9488)),
                    ],
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: const Color(0xFF94A3B8),
                  ),
                ],
              ),
            ),
          ),
          if (_expanded)
            ...departments.map((d) => _DepartmentSection(department: d)),
        ],
      ),
    );
  }
}

class _DepartmentSection extends StatelessWidget {
  final dynamic department;
  const _DepartmentSection({required this.department});

  @override
  Widget build(BuildContext context) {
    final d = department as Map<String, dynamic>;
    final name = d['name'] as String? ?? '';
    final code = d['code'] as String? ?? '';
    final teachers = d['teachers'] as int? ?? 0;
    final programs = d['programs'] as List? ?? [];

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFFAFAFA),
        border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Row(
              children: [
                const Icon(
                  Icons.business_rounded,
                  size: 16,
                  color: Color(0xFFB45309),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                      color: Color(0xFF334155),
                    ),
                  ),
                ),
                Text(
                  'ID: $code · $teachers doc.',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (programs.isEmpty)
            const Padding(
              padding: EdgeInsets.fromLTRB(32, 0, 16, 12),
              child: Text(
                'Sin programas registrados',
                style: TextStyle(
                  fontSize: 11,
                  color: Color(0xFF94A3B8),
                  fontStyle: FontStyle.italic,
                ),
              ),
            )
          else
            ...programs.map((p) => _ProgramRow(program: p)),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}

class _ProgramRow extends StatelessWidget {
  final dynamic program;
  const _ProgramRow({required this.program});

  @override
  Widget build(BuildContext context) {
    final p = program as Map<String, dynamic>;
    final name = p['name'] as String? ?? '';
    final code = p['code'] as String? ?? '';
    final credits = p['credits'] as int? ?? 0;
    final semesters = p['semesters'] as int? ?? 0;
    final students = p['students'] as int? ?? 0;
    final isActive = p['isActive'] as bool? ?? true;
    const primaryVinotinto = Color(0xFF6A1B29);

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 36,
            decoration: BoxDecoration(
              color: isActive ? primaryVinotinto : const Color(0xFF94A3B8),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Cód: $code · $semesters sem · $credits créd.',
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF64748B),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '$students',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0D9488),
                  letterSpacing: -0.5,
                ),
              ),
              const Text(
                'alumnos',
                style: TextStyle(
                  fontSize: 9,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final String text;
  final Color color;
  const _MiniStat(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w700),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w800,
        color: Color(0xFF1E293B),
        letterSpacing: -0.5,
      ),
    );
  }
}
