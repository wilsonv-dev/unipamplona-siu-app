import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../widgets/app_drawer.dart';
import '../../blocs/auth/auth_cubit.dart';
import '../../blocs/teacher/teacher_cubit.dart';
import '../../../core/di/injection.dart';
import '../../../data/repositories/teacher_repository.dart';

class TeacherDashboardPage extends StatelessWidget {
  const TeacherDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TeacherCubit(sl<TeacherRepository>())..loadDashboard(),
      child: const _TeacherDashboardView(),
    );
  }
}

class _TeacherDashboardView extends StatelessWidget {
  const _TeacherDashboardView();

  @override
  Widget build(BuildContext context) {
    final user = (context.read<AuthCubit>().state as AuthAuthenticated).user;

    const primaryVinotinto = Color(0xFF6A1B29);
    const textDark = Color(0xFF1E293B);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: primaryVinotinto),
        title: Image.asset('assets/images/logo.png', height: 40),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: InkWell(
              onTap: () => context.go('/teacher/profile'),
              borderRadius: BorderRadius.circular(18),
              child: CircleAvatar(
                backgroundColor: primaryVinotinto.withValues(alpha: 0.1),
                radius: 18,
                child: const Icon(
                  Icons.person_outline,
                  color: primaryVinotinto,
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<TeacherCubit, TeacherState>(
        builder: (context, state) {
          if (state is TeacherLoading || state is TeacherInitial) {
            return const Center(
              child: CircularProgressIndicator(color: primaryVinotinto),
            );
          }

          if (state is TeacherError) {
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
                  const SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryVinotinto,
                    ),
                    onPressed: () =>
                        context.read<TeacherCubit>().loadDashboard(),
                    child: const Text(
                      'Reintentar',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ],
              ),
            );
          }

          if (state is TeacherDashboardLoaded) {
            final stats = state.data['stats'] ?? {};
            final groups = (state.data['groups'] as List?) ?? [];

            final totalGroups =
                stats['totalGroups'] ?? stats['groups'] ?? groups.length;

            final totalStudents =
                stats['totalStudents'] ?? stats['students'] ?? 0;

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                // CABECERA
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 20,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hola, ${user.firstName}',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: textDark,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          user.email,
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ESTADÍSTICAS
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: SliverGrid.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    childAspectRatio: 1.4,
                    children: [
                      _StatRowCard(
                        title: 'Grupos Asignados',
                        value: totalGroups.toString(),
                        icon: Icons.grid_view_rounded,
                        accentColor: const Color(0xFF3182CE),
                      ),
                      _StatRowCard(
                        title: 'Estudiantes Totales',
                        value: totalStudents.toString(),
                        icon: Icons.school_rounded,
                        accentColor: primaryVinotinto,
                      ),
                      const _StatRowCard(
                        title: 'Periodo',
                        value: '2026-I',
                        icon: Icons.calendar_today_rounded,
                        accentColor: Color(0xFFEA580C),
                      ),
                      const _StatRowCard(
                        title: 'Estado SIU',
                        value: 'Activo',
                        icon: Icons.gpp_good_rounded,
                        accentColor: Color(0xFF0D9488),
                      ),
                    ],
                  ),
                ),

                // TÍTULO
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Mis grupos en curso',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: textDark,
                          ),
                        ),
                        TextButton.icon(
                          onPressed: () => context.push('/teacher/groups'),
                          icon: const Icon(
                            Icons.fullscreen_rounded,
                            size: 18,
                            color: Color(0xFF3182CE),
                          ),
                          label: const Text(
                            'Ver todos',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF3182CE),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // LISTA DE GRUPOS
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  sliver: groups.isEmpty
                      ? const SliverToBoxAdapter(
                          child: Center(
                            child: Padding(
                              padding: EdgeInsets.all(40),
                              child: Text(
                                'No tienes grupos asignados.',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ),
                          ),
                        )
                      : SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) =>
                                _GroupListTile(group: groups[index]),
                            childCount: groups.length,
                          ),
                        ),
                ),

                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            );
          }

          return const SizedBox();
        },
      ),
    );
  }
}

class _StatRowCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color accentColor;

  const _StatRowCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title.toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    color: Color(0xFF94A3B8),
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accentColor, size: 16),
              ),
            ],
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E293B),
              letterSpacing: -0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _GroupListTile extends StatelessWidget {
  final Map<String, dynamic> group;

  const _GroupListTile({required this.group});

  @override
  Widget build(BuildContext context) {
    final course = group['course'] as Map<String, dynamic>?;
    final String courseName =
        course?['name'] ?? group['courseName'] ?? group['name'] ?? 'Sin nombre';
    final String courseCode =
        course?['code'] ?? group['courseCode'] ?? group['code'] ?? '';
    final groupCode = group['groupCode'] ?? group['code'] ?? 'A';
    final studentCount =
        group['_count']?['enrollments'] ??
        group['studentCount'] ??
        group['students'] ??
        0;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.015),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: const Color(0xFFF1F5F9),
          child: Text(
            groupCode.toString(),
            style: const TextStyle(
              color: Color(0xFF475569),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        title: Text(
          courseName,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15,
            color: Color(0xFF1E293B),
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            'Código: $courseCode · Grupo $groupCode',
            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$studentCount Est.',
              style: const TextStyle(
                color: Color(0xFF3182CE),
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              size: 14,
              color: Color(0xFF94A3B8),
            ),
          ],
        ),
        onTap: () => context.push(
          '/teacher/group-students',
          extra: {
            'groupId': group['id'] as int,
            'groupName': '$courseName — Grupo $groupCode',
          },
        ),
      ),
    );
  }
}
