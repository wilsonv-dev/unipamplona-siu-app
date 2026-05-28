import 'package:flutter/material.dart';
import '../../../data/models/group_student_model.dart';

class StudentDetailPage extends StatelessWidget {
  final GroupStudentModel student;

  const StudentDetailPage({super.key, required this.student});

  static const Color primaryVinotinto = Color(0xFF6A1B29);

  @override
  Widget build(BuildContext context) {
    // Calcular aportes por corte
    final c1Follow = student.cut1Follow ?? 0.0;
    final c1Exam = student.cut1Exam ?? 0.0;
    final c2Follow = student.cut2Follow ?? 0.0;
    final c2Exam = student.cut2Exam ?? 0.0;
    final c3Follow = student.cut3Follow ?? 0.0;
    final c3Exam = student.cut3Exam ?? 0.0;

    final aporte1 = (c1Follow * 0.15) + (c1Exam * 0.20);
    final aporte2 = (c2Follow * 0.15) + (c2Exam * 0.20);
    final aporte3 = (c3Follow * 0.10) + (c3Exam * 0.20);
    final score = student.score ?? (aporte1 + aporte2 + aporte3);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Ficha Académica',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: primaryVinotinto,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Header
            const CircleAvatar(
              radius: 40,
              backgroundColor: Color(0xFFF1F5F9),
              child: Icon(
                Icons.person_rounded,
                size: 40,
                color: primaryVinotinto,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              student.fullName,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: primaryVinotinto,
              ),
            ),
            Text(
              'Código: ${student.code}',
              style: const TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Divider(color: Color(0xFFF1F5F9), thickness: 1.5),
            ),

            // Cortes
            _buildCutSection(
              'CORTE 1 (35%)',
              follow: c1Follow.toStringAsFixed(1),
              exam: c1Exam.toStringAsFixed(1),
              total: aporte1.toStringAsFixed(2),
            ),
            _buildCutSection(
              'CORTE 2 (35%)',
              follow: c2Follow.toStringAsFixed(1),
              exam: c2Exam.toStringAsFixed(1),
              total: aporte2.toStringAsFixed(2),
            ),
            _buildCutSection(
              'CORTE 3 (30%)',
              follow: c3Follow.toStringAsFixed(1),
              exam: c3Exam.toStringAsFixed(1),
              total: aporte3.toStringAsFixed(2),
            ),

            const Divider(height: 30),

            // Nota acumulada
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'NOTA ACUMULADA',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    score.toStringAsFixed(2),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: score >= 3.0
                          ? Colors.green.shade700
                          : primaryVinotinto,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCutSection(
    String title, {
    required String follow,
    required String exam,
    required String total,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 12,
              color: primaryVinotinto,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildSubItem('Seguimiento', follow),
              _buildSubItem('Examen', exam),
              _buildSubItem('Aporte', total, isCalculated: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSubItem(
    String label,
    String value, {
    bool isCalculated = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: isCalculated ? FontWeight.bold : FontWeight.w500,
            color: isCalculated ? Colors.green.shade700 : Colors.black87,
          ),
        ),
      ],
    );
  }
}
