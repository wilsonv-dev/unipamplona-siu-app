import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../blocs/auth/auth_cubit.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  String? _hoveredRoute;

  @override
  Widget build(BuildContext context) {
    const primaryVinotinto = Color(0xFF6A1B29);
    const textDark = Color(0xFF1E293B);
    const textMedium = Color(0xFF475569);
    const lightBackground = Colors.white;

    final currentRoute = GoRouterState.of(context).uri.toString();
    final authState = context.read<AuthCubit>().state;

    String role = 'student';
    String fullName = 'Usuario';
    String email = '';

    if (authState is AuthAuthenticated) {
      role = authState.user.role.toLowerCase();
      fullName = authState.user.fullName;
      email = authState.user.email;
    }

    return Drawer(
      backgroundColor: lightBackground,
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            // 👤 HEADER VINOTINTO INSTITUCIONAL
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(24, 60, 24, 28),
              decoration: const BoxDecoration(
                color: primaryVinotinto,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Colors.white24,
                      shape: BoxShape.circle,
                    ),
                    child: const CircleAvatar(
                      radius: 26,
                      backgroundColor: Colors.white,
                      child: Icon(
                        Icons.person_3_rounded,
                        size: 26,
                        color: primaryVinotinto,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fullName,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.3,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          email,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withValues(alpha: 0.7),
                            fontWeight: FontWeight.w400,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        // Badge de Rol
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            role.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // LISTADO DE OPCIONES POR ROL
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 24,
                ),
                children: [
                  // MENÚ DE ADMINISTRADOR
                  if (role == 'admin' || role == 'administrador') ...[
                    _buildAnimatedItem(
                      context: context,
                      title: 'Panel de inicio',
                      icon: Icons.admin_panel_settings_rounded,
                      route: '/admin/dashboard',
                      currentRoute: currentRoute,
                      activeColor: primaryVinotinto,
                      inactiveTextColor: textDark,
                    ),
                    _buildAnimatedItem(
                      context: context,
                      title: 'Gestión de Usuarios',
                      icon: Icons.manage_accounts_rounded,
                      route: '/admin/students',
                      currentRoute: currentRoute,
                      activeColor: primaryVinotinto,
                      inactiveTextColor: textDark,
                    ),
                    _buildAnimatedItem(
                      context: context,
                      title: 'Facultades y Programas',
                      icon: Icons.account_balance_rounded,
                      route: '/admin/faculties',
                      currentRoute: currentRoute,
                      activeColor: primaryVinotinto,
                      inactiveTextColor: textDark,
                    ),
                    _buildAnimatedItem(
                      context: context,
                      title: 'Anuncios',
                      icon: Icons.settings_suggest_rounded,
                      route: '/admin/announcements',
                      currentRoute: currentRoute,
                      activeColor: primaryVinotinto,
                      inactiveTextColor: textDark,
                      isPush: true,
                    ),
                  ]
                  //  MENÚ DE PROFESOR
                  else if (role == 'teacher' || role == 'profesor') ...[
                    _buildAnimatedItem(
                      context: context,
                      title: 'Panel de Inicio',
                      icon: Icons.dashboard_rounded,
                      route: '/teacher/dashboard',
                      currentRoute: currentRoute,
                      activeColor: primaryVinotinto,
                      inactiveTextColor: textDark,
                    ),
                    _buildAnimatedItem(
                      context: context,
                      title: 'Horario Académico',
                      icon: Icons.calendar_today_rounded,
                      route: '/teacher/schedule',
                      currentRoute: currentRoute,
                      activeColor: primaryVinotinto,
                      inactiveTextColor: textDark,
                      isPush: true,
                    ),
                    _buildAnimatedItem(
                      context: context,
                      title: 'Mis Grupos',
                      icon: Icons.group_rounded,
                      route: '/teacher/groups',
                      currentRoute: currentRoute,
                      activeColor: primaryVinotinto,
                      inactiveTextColor: textDark,
                    ),
                    _buildAnimatedItem(
                      context: context,
                      title: 'Anuncios',
                      icon: Icons.campaign_rounded,
                      route: '/teacher/announcements',
                      currentRoute: currentRoute,
                      activeColor: primaryVinotinto,
                      inactiveTextColor: textDark,
                      isPush: true,
                    ),
                    _buildAnimatedItem(
                      context: context,
                      title: 'Notificaciones',
                      icon: Icons.notifications_outlined,
                      route: '/notifications',
                      currentRoute: currentRoute,
                      activeColor: primaryVinotinto,
                      inactiveTextColor: textDark,
                      isPush: true,
                    ),
                  ]
                  // MENÚ DE ESTUDIANTE (Por defecto)
                  else ...[
                    _buildAnimatedItem(
                      context: context,
                      title: 'Panel de Inicio',
                      icon: Icons.dashboard_rounded,
                      route: '/student/dashboard',
                      currentRoute: currentRoute,
                      activeColor: primaryVinotinto,
                      inactiveTextColor: textDark,
                    ),
                    _buildAnimatedItem(
                      context: context,
                      title: 'Mis Notas',
                      icon: Icons.school_rounded,
                      route: '/student/grades',
                      currentRoute: currentRoute,
                      activeColor: primaryVinotinto,
                      inactiveTextColor: textDark,
                    ),
                    _buildAnimatedItem(
                      context: context,
                      title: 'Asistencia',
                      icon: Icons.fact_check_rounded,
                      route: '/student/attendance',
                      currentRoute: currentRoute,
                      activeColor: primaryVinotinto,
                      inactiveTextColor: textDark,
                    ),
                    _buildAnimatedItem(
                      context: context,
                      title: 'Mis Grupos',
                      icon: Icons.group_work_rounded,
                      route: '/student/groups',
                      currentRoute: currentRoute,
                      activeColor: primaryVinotinto,
                      inactiveTextColor: textDark,
                    ),
                    _buildAnimatedItem(
                      context: context,
                      title: 'Mi Horario',
                      icon: Icons.schedule_rounded,
                      route: '/student/schedule',
                      currentRoute: currentRoute,
                      activeColor: primaryVinotinto,
                      inactiveTextColor: textDark,
                      isPush: true,
                    ),
                    _buildAnimatedItem(
                      context: context,
                      title: 'Malla Curricular',
                      icon: Icons.auto_stories_rounded,
                      route: '/student/curriculum',
                      currentRoute: currentRoute,
                      activeColor: primaryVinotinto,
                      inactiveTextColor: textDark,
                    ),
                    _buildAnimatedItem(
                      context: context,
                      title: 'Anuncios',
                      icon: Icons.campaign_rounded,
                      route: '/student/announcements',
                      currentRoute: currentRoute,
                      activeColor: primaryVinotinto,
                      inactiveTextColor: textDark,
                      isPush: true,
                    ),
                    _buildAnimatedItem(
                      context: context,
                      title: 'Notificaciones',
                      icon: Icons.notifications_outlined,
                      route: '/notifications',
                      currentRoute: currentRoute,
                      activeColor: primaryVinotinto,
                      inactiveTextColor: textDark,
                      isPush: true,
                    ),
                  ],

                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 8,
                    ),
                    child: Divider(
                      color: const Color(0xFFE2E8F0).withValues(alpha: 0.8),
                    ),
                  ),

                  // 👤 OPCIÓN DINDÁMICA DE PERFIL SEGÚN ROL
                  _buildAnimatedItem(
                    context: context,
                    title: 'Mi Perfil',
                    icon: Icons.account_circle_rounded,
                    route: _getProfileRoute(role),
                    currentRoute: currentRoute,
                    activeColor: primaryVinotinto,
                    inactiveTextColor: textMedium,
                    isPush: true,
                  ),
                ],
              ),
            ),

            // 🚪 CERRAR SESIÓN
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: _buildAnimatedItem(
                context: context,
                title: 'Cerrar Sesión',
                icon: Icons.logout_rounded,
                route: 'logout',
                currentRoute: '',
                activeColor: Colors.redAccent,
                inactiveTextColor: Colors.redAccent.withValues(alpha: 0.8),
                onCustomTap: () {
                  Navigator.pop(context);
                  context.read<AuthCubit>().logout();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Helper para asignar la ruta correcta de perfil según el rol
  String _getProfileRoute(String role) {
    if (role == 'admin' || role == 'administrador') {
      return '/admin/profile';
    } else if (role == 'teacher' || role == 'profesor') {
      return '/teacher/profile';
    } else {
      return '/student/profile';
    }
  }

  Widget _buildAnimatedItem({
    required BuildContext context,
    required String title,
    required IconData icon,
    required String route,
    required String currentRoute,
    required Color activeColor,
    required Color inactiveTextColor,
    bool isPush = false,
    VoidCallback? onCustomTap,
  }) {
    final isSelected = currentRoute == route;
    final isHovered = _hoveredRoute == route;

    return GestureDetector(
      onTapDown: (_) => setState(() => _hoveredRoute = route),
      onTapUp: (_) => setState(() => _hoveredRoute = null),
      onTapCancel: () => setState(() => _hoveredRoute = null),
      onTap: () {
        if (onCustomTap != null) {
          onCustomTap();
          return;
        }
        Navigator.pop(context);
        if (isPush) {
          context.push(route);
        } else {
          context.go(route);
        }
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        curve: Curves.easeInOutCubic,
        margin: const EdgeInsets.symmetric(vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: isSelected
              ? activeColor.withValues(alpha: 0.10)
              : (isHovered ? const Color(0xFFF1F5F9) : Colors.transparent),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            AnimatedScale(
              duration: const Duration(milliseconds: 120),
              scale: isHovered ? 0.95 : 1.0,
              child: Icon(
                icon,
                size: 20,
                color: isSelected
                    ? activeColor
                    : inactiveTextColor.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected ? activeColor : inactiveTextColor,
                  letterSpacing: 0.1,
                ),
              ),
            ),
            if (isSelected)
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: activeColor,
                  shape: BoxShape.circle,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
