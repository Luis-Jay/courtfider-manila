import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/court_provider.dart';
import '../models/court.dart';
import 'court_details_screen.dart';

class CourtsListScreen extends StatefulWidget {
  const CourtsListScreen({super.key});

  @override
  State<CourtsListScreen> createState() => _CourtsListScreenState();
}

class _CourtsListScreenState extends State<CourtsListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _sortBy = 'distance'; // 'distance', 'rating', 'reviews'

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      Provider.of<CourtProvider>(context, listen: false)
          .searchCourts(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<CourtProvider>(
      builder: (context, courtProvider, _) {
        List<Court> courts = courtProvider.courts;

        // Apply sorting
        switch (_sortBy) {
          case 'distance':
            courts = courtProvider.getCourtsSortedByDistance();
            break;
          case 'rating':
            courts = courtProvider.getCourtsSortedByRating();
            break;
          case 'reviews':
            courts = courtProvider.getCourtsSortedByReviewCount();
            break;
        }

        return Column(
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search courts...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            courtProvider.searchCourts('');
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  filled: true,
                  fillColor: Colors.grey.shade100,
                ),
              ),
            ),

            // Filters and sorting
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                children: [
                  // Filter chips
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterChip('All', null),
                          const SizedBox(width: 8),
                          _buildFilterChip('Indoor', CourtType.indoor),
                          const SizedBox(width: 8),
                          _buildFilterChip('Outdoor', CourtType.outdoor),
                          const SizedBox(width: 8),
                          _buildFilterChip('Barangay', CourtType.barangay),
                          const SizedBox(width: 8),
                          _buildFilterChip('Private', CourtType.private),
                        ],
                      ),
                    ),
                  ),

                  // Sort dropdown
                  PopupMenuButton<String>(
                    onSelected: (value) {
                      setState(() => _sortBy = value);
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'distance',
                        child: Text('Sort by Distance'),
                      ),
                      const PopupMenuItem(
                        value: 'rating',
                        child: Text('Sort by Rating'),
                      ),
                      const PopupMenuItem(
                        value: 'reviews',
                        child: Text('Sort by Reviews'),
                      ),
                    ],
                    child: Row(
                      children: [
                        Text(
                          _getSortLabel(_sortBy),
                          style: const TextStyle(fontSize: 14),
                        ),
                        const Icon(Icons.arrow_drop_down),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Courts list
            Expanded(
              child: courts.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.sports_basketball_outlined,
                            size: 64,
                            color: Colors.grey.shade400,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No courts found',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Try adjusting your search or filters',
                            style: TextStyle(color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    )
                  : ListView.builder(
                      itemCount: courts.length,
                      itemBuilder: (context, index) {
                        final court = courts[index];
                        return CourtListItem(
                          court: court,
                          onTap: () => _navigateToCourtDetails(court),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilterChip(String label, CourtType? type) {
    return Consumer<CourtProvider>(
      builder: (context, courtProvider, _) {
        final isSelected = courtProvider.filterType == type;
        return FilterChip(
          label: Text(label),
          selected: isSelected,
          onSelected: (selected) {
            courtProvider.filterByType(selected ? type : null);
          },
          backgroundColor: Colors.white,
          selectedColor: Colors.orange.withValues(alpha: 0.2),
          checkmarkColor: Colors.orange,
        );
      },
    );
  }

  String _getSortLabel(String sortBy) {
    switch (sortBy) {
      case 'distance':
        return 'Distance';
      case 'rating':
        return 'Rating';
      case 'reviews':
        return 'Reviews';
      default:
        return 'Distance';
    }
  }

  void _navigateToCourtDetails(Court court) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CourtDetailsScreen(court: court),
      ),
    );
  }
}

class CourtListItem extends StatelessWidget {
  final Court court;
  final VoidCallback onTap;

  const CourtListItem({
    super.key,
    required this.court,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      court.name,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getTypeColor(court.type),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      court.type.displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                court.address,
                style: TextStyle(color: Colors.grey.shade600),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    Icons.star,
                    size: 16,
                    color: Colors.amber,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    court.rating.toStringAsFixed(1),
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  Text(
                    ' (${court.reviewCount} reviews)',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),
                  if (court.fee != null) ...[
                    const SizedBox(width: 16),
                    Icon(
                      Icons.attach_money,
                      size: 16,
                      color: Colors.green,
                    ),
                    Text(
                      court.fee!,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getTypeColor(CourtType type) {
    switch (type) {
      case CourtType.indoor:
        return Colors.blue;
      case CourtType.outdoor:
        return Colors.green;
      case CourtType.barangay:
        return Colors.orange;
      case CourtType.private:
        return Colors.red;
    }
  }
}
