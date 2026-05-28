import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/auth/auth_cubit.dart';
import '../../blocs/admin/admin_cubit.dart';
import '../../../core/config/theme.dart';
import '../../../core/di/injection.dart';
import '../../../data/repositories/admin_repository.dart';
import '../../widgets/app_drawer.dart';

class AdminDashboardPage extends StatelessWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminCubit(sl<AdminRepository>())..loadDashboard(),
      child: const _AdminDashboardView(),
    );
  }
}

class _AdminDashboardView extends StatelessWidget {
  const _AdminDashboardView();

  @override
  Widget build(BuildContext context) {
    final globalKey = GlobalKey<ScaffoldState>();
    const textDark = Color(0xFF1E293B);

    return Scaffold(
      key: globalKey,
      backgroundColor: const Color(0xFFF8FAFC),
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAFC),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: textDark),
          onPressed: () => globalKey.currentState?.openDrawer(),
        ),
        title: Image.asset(
          'assets/images/logo.png',
          height: 40,
          fit: BoxFit.contain,
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12.0),
            child: InkWell(
              // 📌 Al presionar, ejecutamos la navegación con GoRouter
              onTap: () => context.go('/admin/profile'),
              // Mantiene el efecto visual redondo igual que el avatar
              borderRadius: BorderRadius.circular(18),
              child: CircleAvatar(
                backgroundColor: const Color(0xFF6A1B29).withValues(alpha: 0.1),
                radius: 18,
                child: const Icon(
                  Icons.person_outline,
                  color: Color(0xFF6A1B29),
                  size: 20,
                ),
              ),
            ),
          ),
        ],
      ),
      body: BlocBuilder<AdminCubit, AdminState>(
        builder: (context, state) {
          if (state is AdminLoading || state is AdminInitial) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF6A1B29)),
            );
          }
          if (state is AdminError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: AppTheme.darkRed,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    state.message,
                    style: const TextStyle(color: AppTheme.darkRed),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => context.read<AdminCubit>().loadDashboard(),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }
          if (state is AdminDashboardLoaded) {
            return _DashboardContent(data: state.data);
          }
          return const SizedBox();
        },
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  final Map<String, dynamic> data;
  const _DashboardContent({required this.data});

  @override
  Widget build(BuildContext context) {
    final stats = data['stats'] ?? {};
    final user = (context.read<AuthCubit>().state as AuthAuthenticated).user;

    const textDark = Color(0xFF1E293B);
    const textGrey = Color(0xFF64748B);
    const primaryVinotinto = Color(0xFF6A1B29);

    return RefreshIndicator(
      color: primaryVinotinto,
      onRefresh: () => context.read<AdminCubit>().loadDashboard(),
      child: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        children: [
          // Saludo con Badge de Rol institucional
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hola, ${user.firstName} ',
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: textDark,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Gestión Universitaria · Unipamplona',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: textGrey,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: primaryVinotinto,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'ADMIN',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          //  Grid de Métricas con Contenedores de Íconos a Color
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
            childAspectRatio: 1.35,
            children: [
              _StatCard(
                title: 'ESTUDIANTES',
                value: stats['students']?.toString() ?? '0',
                icon: Icons.school_rounded,
                iconColor: const Color(0xFF0284C7), // Azul vibrante
                bgColor: const Color(0xFFF0F9FF), // Fondo azul claro sutil
              ),
              _StatCard(
                title: 'DOCENTES',
                value: stats['teachers']?.toString() ?? '0',
                icon: Icons.assignment_ind_rounded,
                iconColor: const Color(0xFF0D9488), // Verde esmeralda
                bgColor: const Color(0xFFF0FDF4), // Fondo verde claro sutil
              ),
              _StatCard(
                title: 'PERIODO',
                value: stats['period'] ?? '2026-I',
                icon: Icons.calendar_today_rounded,
                iconColor: primaryVinotinto, // Vinotinto institucional
                bgColor: const Color(0xFFFDF2F4), // Fondo vinotinto claro sutil
              ),
              _StatCard(
                title: 'GRUPOS ACTIVOS',
                value: stats['activeGroups']?.toString() ?? '0',
                icon: Icons.group_work_rounded,
                iconColor: const Color(0xFFEA580C), // Naranja enérgico
                bgColor: const Color(0xFFFFF7ED), // Fondo naranja claro sutil
              ),
            ],
          ),
          const SizedBox(height: 28),

          // ⚡ Módulos de Gestión con Botones Coloridos Presionables
          const Text(
            'Módulos de Gestión',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: textDark,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _QuickAccessButton(
                  icon: Icons.people_alt_rounded,
                  label: 'Estudiantes',
                  iconColor: primaryVinotinto,
                  bgColor: primaryVinotinto.withValues(alpha: 0.08),
                  onTap: () => context.go('/admin/students'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _QuickAccessButton(
                  icon: Icons.campaign_rounded,
                  label: 'Anuncios',
                  iconColor: const Color(0xFFD97706), // Ocre / Dorado
                  bgColor: const Color(0xFFFEF3C7),
                  onTap: () => context.go('/admin/announcements'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // 🛠 Sección de logs del sistema
          const Text(
            'Estado del Servidor / Logs',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: textDark,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: Color(0xFF22C55E), // Verde vivo funcional
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Sincronización de base de datos completa con SIU.',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: textDark,
                    ),
                  ),
                ),
                Text(
                  'Activo',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: primaryVinotinto.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// SUB-WIDGET: TARJETA DE ESTADÍSTICA COLORIDA (Carga instantánea)
class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color iconColor;
  final Color bgColor;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.bgColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.01),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 9.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
              ),
              // Contenedor circular coloreado para que el ícono resalte
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 16),
              ),
            ],
          ),
          Text(
            value,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w900,
              color: Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }
}

// SUB-WIDGET: BOTÓN DE ACCESO RÁPIDO COLORIDO (Sin animación)
class _QuickAccessButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color iconColor;
  final Color bgColor;
  final VoidCallback onTap;

  const _QuickAccessButton({
    required this.icon,
    required this.label,
    required this.iconColor,
    required this.bgColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        splashColor: iconColor.withValues(alpha: 0.1),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              // Círculo de fondo con color dinámico
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E293B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
