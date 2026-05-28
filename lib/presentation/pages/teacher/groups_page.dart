import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../blocs/teacher/teacher_cubit.dart';
import '../../../core/config/theme.dart';
import '../../../core/di/injection.dart';
import '../../../data/repositories/teacher_repository.dart';
import '../../widgets/app_drawer.dart';

class GroupsPage extends StatelessWidget {
  const GroupsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TeacherCubit(sl<TeacherRepository>())..loadGroups(),
      child: const _GroupsView(),
    );
  }
}

class _GroupsView extends StatefulWidget {
  const _GroupsView();

  @override
  State<_GroupsView> createState() => _GroupsViewState();
}

class _GroupsViewState extends State<_GroupsView> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryVinotinto = Color(
      0xFF6A1B29,
    ); // El color institucional que usas en el Drawer

    return Scaffold(
      backgroundColor:
          Colors.white, // Fondo de la pantalla 100% blanco y limpio
      appBar: AppBar(
        title: const Text('Mis Grupos'),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor:
            primaryVinotinto, // Letras del AppBar del color institucional
      ),

      drawer: const AppDrawer(),

      body: Column(
        children: [
          // 🔍 Buscador Minimalista Gris Suave (Sin Azules)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
              style: const TextStyle(
                color: primaryVinotinto,
                fontWeight: FontWeight.w500,
              ),
              decoration: InputDecoration(
                hintText: 'Buscar asignatura o grupo...',
                hintStyle: TextStyle(
                  color: primaryVinotinto.withValues(alpha: 0.4),
                ),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  size: 20,
                  color: primaryVinotinto,
                ),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(
                          Icons.clear_rounded,
                          size: 18,
                          color: primaryVinotinto,
                        ),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: const Color(
                  0xFFF1F5F9,
                ), // Gris neutro muy limpio, saca el azul de aquí
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          Expanded(
            child: BlocBuilder<TeacherCubit, TeacherState>(
              builder: (context, state) {
                if (state is TeacherLoading || state is TeacherInitial) {
                  return const Center(
                    child: CircularProgressIndicator(color: primaryVinotinto),
                  );
                }
                if (state is TeacherError) {
                  return Center(
                    child: Text(
                      state.message,
                      style: const TextStyle(color: AppTheme.darkRed),
                    ),
                  );
                }
                if (state is TeacherGroupsLoaded) {
                  if (state.groups.isEmpty) {
                    return const Center(
                      child: Text(
                        'No tienes grupos asignados',
                        style: TextStyle(color: primaryVinotinto),
                      ),
                    );
                  }

                  final filteredGroups = state.groups.where((g) {
                    final course = g['course'] ?? {};
                    final courseName = (course['name'] ?? '')
                        .toString()
                        .toLowerCase();
                    final groupCode = (g['groupCode'] ?? '')
                        .toString()
                        .toLowerCase();
                    return courseName.contains(_searchQuery) ||
                        groupCode.contains(_searchQuery);
                  }).toList();

                  if (filteredGroups.isEmpty) {
                    return const Center(
                      child: Text(
                        'No se encontraron coincidencias',
                        style: TextStyle(
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredGroups.length,
                    itemBuilder: (_, i) {
                      final g = filteredGroups[i];
                      final course = g['course'] ?? {};

                      return Card(
                        elevation: 0,
                        color: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                          side: BorderSide(
                            color: Colors.grey.shade200,
                            width: 1,
                          ), // Borde gris suave sutil
                        ),
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 4,
                          ),
                          leading: const CircleAvatar(
                            backgroundColor: Color(
                              0xFFF1F5F9,
                            ), // Fondo gris limpio para el icono
                            child: Icon(Icons.class_, color: primaryVinotinto),
                          ),
                          title: Text(
                            course['name'] ?? '',
                            style: const TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                              color: primaryVinotinto,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              'Grupo ${g['groupCode'] ?? ''} · '
                              '${g['_count']?['enrollments'] ?? 0} estudiantes',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          trailing: const Icon(
                            Icons.chevron_right_rounded,
                            color: primaryVinotinto,
                          ),
                          onTap: () {
                            context.push(
                              '/teacher/group-students',
                              extra: {
                                'groupId': g['id'] as int,
                                'groupName': course['name'] as String,
                              },
                            );
                          },
                        ),
                      );
                    },
                  );
                }
                return const SizedBox();
              },
            ),
          ),
        ],
      ),
    );
  }
}
