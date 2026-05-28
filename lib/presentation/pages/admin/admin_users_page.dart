import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/admin/admin_cubit.dart';
import '../../../core/config/theme.dart';
import '../../../core/di/injection.dart';
import '../../../data/repositories/admin_repository.dart';
import '../../../data/models/user_model.dart';
import '../../widgets/app_drawer.dart';
import 'admin_user_detail.dart';

class AdminUsersPage extends StatelessWidget {
  const AdminUsersPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AdminCubit(sl<AdminRepository>())..loadStudents(),
      child: const _AdminUsersView(),
    );
  }
}

class _AdminUsersView extends StatefulWidget {
  const _AdminUsersView();

  @override
  State<_AdminUsersView> createState() => _AdminUsersViewState();
}

class _AdminUsersViewState extends State<_AdminUsersView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        _searchCtrl.clear();
        if (_tabController.index == 0) {
          context.read<AdminCubit>().loadStudents();
        } else {
          context.read<AdminCubit>().loadTeachers();
        }
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }

  void _search(String query) {
    final q = query.isEmpty ? null : query;
    if (_tabController.index == 0) {
      context.read<AdminCubit>().loadStudents(search: q);
    } else {
      context.read<AdminCubit>().loadTeachers(search: q);
    }
  }

  @override
  Widget build(BuildContext context) {
    final globalKey = GlobalKey<ScaffoldState>();
    const textDark = Color(0xFF1E293B);
    const textGrey = Color(0xFF64748B);
    const primaryVinotinto = Color(0xFF6A1B29);

    return Scaffold(
      key: globalKey,
      backgroundColor: const Color(0xFFF8FAFC),
      drawer: const AppDrawer(),

      // 🏛 APPBAR ULTRA MINIMALISTA: SIN ESCUDO Y SIN BARRA INFERIOR DE PESTAÑAS
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FAFC),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.menu, color: textDark),
          onPressed: () => globalKey.currentState?.openDrawer(),
        ),
        title: const Text(
          'Gestión de Usuarios',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: textDark,
            letterSpacing: -0.5,
          ),
        ),
        centerTitle:
            false, // Alineado limpiamente a la izquierda al lado del menú
      ),

      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 🔄 SELECTOR DE PESTAÑAS EN LÍNEA DENTRO DEL BODY (Estilo píldoras minimalistas)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              children: [
                _TabButton(
                  label: 'Estudiantes',
                  isSelected: _tabController.index == 0,
                  onTap: () {
                    setState(() => _tabController.index = 0);
                  },
                ),
                const SizedBox(width: 8),
                _TabButton(
                  label: 'Docentes',
                  isSelected: _tabController.index == 1,
                  onTap: () {
                    setState(() => _tabController.index = 1);
                  },
                ),
              ],
            ),
          ),

          // 🔍 CAJA DE BÚSQUEDA
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
            child: TextField(
              controller: _searchCtrl,
              onChanged: _search,
              style: const TextStyle(
                color: textDark,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                hintText: 'Buscar por nombre, código o correo...',
                hintStyle: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: Color(0xFF94A3B8),
                  size: 20,
                ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: primaryVinotinto,
                    width: 1.5,
                  ),
                ),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.clear_rounded,
                          color: textGrey,
                          size: 20,
                        ),
                        onPressed: () {
                          _searchCtrl.clear();
                          _search('');
                        },
                      )
                    : null,
              ),
            ),
          ),

          // LISTADO DE USUARIOS REACTIVO
          Expanded(
            child: BlocBuilder<AdminCubit, AdminState>(
              builder: (context, state) {
                if (state is AdminLoading) {
                  return const Center(
                    child: CircularProgressIndicator(color: primaryVinotinto),
                  );
                }
                if (state is AdminError) {
                  return Center(
                    child: Text(
                      state.message,
                      style: const TextStyle(
                        color: AppTheme.darkRed,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }

                List<UserModel> users = [];
                String listType = 'students';

                if (state is AdminStudentsLoaded) {
                  users = state.students;
                  listType = 'students';
                } else if (state is AdminTeachersLoaded) {
                  users = state.teachers;
                  listType = 'teachers';
                }

                if (users.isEmpty) {
                  return const Center(
                    child: Text(
                      'No se encontraron usuarios',
                      style: TextStyle(
                        color: textGrey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  color: primaryVinotinto,
                  onRefresh: () async {
                    if (_tabController.index == 0) {
                      context.read<AdminCubit>().loadStudents();
                    } else {
                      context.read<AdminCubit>().loadTeachers();
                    }
                  },
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 4,
                    ),
                    itemCount: users.length,
                    itemBuilder: (_, i) =>
                        _UserCard(user: users[i], listType: listType),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// 📌 BOTÓN COMODÍN DE PESTAÑA MODERNA (Píldora plana)
class _TabButton extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabButton({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const primaryVinotinto = Color(0xFF6A1B29);
    const textDark = Color(0xFF1E293B);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? primaryVinotinto : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? primaryVinotinto : const Color(0xFFE2E8F0),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: isSelected ? Colors.white : textDark,
          ),
        ),
      ),
    );
  }
}

// 📌 TARJETA DE USUARIO CON ENFOQUE LIMPIO
class _UserCard extends StatelessWidget {
  final UserModel user;
  final String listType;
  const _UserCard({required this.user, required this.listType});

  @override
  Widget build(BuildContext context) {
    const textDark = Color(0xFF1E293B);
    const textGrey = Color(0xFF64748B);

    final Color roleColor = listType == 'students'
        ? const Color(0xFF0284C7)
        : const Color(0xFF0D9488);
    final Color roleBg = listType == 'students'
        ? const Color(0xFFF0F9FF)
        : const Color(0xFFF0FDF4);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: CircleAvatar(
          radius: 22,
          backgroundColor: user.isActive ? roleBg : const Color(0xFFF1F5F9),
          child: Text(
            user.firstName.isNotEmpty ? user.firstName[0].toUpperCase() : '?',
            style: TextStyle(
              color: user.isActive ? roleColor : const Color(0xFF94A3B8),
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
        ),
        title: Text(
          user.fullName,
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: textDark,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                user.email,
                style: const TextStyle(
                  fontSize: 11,
                  color: textGrey,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              if (user.program != null)
                Text(
                  '${user.program} · Sem. ${user.currentSemester}',
                  style: TextStyle(
                    fontSize: 11,
                    color: roleColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              if (user.department != null)
                Text(
                  '${user.title ?? ''} · ${user.department}',
                  style: TextStyle(
                    fontSize: 11,
                    color: roleColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: user.isActive
                    ? const Color(0xFFDCFCE7)
                    : const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                user.isActive ? 'Activo' : 'Suspendido',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  color: user.isActive
                      ? const Color(0xFF15803D)
                      : const Color(0xFFB91C1C),
                ),
              ),
            ),
            const SizedBox(width: 6),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF94A3B8),
              size: 22,
            ),
          ],
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: context.read<AdminCubit>(),
              child: AdminUserDetailPage(user: user, listType: listType),
            ),
          ),
        ),
      ),
    );
  }
}
