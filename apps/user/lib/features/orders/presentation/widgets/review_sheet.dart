import 'package:amansi_design_system/amansi_design_system.dart';
import 'package:amansi_reviews/amansi_reviews.dart';
import 'package:flutter/material.dart';

import '../../../../l10n/generated/app_localizations.dart';
import '../../data/order_review_submission.dart';
import '../providers/review_photo_picker_provider.dart';
import 'review_photo_picker.dart';
import 'star_rating_input.dart';
import 'visit_marks_input.dart';

class ReviewSheet extends StatefulWidget {
  const ReviewSheet({
    super.key,
    required this.kind,
    required this.restaurantName,
    required this.hasRider,
    required this.pickPhoto,
  });

  final ReviewKind kind;
  final String restaurantName;
  final bool hasRider;
  final PickReviewPhoto pickPhoto;

  @override
  State<ReviewSheet> createState() => _ReviewSheetState();
}

class _ReviewSheetState extends State<ReviewSheet> {
  final TextEditingController _comment = TextEditingController();
  int _rating = 0;
  int _driverRating = 0;
  VisitMarks _marks = const VisitMarks();

  bool get _isVisit => widget.kind == ReviewKind.onSite;

  final List<String> _photoPaths = [];
  bool _pickingPhoto = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _addPhoto() async {
    if (_pickingPhoto) return;
    _pickingPhoto = true;
    try {
      final path = await widget.pickPhoto();
      if (path != null && mounted && !_photoPaths.contains(path)) setState(() => _photoPaths.add(path));
    } finally {
      _pickingPhoto = false;
    }
  }

  void _submit() {
    final text = _comment.text.trim();
    Navigator.of(context).pop(
      OrderReviewSubmission(
        rating: _rating,
        comment: text.isEmpty ? null : text,
        driverRating: widget.hasRider && _driverRating > 0 ? _driverRating : null,
        marks: _isVisit ? _marks : null,
        photoPaths: List.of(_photoPaths),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AmansiSpacing.m,
        AmansiSpacing.m,
        AmansiSpacing.m,
        AmansiSpacing.m + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _isVisit ? l10n.visitReviewTitle : l10n.reviewTitle,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AmansiSpacing.m),
            Text(
              '${l10n.reviewRestaurantLabel} · ${widget.restaurantName}',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: AmansiSpacing.s),
            StarRatingInput(value: _rating, onChanged: (value) => setState(() => _rating = value)),
            if (_isVisit) ...[
              const SizedBox(height: AmansiSpacing.m),
              VisitMarksInput(marks: _marks, onChanged: (marks) => setState(() => _marks = marks)),
            ],
            if (widget.hasRider) ...[
              const SizedBox(height: AmansiSpacing.m),
              Text(l10n.reviewDriverLabel, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
              const SizedBox(height: AmansiSpacing.s),
              StarRatingInput(value: _driverRating, onChanged: (value) => setState(() => _driverRating = value)),
            ],
            const SizedBox(height: AmansiSpacing.m),
            AmansiInput(
              hintText: l10n.reviewCommentHint,
              controller: _comment,
              minLines: 3,
              maxLines: 5,
              maxLength: 1000,
            ),
            const SizedBox(height: AmansiSpacing.m),
            ReviewPhotoPicker(
              paths: _photoPaths,
              onAdd: _addPhoto,
              onRemove: (index) => setState(() => _photoPaths.removeAt(index)),
            ),
            const SizedBox(height: AmansiSpacing.m),
            AmansiButton(label: l10n.reviewSubmit, pill: true, onPressed: _rating == 0 ? null : _submit),
          ],
        ),
      ),
    );
  }
}
