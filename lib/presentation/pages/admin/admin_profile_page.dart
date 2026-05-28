import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/auth/auth_cubit.dart';
import '../../../core/config/theme.dart';
import '../../widgets/app_drawer.dart';

class AdminProfilePage extends StatelessWidget {
  const AdminProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final globalKey = GlobalKey<ScaffoldState>();
    const textDark = Color(0xFF1E293B);
    const primaryVinotinto = Color(0xFF6A1B29);

    final authState = context.read<AuthCubit>().state;
    final user = (authState is AuthAuthenticated) ? authState.user : null;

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
        title: const Text(
          'Perfil Administrativo',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: textDark,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppTheme.darkRed),
            tooltip: 'Cerrar Sesión',
            onPressed: () {
              context.read<AuthCubit>().logout();
              context.go('/login');
            },
          ),
        ],
      ),

      body: user == null
          ? const Center(
              child: Text(
                'No se pudo cargar la información del administrador',
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                ),
              ),
            )
          : ListView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              children: [
                // ─── 1. TARJETA PRINCIPAL DE IDENTIDAD ───
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    vertical: 28,
                    horizontal: 20,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      Stack(
                        alignment: Alignment.bottomCenter,
                        children: [
                          Container(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: CircleAvatar(
                              radius: 46,
                              backgroundColor: const Color(0xFFF1EDE6),
                              child: const Icon(
                                Icons
                                    .admin_panel_settings_rounded, // Ícono de Admin
                                size: 54,
                                color: primaryVinotinto,
                              ),
                            ),
                          ),
                          Positioned(
                            bottom: 4,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0D9488),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text(
                                'ACTIVO',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        user.fullName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: textDark,
                          letterSpacing: -0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        user.email,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // ─── 2. GRILLA DE MÉTRICAS OPERATIVAS DE ADMINISTRADOR (2x2) ───
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.4,
                  children: [
                    _buildMetricCard(
                      icon: Icons.security_rounded,
                      iconColor: const Color(0xFF0D9488),
                      title: 'NIVEL DE ACCESO',
                      value: 'SuperAdmin',
                    ),
                    _buildMetricCard(
                      icon: Icons.badge_rounded,
                      iconColor: const Color(0xFF6A1B29),
                      title: 'CÓDIGO DE EMPLEADO',
                      value: user.code,
                    ),
                    _buildMetricCard(
                      icon: Icons.dns_rounded,
                      iconColor: const Color(0xFF0284C7),
                      title: 'SERVIDORES ACTIVOS',
                      value: 'OK (3/3)',
                    ),
                    _buildMetricCard(
                      icon: Icons.history_toggle_off_rounded,
                      iconColor: const Color(0xFFD97706),
                      title: 'ÚLTIMO INGRESO',
                      value: 'Hoy 08:14',
                    ),
                  ],
                ),
                const SizedBox(height: 28),

                // ─── 3. SECCIÓN DETALLADA: INFORMACIÓN DE LA GESTIÓN ───
                const Text(
                  'Detalles del Rol y Seguridad',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: textDark,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    children: [
                      _buildProfileRow(
                        'Dependencia',
                        'Oficina de Sistemas e Informática',
                      ),
                      const Divider(color: Color(0xFFF1F5F9), height: 24),
                      _buildProfileRow(
                        'Cargo Organizacional',
                        'Administrador de Plataforma',
                      ),
                      const Divider(color: Color(0xFFF1F5F9), height: 24),
                      _buildProfileRow(
                        'Sede Operativa',
                        'Pamplona (Campus Principal)',
                      ),
                      const Divider(color: Color(0xFFF1F5F9), height: 24),
                      _buildProfileRow('Módulo Base', 'Control Global / SIU'),
                      const Divider(color: Color(0xFFF1F5F9), height: 24),
                      _buildProfileRow(
                        'Auditoría de Acciones',
                        'Habilitada (Trigger DB)',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // ─── 4. DATOS DE CONTACTO Y SEGURIDAD ───
                const Text(
                  'Datos de Contacto Seguro',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: textDark,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: ListTile(
                    onTap: () {},
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Color(0xFFFEF3C7),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.lock_reset_rounded,
                        color: Color(0xFFD97706),
                        size: 20,
                      ),
                    ),
                    title: const Text(
                      'Seguridad de la cuenta',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: textDark,
                      ),
                    ),
                    subtitle: const Text(
                      'Actualizar credenciales de acceso',
                      style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
              ],
            ),
    );
  }

  Widget _buildMetricCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: iconColor, size: 20),
              Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(
                  color: iconColor,
                  shape: BoxShape.circle,
                ),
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
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1E293B),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 9,
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfileRow(String label, String value) {
    return Row(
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
          ),
        ),
      ],
    );
  }
}
