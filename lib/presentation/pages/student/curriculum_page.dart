import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../blocs/curriculum/curriculum_cubit.dart';
import '../../blocs/curriculum/curriculum_state.dart';
import '../../../data/models/curriculum_model.dart';
import '../../widgets/app_drawer.dart'; // Asegúrate de importar tu Drawer

class CurriculumPage extends StatefulWidget {
  const CurriculumPage({super.key});

  @override
  State<CurriculumPage> createState() => _CurriculumPageState();
}

class _CurriculumPageState extends State<CurriculumPage> {
  static const Color brandVinotinto = Color(
    0xFF6A1B29,
  ); // Usando tu color exacto

  @override
  void initState() {
    super.initState();
    context.read<CurriculumCubit>().loadCurriculum();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CurriculumCubit, CurriculumState>(
      builder: (context, state) {
        if (state is CurriculumLoading) {
          return const Scaffold(
            backgroundColor: Color(0xFFF8FAFC),
            body: Center(
              child: CircularProgressIndicator(color: brandVinotinto),
            ),
          );
        }

        if (state is CurriculumError) {
          return Scaffold(
            backgroundColor: const Color(0xFFF8FAFC),
            appBar: AppBar(
              title: const Text(
                'Plan de Estudios',
                style: TextStyle(
                  color: Color(0xFF1E293B),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              backgroundColor: Colors.white,
              elevation: 0,
              // Botón hamburguesa para no quedar atrapado en el error
              leading: Builder(
                builder: (context) => IconButton(
                  icon: const Icon(
                    Icons.menu_rounded,
                    color: Color(0xFF1E293B),
                  ),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
            ),
            drawer: const AppDrawer(),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  state.message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: brandVinotinto,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }

        if (state is CurriculumLoaded) {
          return DefaultTabController(
            length: state.semesters.length,
            child: Scaffold(
              backgroundColor: const Color(0xFFF8FAFC),
              // Inyectamos el menú lateral aquí
              drawer: const AppDrawer(),
              appBar: AppBar(
                backgroundColor: Colors.white,
                elevation: 0,
                centerTitle: true,
                title: const Text(
                  'Malla Curricular',
                  style: TextStyle(
                    color: Color(0xFF1E293B),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                // 🍔 Botón Hamburguesa oficial para interactuar con tu AppDrawer
                leading: Builder(
                  builder: (context) => IconButton(
                    icon: const Icon(
                      Icons.menu_rounded,
                      color: Color(0xFF1E293B),
                      size: 24,
                    ),
                    onPressed: () => Scaffold.of(context).openDrawer(),
                  ),
                ),
                // Rediseño estético y minimalista de la barra de Semestres
                bottom: PreferredSize(
                  preferredSize: const Size.fromHeight(50),
                  child: Container(
                    height: 50,
                    padding: const EdgeInsets.only(bottom: 8, top: 2),
                    color: Colors.white,
                    child: TabBar(
                      isScrollable: true,
                      physics: const BouncingScrollPhysics(),
                      // Eliminamos la línea rígida inferior por completo
                      indicator: BoxDecoration(
                        color: brandVinotinto.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      labelColor: brandVinotinto,
                      unselectedLabelColor: const Color(0xFF64748B),
                      labelStyle: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 13,
                      ),
                      // Añade separación interna limpia a las "píldoras"
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      labelPadding: const EdgeInsets.symmetric(horizontal: 16),
                      tabs: state.semesters
                          .map(
                            (sem) => Tab(
                              child: Text('Semestre ${sem.semesterNumber}'),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),
              ),
              body: TabBarView(
                physics: const BouncingScrollPhysics(),
                children: state.semesters.map((semester) {
                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    itemCount: semester.subjects.length,
                    itemBuilder: (context, index) {
                      final subject = semester.subjects[index];
                      return _buildSubjectCard(subject);
                    },
                  );
                }).toList(),
              ),
            ),
          );
        }

        return const SizedBox();
      },
    );
  }

  Widget _buildSubjectCard(SubjectModel subject) {
    Color statusColor;
    String labelText;
    IconData iconData;

    switch (subject.status) {
      case 'APPROVED':
        statusColor = const Color(0xFF10B981);
        labelText = 'Aprobada';
        iconData = Icons.check_circle_rounded;
        break;
      case 'CURSING':
        statusColor = brandVinotinto;
        labelText = 'Cursando';
        iconData = Icons.play_circle_fill_rounded;
        break;
      case 'FAILED':
        statusColor = const Color(0xFFEF4444);
        labelText = 'Reprobada';
        iconData = Icons.cancel_rounded;
        break;
      default:
        statusColor = const Color(0xFF64748B);
        labelText = 'Pendiente';
        iconData = Icons.panorama_fish_eye_rounded;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Icon(iconData, color: statusColor, size: 22),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    subject.name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${subject.code}  •  ${subject.credits} Créditos',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                  if (subject.prerequisiteCode != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Prerrequisito: ${subject.prerequisiteCode}',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFF94A3B8),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                subject.finalGrade != null
                    ? '$labelText (${subject.finalGrade})'
                    : labelText,
                style: TextStyle(
                  color: statusColor,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
