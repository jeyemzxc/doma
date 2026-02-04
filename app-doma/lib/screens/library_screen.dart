import 'package:flutter/material.dart';
import '../widgets/about_dialog.dart';
import '../widgets/how_to_use_dialog.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF9),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const Padding(
          padding: EdgeInsets.only(left: 12.0),
          child: Icon(Icons.eco, color: Color(0xFF009465), size: 24),
        ),
        title: const Text(
          'Crop Library',
          style: TextStyle(
            color: Colors.black87,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        titleSpacing: 4,
        actions: [
          IconButton(
            icon: Icon(
              Icons.menu_book_outlined,
              color: Colors.grey[600],
              size: 24,
            ),
            onPressed: () {
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => const HowToUseDialog(),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8.0),
            child: IconButton(
              icon: Icon(Icons.help_outline, color: Colors.grey[600], size: 24),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => const DomaAboutDialog(),
                );
              },
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Camote Varieties',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Doma can classify 4 varieties commonly found in the Philippines.',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                _buildVarietyCard(
                  title: 'Kadulaw',
                  localName: 'Orange Sweet Potato',
                  scientificName: 'Ipomoea batatas',
                  skinTag: 'Light orange to peach',
                  fleshTag: 'Orange',
                ),
                const SizedBox(height: 12),
                _buildVarietyCard(
                  title: 'Minamon',
                  localName: 'Yellow Sweet Potato',
                  scientificName: 'Ipomoea batatas',
                  skinTag: 'Yellow to tan',
                  fleshTag: 'Yellow',
                ),
                const SizedBox(height: 24),
                _buildVarietyCard(
                  title: 'Tapol',
                  localName: 'White Sweet Potato',
                  scientificName: 'Ipomoea batatas',
                  skinTag: 'White to cream',
                  fleshTag: 'Purple',
                ),
                const SizedBox(height: 12),
                _buildVarietyCard(
                  title: 'Kadabaw',
                  localName: 'Purple Sweet Potato',
                  scientificName: 'Ipomoea batatas',
                  skinTag: 'Purple to violet',
                  fleshTag: 'Yellow',
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildVarietyCard({
    required String title,
    required String localName,
    required String scientificName,
    required String skinTag,
    String? fleshTag,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: Colors.black87,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              localName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF009465),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              scientificName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontStyle: FontStyle.italic,
                color: Colors.grey[500],
              ),
            ),
            const SizedBox(height: 12),
            _buildLabeledTag('Skin:', skinTag),
            if (fleshTag != null) ...[
              const SizedBox(height: 6),
              _buildLabeledTag('Flesh:', fleshTag),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLabeledTag(String label, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: Colors.grey[600],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
