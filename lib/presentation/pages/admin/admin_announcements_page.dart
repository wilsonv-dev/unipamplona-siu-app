import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/admin/admin_cubit.dart';
import '../../../core/config/theme.dart';
import '../../../core/di/injection.dart';
import '../../../data/repositories/admin_repository.dart';
import '../../../data/models/announcement_model.dart';
import '../../widgets/app_drawer.dart';

class AdminAnnouncementsPage extends StatelessWidget {
  const AdminAnnouncementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminCubit(sl<AdminRepository>())..loadAnnouncements(),
      child: const _AnnouncementsView(),
    );
  }
}

class _AnnouncementsView extends StatelessWidget {
  const _AnnouncementsView();

  @override
  Widget build(BuildContext context) {
    final globalKey = GlobalKey<ScaffoldState>();
    const textDark = Color(0xFF1E293B);
    const primaryVinotinto = Color(0xFF6A1B29);

    return Scaffold(
      key: globalKey,
      backgroundColor: const Color(0xFFF8FAFC), // Fondo limpio de la app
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
          'Anuncios',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: textDark,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle: false,
      ),

      body: BlocConsumer<AdminCubit, AdminState>(
        listener: (context, state) {
          if (state is AdminSuccess) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.navyBlue,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
          if (state is AdminError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: AppTheme.darkRed,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is AdminLoading) {
            return const Center(
              child: CircularProgressIndicator(color: primaryVinotinto),
            );
          }
          if (state is AdminAnnouncementsLoaded) {
            if (state.announcements.isEmpty) {
              return const Center(
                child: Text(
                  'No hay anuncios aún',
                  style: TextStyle(
                    color: Color(0xFF94A3B8),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              );
            }
            return RefreshIndicator(
              color: primaryVinotinto,
              onRefresh: () => context.read<AdminCubit>().loadAnnouncements(),
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ), // Padding consistente
                itemCount: state.announcements.length,
                itemBuilder: (_, i) =>
                    _AnnouncementCard(ann: state.announcements[i]),
              ),
            );
          }
          return const SizedBox();
        },
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: primaryVinotinto,
        foregroundColor: Colors.white,
        elevation: 2,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Nuevo anuncio',
          style: TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.2),
        ),
        onPressed: () => _showCreateDialog(context),
      ),
    );
  }

  void _showCreateDialog(BuildContext context) {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    String priority = 'NORMAL';
    final formKey = GlobalKey<FormState>();
    const primaryVinotinto = Color(0xFF6A1B29);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDlgState) => AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            'Nuevo anuncio',
            style: TextStyle(
              color: Color(0xFF1E293B),
              fontWeight: FontWeight.w800,
              fontSize: 18,
              letterSpacing: -0.5,
            ),
          ),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Título',
                      prefixIcon: Icon(Icons.title_rounded, size: 20),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: bodyCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Contenido',
                      prefixIcon: Icon(Icons.article_outlined, size: 20),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<String>(
                    value: priority,
                    dropdownColor: Colors.white,
                    decoration: const InputDecoration(
                      labelText: 'Prioridad',
                      prefixIcon: Icon(Icons.flag_rounded, size: 20),
                    ),
                    items: const [
                      DropdownMenuItem(value: 'LOW', child: Text('Baja')),
                      DropdownMenuItem(value: 'NORMAL', child: Text('Normal')),
                      DropdownMenuItem(value: 'HIGH', child: Text('Alta')),
                    ],
                    onChanged: (v) => setDlgState(() => priority = v!),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text(
                'Cancelar',
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                Navigator.pop(ctx);
                context.read<AdminCubit>().createAnnouncement(
                  titleCtrl.text.trim(),
                  bodyCtrl.text.trim(),
                  priority,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryVinotinto,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'Publicar',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── TARJETA DE ANUNCIO REDISEÑADA ───────────────────────────
class _AnnouncementCard extends StatelessWidget {
  final AnnouncementModel ann;
  const _AnnouncementCard({required this.ann});

  Color get _priorityColor {
    switch (ann.priority) {
      case 'HIGH':
        return AppTheme.darkRed;
      case 'NORMAL':
        return const Color(0xFF6A1B29); // Sintonizado con la paleta actual
      default:
        return const Color(0xFF64748B);
    }
  }

  String get _priorityLabel {
    switch (ann.priority) {
      case 'HIGH':
        return 'Alta';
      case 'NORMAL':
        return 'Normal';
      default:
        return 'Baja';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    ann.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14,
                      color: Color(0xFF1E293B),
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _priorityColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _priorityLabel,
                    style: TextStyle(
                      fontSize: 10,
                      color: _priorityColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              ann.body,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF475569),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    ann.authorName ?? 'Administrador',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF94A3B8),
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Row(
                  children: [
                    Text(
                      ann.isActive ? 'ACTIVO' : 'INACTIVO',
                      style: TextStyle(
                        fontSize: 10,
                        color: ann.isActive
                            ? const Color(0xFF0D9488)
                            : const Color(0xFF94A3B8),
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(width: 2),
                    Transform.scale(
                      scale: 0.75,
                      child: Switch(
                        value: ann.isActive,
                        activeColor: const Color(0xFF0D9488),
                        activeTrackColor: const Color(0xFFCCFBF1),
                        inactiveThumbColor: const Color(0xFF94A3B8),
                        inactiveTrackColor: const Color(0xFFE2E8F0),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        onChanged: (_) => context
                            .read<AdminCubit>()
                            .toggleAnnouncement(ann.id),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
