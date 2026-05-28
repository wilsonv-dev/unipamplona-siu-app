import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/network/api_client.dart';
import '../../../core/di/injection.dart';
import '../../widgets/app_drawer.dart';

class AnnouncementsPage extends StatefulWidget {
  const AnnouncementsPage({super.key});

  @override
  State<AnnouncementsPage> createState() => _AnnouncementsPageState();
}

class _AnnouncementsPageState extends State<AnnouncementsPage> {
  static const Color brandVinotinto = Color(0xFF6A1B29);

  List<dynamic> _announcements = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadAnnouncements();
  }

  Future<void> _loadAnnouncements() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final api = sl<ApiClient>();
      final response = await api.dio.get('/student/announcements');
      setState(() {
        _announcements = response.data['data'] as List;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'No se pudieron cargar los anuncios.';
        _loading = false;
      });
    }
  }

  String _formatDate(String raw) {
    try {
      final parsed = DateTime.parse(raw);
      return DateFormat("d 'de' MMMM, yyyy", 'es').format(parsed);
    } catch (_) {
      return raw;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu_rounded, color: Color(0xFF1E293B)),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        title: const Text(
          'Anuncios Institucionales',
          style: TextStyle(
            color: Color(0xFF1E293B),
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: brandVinotinto),
            )
          : _error != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, color: Colors.grey, size: 40),
                  const SizedBox(height: 12),
                  Text(
                    _error!,
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: _loadAnnouncements,
                    child: const Text(
                      'Reintentar',
                      style: TextStyle(color: brandVinotinto),
                    ),
                  ),
                ],
              ),
            )
          : _announcements.isEmpty
          ? const Center(
              child: Text(
                'No hay anuncios registrados por el momento.',
                style: TextStyle(color: Color(0xFF64748B), fontSize: 14),
              ),
            )
          : RefreshIndicator(
              color: brandVinotinto,
              onRefresh: _loadAnnouncements,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                physics: const BouncingScrollPhysics(),
                itemCount: _announcements.length,
                itemBuilder: (context, index) {
                  final a = _announcements[index];
                  final authorData = a['author'];
                  final authorName = authorData != null
                      ? '${authorData['firstName']} ${authorData['lastName']}'
                      : 'Administración';

                  return _AnnouncementCard(
                    isUrgent: a['priority'] == 'HIGH',
                    title: a['title'] ?? '',
                    content: a['body'] ?? '',
                    date: _formatDate(a['createdAt'] ?? ''),
                    author: authorName,
                  );
                },
              ),
            ),
    );
  }
}

class _AnnouncementCard extends StatelessWidget {
  final bool isUrgent;
  final String title, date, author, content;

  const _AnnouncementCard({
    required this.isUrgent,
    required this.title,
    required this.date,
    required this.author,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    final badgeBgColor = isUrgent
        ? const Color(0xFFFFEAEA)
        : const Color(0xFFF1F5F9);
    final badgeTextColor = isUrgent ? Colors.red[800] : const Color(0xFF475569);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isUrgent
              ? Colors.red.withValues(alpha: 0.2)
              : const Color(0xFFE2E8F0),
          width: isUrgent ? 1.2 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.02),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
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
                  color: badgeBgColor,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  isUrgent ? 'URGENTE' : 'GENERAL',
                  style: TextStyle(
                    color: badgeTextColor,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                date,
                style: const TextStyle(
                  color: Color(0xFF94A3B8),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Por: $author',
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF94A3B8),
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            content,
            style: const TextStyle(
              color: Color(0xFF475569),
              height: 1.4,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
