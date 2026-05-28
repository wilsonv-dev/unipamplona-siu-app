import 'package:flutter/material.dart';

class GradeCalculatorPage extends StatefulWidget {
  final String studentName;
  final Function(double) onGradeCalculated;

  const GradeCalculatorPage({
    super.key,
    required this.studentName,
    required this.onGradeCalculated,
  });

  @override
  State<GradeCalculatorPage> createState() => _GradeCalculatorPageState();
}

class _GradeCalculatorPageState extends State<GradeCalculatorPage> {
  // Controladores de texto para los 3 cortes
  final _q1 = TextEditingController(), _p1 = TextEditingController();
  final _q2 = TextEditingController(), _p2 = TextEditingController();
  final _q3 = TextEditingController(), _p3 = TextEditingController();

  double c1Total = 0.0, c2Total = 0.0, c3Total = 0.0, finalGrade = 0.0;

  void _calculateGrades() {
    double q1Val = double.tryParse(_q1.text) ?? 0.0;
    double p1Val = double.tryParse(_p1.text) ?? 0.0;
    double q2Val = double.tryParse(_q2.text) ?? 0.0;
    double p2Val = double.tryParse(_p2.text) ?? 0.0;
    double q3Val = double.tryParse(_q3.text) ?? 0.0;
    double p3Val = double.tryParse(_p3.text) ?? 0.0;

    setState(() {
      // Distribución Unipamplona
      c1Total = (q1Val * 0.15) + (p1Val * 0.20);
      c2Total = (q2Val * 0.15) + (p2Val * 0.20);
      c3Total = (q3Val * 0.10) + (p3Val * 0.20);
      finalGrade = c1Total + c2Total + c3Total;
    });
  }

  @override
  Widget build(BuildContext context) {
    const primaryVinotinto = Color(0xFF6A1B29);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: primaryVinotinto,
        title: Text(
          'Evaluación: ${widget.studentName}',
          style: const TextStyle(fontSize: 16, color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildCorteCard(
              'PRIMER CORTE (35%)',
              _q1,
              _p1,
              'Quices (15%)',
              'Parcial (20%)',
              c1Total,
            ),
            _buildCorteCard(
              'SEGUNDO CORTE (35%)',
              _q2,
              _p2,
              'Quices (15%)',
              'Parcial (20%)',
              c2Total,
            ),
            _buildCorteCard(
              'TERCER CORTE (30%)',
              _q3,
              _p3,
              'Quices (10%)',
              'Parcial (20%)',
              c3Total,
            ),

            // Panel de Resultado Acumulado
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: finalGrade >= 3.0
                      ? Colors.blue.withValues(alpha: 0.3)
                      : Colors.red.withValues(alpha: 0.3),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'NOTA FINAL ACUMULADA:',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  Text(
                    finalGrade.toStringAsFixed(2),
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      color: finalGrade >= 3.0
                          ? Colors.blue[800]
                          : primaryVinotinto,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryVinotinto,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  widget.onGradeCalculated(finalGrade);
                  Navigator.pop(context);
                },
                child: const Text(
                  'Exportar Nota Final',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCorteCard(
    String title,
    TextEditingController q,
    TextEditingController p,
    String qLabel,
    String pLabel,
    double subtotal,
  ) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF475569),
                  fontSize: 13,
                ),
              ),
              Text(
                'Parcial: ${subtotal.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6A1B29),
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: q,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: qLabel,
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (_) => _calculateGrades(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: p,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: pLabel,
                    filled: true,
                    fillColor: const Color(0xFFF8FAFC),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (_) => _calculateGrades(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
