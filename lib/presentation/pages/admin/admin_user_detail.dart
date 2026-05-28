import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/admin/admin_cubit.dart';
import '../../../core/config/theme.dart';
import '../../../data/models/user_model.dart';

class AdminUserDetailPage extends StatelessWidget {
  final UserModel user;
  final String listType;

  const AdminUserDetailPage({
    super.key,
    required this.user,
    required this.listType,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Detalle de usuario',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        children: [
          // ── Header con avatar ──────────────────────────────
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [AppTheme.navyBlue, Color(0xFF1a3a7a)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 28),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  child: Text(
                    user.firstName.isNotEmpty
                        ? user.firstName[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.navyBlue,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  user.fullName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: AppTheme.gold.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Text(
                    _roleLabel(user.role),
                    style: const TextStyle(
                      color: AppTheme.gold,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                _StatusBadge(isActive: user.isActive),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // ── Información general ────────────────────────────
          _SectionTitle('Información general'),
          _InfoCard(
            children: [
              _InfoRow(Icons.badge_outlined, 'Código', user.code),
              _InfoRow(Icons.email_outlined, 'Correo', user.email),
              _InfoRow(Icons.person_outline, 'Rol', _roleLabel(user.role)),
            ],
          ),

          // ── Info específica del rol ────────────────────────
          if (user.program != null || user.currentSemester != null) ...[
            _SectionTitle('Información académica'),
            _InfoCard(
              children: [
                if (user.program != null)
                  _InfoRow(Icons.school_outlined, 'Programa', user.program!),
                if (user.currentSemester != null)
                  _InfoRow(
                    Icons.format_list_numbered,
                    'Semestre actual',
                    'Semestre ${user.currentSemester}',
                  ),
              ],
            ),
          ],

          if (user.title != null || user.department != null) ...[
            _SectionTitle('Información docente'),
            _InfoCard(
              children: [
                if (user.title != null)
                  _InfoRow(
                    Icons.workspace_premium_outlined,
                    'Título',
                    user.title!,
                  ),
                if (user.department != null)
                  _InfoRow(
                    Icons.business_outlined,
                    'Departamento',
                    user.department!,
                  ),
              ],
            ),
          ],

          const SizedBox(height: 24),
        ],
      ),

      // ── Botón de acción ────────────────────────────────────
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          8,
          16,
          MediaQuery.of(context).padding.bottom + 16,
        ),
        child: ElevatedButton.icon(
          onPressed: () => _confirmToggle(context),
          icon: Icon(
            user.isActive ? Icons.block_outlined : Icons.check_circle_outline,
          ),
          label: Text(
            user.isActive ? 'Suspender usuario' : 'Activar usuario',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: user.isActive ? AppTheme.darkRed : Colors.green,
            minimumSize: const Size(double.infinity, 52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'STUDENT':
        return 'Estudiante';
      case 'TEACHER':
        return 'Docente';
      case 'ADMIN':
        return 'Administrador';
      case 'SUPERUSER':
        return 'Superusuario';
      default:
        return role;
    }
  }

  void _confirmToggle(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(user.isActive ? 'Suspender usuario' : 'Activar usuario'),
        content: Text(
          user.isActive
              ? '¿Seguro que deseas suspender a ${user.fullName}? No podrá iniciar sesión.'
              : '¿Deseas activar la cuenta de ${user.fullName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AdminCubit>().toggleUserStatus(user.id, listType);
              Navigator.pop(context); // volver a la lista
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: user.isActive ? AppTheme.darkRed : Colors.green,
            ),
            child: Text(user.isActive ? 'Suspender' : 'Activar'),
          ),
        ],
      ),
    );
  }
}

// ── Widgets auxiliares ─────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final bool isActive;
  const _StatusBadge({required this.isActive});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isActive
            ? Colors.green.withValues(alpha: .2)
            : Colors.red.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isActive ? Icons.check_circle : Icons.cancel,
            size: 12,
            color: isActive ? Colors.greenAccent : Colors.redAccent,
          ),
          const SizedBox(width: 4),
          Text(
            isActive ? 'Activo' : 'Suspendido',
            style: TextStyle(
              color: isActive ? Colors.greenAccent : Colors.redAccent,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: AppTheme.navyBlue,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(children: children),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoRow(this.icon, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      leading: Icon(icon, size: 20, color: AppTheme.navyBlue),
      title: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          color: Colors.grey,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: Text(
        value,
        style: const TextStyle(
          fontSize: 14,
          color: Colors.black87,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
