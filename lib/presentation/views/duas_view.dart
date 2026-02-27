import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';

class DuasView extends StatefulWidget {
  const DuasView({super.key});

  @override
  State<DuasView> createState() => _DuasViewState();
}

class _DuasViewState extends State<DuasView>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  int _expandedIndex = -1;

  final List<Map<String, dynamic>> _categories = [
    {
      'name': 'Morning',
      'icon': '🌅',
      'color': AppColors.sunriseColor,
      'duas': AppConstants.morningDuas,
    },
    {
      'name': 'Iftar',
      'icon': '🌙',
      'color': AppColors.maghribColor,
      'duas': AppConstants.breakingFastDuas,
    },
    {
      'name': 'Evening',
      'icon': '🌃',
      'color': AppColors.ishaColor,
      'duas': AppConstants.eveningDuas,
    },
    {
      'name': 'After Prayer',
      'icon': '🙏',
      'color': AppColors.primaryLight,
      'duas': AppConstants.afterPrayerDuas,
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: _categories.length, vsync: this);
    _tabController.addListener(() => setState(() => _expandedIndex = -1));
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.darkBg,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            pinned: true,
            backgroundColor: AppColors.darkBg,
            title: Text(
              'Duas & Supplications',
              style: GoogleFonts.playfairDisplay(
                color: AppColors.gold,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            centerTitle: true,
            bottom: TabBar(
              controller: _tabController,
              isScrollable: true,
              indicatorColor: AppColors.gold,
              indicatorWeight: 3,
              labelStyle: GoogleFonts.nunito(
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
              unselectedLabelStyle: GoogleFonts.nunito(fontSize: 13),
              labelColor: AppColors.gold,
              unselectedLabelColor: AppColors.textDim,
              tabs: _categories.map((cat) {
                return Tab(
                  child: Row(
                    children: [
                      Text(cat['icon'] as String),
                      const SizedBox(width: 6),
                      Text(cat['name'] as String),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabController,
          children: _categories.asMap().entries.map((entry) {
            final cat = entry.value;
            final duas = cat['duas'] as List<Map<String, String>>;
            final color = cat['color'] as Color;

            return ListView.builder(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
              itemCount: duas.length + 1,
              itemBuilder: (context, i) {
                if (i == 0) {
                  return _buildCategoryHeader(cat, color);
                }
                final dua = duas[i - 1];
                final isExpanded = _expandedIndex == i - 1;
                return _buildDuaCard(dua, color, isExpanded, i - 1);
              },
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildCategoryHeader(Map<String, dynamic> cat, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [color.withOpacity(0.2), color.withOpacity(0.05)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Text(cat['icon'] as String, style: const TextStyle(fontSize: 32)),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${cat['name']} Duas',
                style: GoogleFonts.playfairDisplay(
                  color: color,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                '${(cat['duas'] as List).length} supplications',
                style:
                    GoogleFonts.nunito(color: AppColors.textDim, fontSize: 13),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(duration: 600.ms).slideY(begin: -0.2);
  }

  Widget _buildDuaCard(
      Map<String, String> dua, Color color, bool isExpanded, int index) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() => _expandedIndex = isExpanded ? -1 : index);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: isExpanded ? color.withOpacity(0.1) : AppColors.darkCard,
          border: Border.all(
            color:
                isExpanded ? color.withOpacity(0.5) : AppColors.darkCardLight,
            width: isExpanded ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color.withOpacity(0.2),
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: GoogleFonts.nunito(
                          color: color,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      dua['title'] ?? '',
                      style: GoogleFonts.nunito(
                        color: isExpanded ? color : AppColors.textLight,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    duration: const Duration(milliseconds: 300),
                    turns: isExpanded ? 0.5 : 0,
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: isExpanded ? color : AppColors.textDim,
                    ),
                  ),
                ],
              ),
            ),
            if (isExpanded)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Divider(color: AppColors.darkCardLight),
                    const SizedBox(height: 12),
                    // Arabic text
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: color.withOpacity(0.05),
                      ),
                      child: Text(
                        dua['arabic'] ?? '',
                        style: GoogleFonts.amiri(
                          color: AppColors.textLight,
                          fontSize: 22,
                          height: 2.0,
                        ),
                        textAlign: TextAlign.right,
                        textDirection: TextDirection.rtl,
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Transliteration
                    Text(
                      dua['transliteration'] ?? '',
                      style: GoogleFonts.nunito(
                        color: color,
                        fontSize: 13,
                        fontStyle: FontStyle.italic,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Translation
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        color: AppColors.darkCardLight,
                      ),
                      child: Text(
                        dua['translation'] ?? '',
                        style: GoogleFonts.nunito(
                          color: AppColors.textDim,
                          fontSize: 13,
                          height: 1.6,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Copy button
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton.icon(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(
                              text:
                                  '${dua['arabic']}\n\n${dua['transliteration']}\n\n${dua['translation']}',
                            ));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Dua copied to clipboard',
                                  style: GoogleFonts.nunito(),
                                ),
                                backgroundColor: color,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            );
                          },
                          icon: const Icon(Icons.copy_rounded, size: 16),
                          label: const Text('Copy'),
                          style: TextButton.styleFrom(foregroundColor: color),
                        ),
                      ],
                    ),
                  ],
                ).animate().fadeIn(duration: 300.ms).slideY(begin: -0.05),
              ),
          ],
        ),
      ),
    )
        .animate()
        .fadeIn(duration: 400.ms, delay: (index * 100).ms)
        .slideX(begin: 0.1);
  }
}
