import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

class CustomCard extends StatelessWidget {
  final Map<String, dynamic> item;

  const CustomCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    // Enhanced priority color scheme with more refined colors
    Color priorityColor;
    Color priorityBackgroundColor;

    if (item['priority'] == 'High') {
      priorityColor = const Color(0xFFE53935);         // Refined red
      priorityBackgroundColor = const Color(0xFFFFEBEE);
    } else if (item['priority'] == 'Medium') {
      priorityColor = const Color(0xFFFB8C00);         // Vibrant orange
      priorityBackgroundColor = const Color(0xFFFFF3E0);
    } else {
      priorityColor = const Color(0xFF43A047);         // Pleasant green
      priorityBackgroundColor = const Color(0xFFE8F5E9);
    }

    // Enhanced type color scheme with distinct yet harmonious colors
    Color typeColor;
    switch (item['type']?.toLowerCase() ?? '') {
      case 'task':
        typeColor = const Color(0xFF1E88E5);          // Modern blue
        break;
      case 'meeting':
        typeColor = const Color(0xFF8E24AA);          // Rich purple
        break;
      case 'call':
        typeColor = const Color(0xFF00897B);          // Teal
        break;
      case 'lead':
        typeColor = const Color(0xFF7CB342);          // Lime green
        break;
      default:
        typeColor = const Color(0xFF546E7A);          // Blue-grey
    }

    // Enhanced status color scheme with more modern tones
    Color statusColor;
    switch (item['status']?.toLowerCase() ?? '') {
      case 'completed':
        statusColor = const Color(0xFF43A047);        // Success green
        break;
      case 'in progress':
        statusColor = const Color(0xFF039BE5);        // Process blue
        break;
      case 'pending':
        statusColor = const Color(0xFFFFB300);        // Warm amber
        break;
      default:
        statusColor = const Color(0xFF78909C);        // Slate grey
    }

    // Define colors for other badge types
    final dateColor = const Color(0xFF5C6BC0);         // Indigo
    final timeColor = const Color(0xFF26A69A);         // Teal
    final locationColor = const Color(0xFFEF6C00);     // Deep Orange
    final participantColor = const Color(0xFF7B1FA2);  // Purple

    // Format date if available
    String formattedDate = '';
    if (item['date'] != null) {
      try {
        final date = DateTime.parse(item['date'].toString());
        formattedDate = DateFormat('MMM d, yyyy').format(date);
      } catch (e) {
        formattedDate = item['date'].toString();
      }
    }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      elevation: 3,
      color: Colors.white,
      shadowColor: Colors.black12,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: Colors.grey.shade100,
          width: 1,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
        // Card header with type indicator
        Container(
        decoration: BoxDecoration(
        color: typeColor.withOpacity(0.08),
        border: Border(
          left: BorderSide(
            color: typeColor,
            width: 6,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              item['title'] ?? '',
              style: GoogleFonts.inter(
                fontWeight: FontWeight.w600,
                fontSize: 16.5,
                color: const Color(0xFF1A2025),
                letterSpacing: -0.3,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: typeColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: typeColor.withOpacity(0.08),
                  blurRadius: 4,
                  offset: const Offset(0, 1),
                ),
              ],
            ),
            child: Text(
              (item['type'] ?? '').toUpperCase(),
              style: GoogleFonts.inter(
                color: typeColor,
                fontWeight: FontWeight.w600,
                fontSize: 12,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    ),

    // Card content
    Padding(
    padding: const EdgeInsets.all(18),
    child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
    // Badges for all metadata items
    Wrap(
    spacing: 12,
    runSpacing: 12,
    children: [
    // Date badge
    if (formattedDate.isNotEmpty)
    _buildBadge(
    icon: Icons.calendar_today_rounded,
    text: formattedDate,
    color: dateColor,
    ),

    // Time badge
    if (item['time'] != null)
    _buildBadge(
    icon: Icons.access_time_rounded,
    text: item['time'].toString(),
    color: timeColor,
    ),

    // Location badge
    if (item['location'] != null)
    _buildBadge(
    icon: Icons.location_on_rounded,
    text: item['location'].toString(),
    color: locationColor,
    ),

    // Participant badge
    if (item['participant'] != null)
    _buildBadge(
    icon: Icons.person_rounded,
    text: item['participant'].toString(),
    color: participantColor,
    ),

    // Status badge
    if (item['status'] != null)
    _buildBadge(
    icon: Icons.checklist_rounded,
    text: item['status'].toString(),
    color: statusColor,
    ),

    // Priority badge
    if (item['priority'] != null)
    _buildBadge(
    icon: Icons.flag_rounded,
    text: '${item['priority']} Priority',
    color: priorityColor,
    backgroundColor: priorityBackgroundColor,
    ),
    ],
    ),
    ],
    ),
    ),
    ],
    ),
    ),
    );
    }

  // Helper method to build consistent badge widgets
  Widget _buildBadge({
    required IconData icon,
    required String text,
    required Color color,
    Color? backgroundColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor ?? color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: color.withOpacity(0.25),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.08),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: GoogleFonts.inter(
              color: color,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}