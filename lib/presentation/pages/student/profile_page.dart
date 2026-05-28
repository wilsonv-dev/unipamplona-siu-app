import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../widgets/app_drawer.dart';
import '../../blocs/auth/auth_cubit.dart';
import '../../blocs/students/student_cubit.dart';
import '../../../core/di/injection.dart';
import '../../../data/repositories/student_repository.dart';

class StudentProfilePage extends StatelessWidget {
  const StudentProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => StudentCubit(sl<StudentRepository>())..loadDashboard(),
      child: const _StudentProfileView(),
    );
  }
}

class _StudentProfileView extends StatelessWidget {
  const _StudentProfileView();

  @override
  Widget build(BuildContext context) {
    final user = (context.read<AuthCubit>().state as AuthAuthenticated).user;
    const primaryVinotinto = Color.fromARGB(255, 98, 25, 38);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: primaryVinotinto),
        title: const Text(
          'Perfil Académico',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.w800,
            fontSize: 20,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: true,
      ),
      body: BlocBuilder<StudentCubit, StudentState>(
        builder: (context, state) {
          if (state is StudentLoading || state is StudentInitial) {
            return const Center(
              child: CircularProgressIndicator(color: primaryVinotinto),
            );
          }

          // Variables de contingencia por si el repositorio tarda o no expone datos extra
          Map<String, dynamic> stats = {};
          if (state is StudentDashboardLoaded) {
            stats = state.data['stats'] ?? {};
          }

          final String average = stats['average'] != null
              ? double.parse(stats['average'].toString()).toStringAsFixed(2)
              : '0.00';

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // 1. Tarjeta Principal de Identificación (Header)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFEDF2F7)),
                    ),
                    child: Column(
                      children: [
                        Stack(
                          alignment: Alignment.bottomRight,
                          children: [
                            CircleAvatar(
                              radius: 46,
                              backgroundColor: primaryVinotinto.withValues(
                                alpha: 0.08,
                              ),
                              child: const Icon(
                                Icons.person_rounded,
                                size: 48,
                                color: primaryVinotinto,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(
                                  0xFF10B981,
                                ), // Verde activo limpio
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              child: const Text(
                                'ACTIVO',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          user.fullName,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF1E293B),
                            letterSpacing: -0.3,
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
              ),

              // 2. Ficha Técnica de Rendimiento Avanzado (Grid)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverGrid.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.6,
                  children: [
                    _buildProfileStatCard(
                      label: 'PGA Acumulado',
                      value: average,
                      icon: Icons.auto_graph_rounded,
                      color: const Color(0xFF0F766E),
                    ),
                    _buildProfileStatCard(
                      label: 'Código Estudiantil',
                      value: stats['code']?.toString() ?? '11519XX',
                      icon: Icons.badge_rounded,
                      color: primaryVinotinto,
                    ),
                    _buildProfileStatCard(
                      label: 'Créditos Aprobados',
                      value: stats['credits']?.toString() ?? '112 / 162',
                      icon: Icons.workspace_premium_rounded,
                      color: const Color(0xFF3182CE),
                    ),
                    _buildProfileStatCard(
                      label: 'Tipo de Matrícula',
                      value: 'Ordinaria',
                      icon: Icons.gavel_rounded,
                      color: const Color(0xFFB45309),
                    ),
                  ],
                ),
              ),

              // 3. Bloques Detallados de Información
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoSectionTitle('Información del Programa'),
                      const SizedBox(height: 10),
                      _buildDetailContainer([
                        _buildDetailRow(
                          'Facultad',
                          'Ingenierías y Arquitectura',
                        ),
                        _buildDetailRow('Programa', 'Ingeniería de Sistemas'),
                        _buildDetailRow('Sede', 'Pamplona (Principal)'),
                        _buildDetailRow('Plan de Estudios', '2019-2 (V.4)'),
                        _buildDetailRow('Último Periodo', '2026-I'),
                      ]),

                      const SizedBox(height: 24),

                      _buildInfoSectionTitle('Datos de Contacto Seguro'),
                      const SizedBox(height: 10),
                      _buildDetailContainer([
                        _buildDetailRow('Documento', 'C.C. *********'),
                        _buildDetailRow(
                          'Rol de Sistema',
                          user.role.toUpperCase(),
                        ),
                        _buildDetailRow('Estado de Permanencia', 'Regular'),
                      ]),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Celda Minimalista para la cuadrícula superior
  Widget _buildProfileStatCard({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDF2F7)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 18),
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF1E293B),
                  letterSpacing: -0.3,
                ),
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF94A3B8),
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w800,
        color: Color(0xFF475569),
        letterSpacing: -0.3,
      ),
    );
  }

  // Bloque unificado de datos (Reemplaza los list tiles obsoletos)
  Widget _buildDetailContainer(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEDF2F7)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(children: children),
    );
  }

  // Fila interna de clave-valor hiper-limpia
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF1E293B),
                fontWeight: FontWeight.w700,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
