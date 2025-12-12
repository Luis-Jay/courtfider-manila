import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import '../models/court.dart';
import '../models/review.dart';
import '../providers/auth_provider.dart';
import '../providers/court_provider.dart';
import '../widgets/review_card.dart';

class CourtDetailsScreen extends StatefulWidget {
  final Court court;

  const CourtDetailsScreen({super.key, required this.court});

  @override
  State<CourtDetailsScreen> createState() => _CourtDetailsScreenState();
}

class _CourtDetailsScreenState extends State<CourtDetailsScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showTitle = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.offset > 200 && !_showTitle) {
      setState(() => _showTitle = true);
    } else if (_scrollController.offset <= 200 && _showTitle) {
      setState(() => _showTitle = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: _showTitle
                  ? Text(
                      widget.court.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  : null,
              background: _buildCourtImage(),
            ),
            backgroundColor: Colors.orange,
            actions: [
              IconButton(
                icon: const Icon(Icons.share),
                onPressed: _shareCourt,
              ),
              IconButton(
                icon: const Icon(Icons.directions),
                onPressed: _getDirections,
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCourtHeader(),
                  const SizedBox(height: 16),
                  _buildCourtInfo(),
                  const SizedBox(height: 24),
                  _buildRatingSection(),
                  const SizedBox(height: 24),
                  _buildDescription(),
                  const SizedBox(height: 24),
                  _buildReviewsSection(),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(),
    );
  }

  Widget _buildCourtImage() {
    return Stack(
      fit: StackFit.expand,
      children: [
        Container(
          color: Colors.orange.shade100,
          child: const Icon(
            Icons.sports_basketball,
            size: 80,
            color: Colors.orange,
          ),
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                Colors.black.withValues(alpha: 0.7),
              ],
            ),
          ),
        ),
        if (!_showTitle)
          Positioned(
            bottom: 16,
            left: 16,
            right: 16,
            child: Text(
              widget.court.name,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCourtHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.court.name,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: 16,
                    color: Colors.grey.shade600,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      widget.court.address,
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _getTypeColor(widget.court.type),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            widget.court.type.displayName,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCourtInfo() {
    return Row(
      children: [
        Expanded(
          child: _buildInfoItem(
            Icons.star,
            '${widget.court.rating.toStringAsFixed(1)} (${widget.court.reviewCount} reviews)',
            Colors.amber,
          ),
        ),
        if (widget.court.fee != null)
          Expanded(
            child: _buildInfoItem(
              Icons.attach_money,
              widget.court.fee!,
              Colors.green,
            ),
          ),
        Expanded(
          child: _buildInfoItem(
            Icons.access_time,
            'Open 24/7', // You might want to add opening hours to the model
            Colors.blue,
          ),
        ),
      ],
    );
  }

  Widget _buildInfoItem(IconData icon, String text, Color color) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(fontSize: 14),
          ),
        ),
      ],
    );
  }

  Widget _buildRatingSection() {
    return Consumer<CourtProvider>(
      builder: (context, courtProvider, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Rate this court',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                RatingBar.builder(
                  initialRating: 0,
                  minRating: 1,
                  direction: Axis.horizontal,
                  allowHalfRating: true,
                  itemCount: 5,
                  itemSize: 32,
                  itemBuilder: (context, _) => const Icon(
                    Icons.star,
                    color: Colors.amber,
                  ),
                  onRatingUpdate: (rating) {
                    _showAddReviewDialog(rating);
                  },
                ),
                const SizedBox(width: 16),
                TextButton(
                  onPressed: () => _showAddReviewDialog(0),
                  child: const Text('Write a review'),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildDescription() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Description',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 8),
        Text(
          widget.court.description,
          style: TextStyle(
            color: Colors.grey.shade700,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildReviewsSection() {
    return Consumer<CourtProvider>(
      builder: (context, courtProvider, _) {
        final reviews = courtProvider.courtReviews;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Reviews (${reviews.length})',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const Spacer(),
                if (reviews.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      // Navigate to full reviews screen
                    },
                    child: const Text('View all'),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (reviews.isEmpty)
              Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.rate_review_outlined,
                      size: 48,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No reviews yet',
                      style: TextStyle(color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => _showAddReviewDialog(0),
                      child: const Text('Be the first to review'),
                    ),
                  ],
                ),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: reviews.length > 3 ? 3 : reviews.length,
                itemBuilder: (context, index) {
                  return ReviewCard(review: reviews[index]);
                },
              ),
          ],
        );
      },
    );
  }

  Widget _buildBottomBar() {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final isOwner = authProvider.user?.id == widget.court.addedBy;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              top: BorderSide(color: Colors.grey.shade200),
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    // TODO: Implement favorite functionality
                  },
                  icon: const Icon(Icons.favorite_border),
                  label: const Text('Favorite'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey.shade100,
                    foregroundColor: Colors.black87,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _getDirections,
                  icon: const Icon(Icons.directions),
                  label: const Text('Directions'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              if (isOwner) ...[
                const SizedBox(width: 16),
                IconButton(
                  onPressed: _showEditCourtDialog,
                  icon: const Icon(Icons.edit),
                  tooltip: 'Edit court',
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  void _showAddReviewDialog(double initialRating) {
    showDialog(
      context: context,
      builder: (context) => AddReviewDialog(
        courtId: widget.court.id,
        initialRating: initialRating,
      ),
    );
  }

  void _showEditCourtDialog() {
    // TODO: Implement edit court functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Edit court functionality coming soon!')),
    );
  }

  void _shareCourt() {
    // TODO: Implement share functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Share functionality coming soon!')),
    );
  }

  void _getDirections() {
    // TODO: Implement directions functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Directions functionality coming soon!')),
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

class AddReviewDialog extends StatefulWidget {
  final String courtId;
  final double initialRating;

  const AddReviewDialog({
    super.key,
    required this.courtId,
    required this.initialRating,
  });

  @override
  State<AddReviewDialog> createState() => _AddReviewDialogState();
}

class _AddReviewDialogState extends State<AddReviewDialog> {
  final _formKey = GlobalKey<FormState>();
  final _commentController = TextEditingController();
  double _rating = 0;

  @override
  void initState() {
    super.initState();
    _rating = widget.initialRating;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Review'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RatingBar.builder(
              initialRating: _rating,
              minRating: 1,
              direction: Axis.horizontal,
              allowHalfRating: true,
              itemCount: 5,
              itemSize: 32,
              itemBuilder: (context, _) => const Icon(
                Icons.star,
                color: Colors.amber,
              ),
              onRatingUpdate: (rating) {
                setState(() => _rating = rating);
              },
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _commentController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Your review',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter your review';
                }
                return null;
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submitReview,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
          ),
          child: const Text('Submit'),
        ),
      ],
    );
  }

  Future<void> _submitReview() async {
    if (!_formKey.currentState!.validate()) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final courtProvider = Provider.of<CourtProvider>(context, listen: false);

    if (authProvider.user == null) return;

    final review = Review(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      courtId: widget.courtId,
      userId: authProvider.user!.id,
      userName: authProvider.user!.name,
      rating: _rating,
      comment: _commentController.text,
      imagePaths: [], // Local storage - no images for now
      createdAt: DateTime.now(),
    );

    try {
      await courtProvider.addReview(widget.courtId, review);
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Review added successfully!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error adding review: $e')),
        );
      }
    }
  }
}
