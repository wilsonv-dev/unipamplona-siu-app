import 'package:flutter/material.dart';
import '../../widgets/app_drawer.dart';

class TeacherAnnouncementsPage extends StatelessWidget {
  const TeacherAnnouncementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryVinotinto = Color(0xFF6A1B29);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: primaryVinotinto),
        title: const Text(
          'Anuncios Institucionales',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.w900,
            fontSize: 20,
          ),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: 2,
        itemBuilder: (context, index) {
          return _AnnouncementCard(
            isUrgent: index == 0,
            title: index == 0
                ? 'Cierre de Sistema para Primer Corte'
                : 'Evaluación Docente 2026-I',
            date: '18 de Mayo, 2026',
            content: index == 0
                ? 'Se recuerda a todos los docentes que la plataforma SIU cerrará la carga de notas este viernes a las 23:59.'
                : 'Ya se encuentra habilitado el proceso de autoevaluación en el portal institucional.',
          );
        },
      ),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  final bool isUrgent;
  final String title, date, content;
  const _AnnouncementCard({
    required this.isUrgent,
    required this.title,
    required this.date,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: isUrgent
                      ? const Color(0xFFFFEAEA)
                      : const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  isUrgent ? 'URGENTE' : 'GENERAL',
                  style: TextStyle(
                    color: isUrgent ? Colors.red[800] : Colors.blue[800],
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                date,
                style: const TextStyle(color: Colors.grey, fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 16,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            content,
            style: const TextStyle(
              color: Color(0xFF64748B),
              height: 1.4,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
