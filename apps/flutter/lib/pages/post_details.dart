import '../services/privacy_service.dart';
import 'privacy_account.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:saathi/services/community_service.dart';
import 'package:saathi/themes/app_theme.dart';

class PostDetailsPage extends StatefulWidget {
  final Map<String, dynamic> post;

  PostDetailsPage({required this.post});

  @override
  _PostDetailsPageState createState() => _PostDetailsPageState();
}

class _PostDetailsPageState extends State<PostDetailsPage> {
  final TextEditingController _commentController = TextEditingController();
  bool _isPosting = false;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _addComment() async {
    if (_isPosting) return;
    if (!await reviewDataConsent(context, ai: false) || !mounted) return;
    final comment = _commentController.text.trim();
    final user = FirebaseAuth.instance.currentUser;
    final postId = (widget.post['_id'] ?? widget.post['id'])?.toString();
    if (comment.isEmpty || user == null) return;
    if (postId == null || postId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Please refresh the feed before commenting.')));
      return;
    }
    setState(() => _isPosting = true);
    try {
      await CommunityService().addComment(user.uid, comment, postId: postId);
      if (!mounted || FirebaseAuth.instance.currentUser?.uid != user.uid)
        return;
      _commentController.clear();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Comment submitted for moderator approval.')));
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Could not save your comment. Please try again.')));
    } finally {
      if (mounted) setState(() => _isPosting = false);
    }
  }

  void _showReportModal(BuildContext context) {
    String selectedReason = 'Spam';
    bool isReporting = false;
    final List<String> reasons = [
      'Spam',
      'Harassment',
      'Inappropriate content',
      'Other'
    ];

    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppTheme.radiusXl)),
      ),
      backgroundColor: AppTheme.surface,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return Padding(
              padding: const EdgeInsets.all(AppTheme.spaceLg),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Report Post',
                    style: AppTheme.heading1,
                  ),
                  SizedBox(height: AppTheme.spaceMd),
                  Text('Why are you reporting this post?',
                      style: AppTheme.body),
                  SizedBox(height: AppTheme.spaceMd),
                  DropdownButtonFormField<String>(
                    value: selectedReason,
                    items: reasons.map((String reason) {
                      return DropdownMenuItem<String>(
                        value: reason,
                        child: Text(reason, style: AppTheme.body),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setModalState(() {
                          selectedReason = newValue;
                        });
                      }
                    },
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AppTheme.background,
                      border: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusCard),
                        borderSide:
                            BorderSide(color: AppTheme.primaryPale, width: 1.0),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius:
                            BorderRadius.circular(AppTheme.radiusCard),
                        borderSide:
                            BorderSide(color: AppTheme.primaryPale, width: 1.0),
                      ),
                      contentPadding: EdgeInsets.symmetric(
                          horizontal: AppTheme.spaceLg,
                          vertical: AppTheme.spaceMd),
                    ),
                  ),
                  SizedBox(height: AppTheme.spaceXl),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isReporting
                          ? null
                          : () async {
                              final postId =
                                  (widget.post['_id'] ?? widget.post['id'])
                                      ?.toString();
                              if (postId == null || postId.isEmpty) {
                                ScaffoldMessenger.of(this.context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'Please refresh the feed before reporting this post.')));
                                return;
                              }
                              setModalState(() => isReporting = true);
                              try {
                                await CommunityService().reportPost(
                                    postId,
                                    selectedReason,
                                    widget.post['message']?.toString() ?? '');
                                if (!mounted || !context.mounted) return;
                                Navigator.pop(context);
                                ScaffoldMessenger.of(this.context).showSnackBar(
                                    const SnackBar(
                                        content:
                                            Text('Post reported. Thank you.')));
                              } catch (e) {
                                if (mounted)
                                  ScaffoldMessenger.of(this.context)
                                      .showSnackBar(const SnackBar(
                                          content: Text(
                                              'Could not submit your report. Please try again.')));
                              } finally {
                                if (context.mounted)
                                  setModalState(() => isReporting = false);
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.error,
                        foregroundColor: AppTheme.textOnPrimary,
                        padding:
                            EdgeInsets.symmetric(vertical: AppTheme.spaceMd),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusCard),
                        ),
                      ),
                      child: Text('Submit Report', style: AppTheme.button),
                    ),
                  ),
                  SizedBox(height: AppTheme.spaceMd),
                ],
              ),
            );
          },
        );
      },
    );
  }

  String _formatTimestamp(int timestamp) {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return DateFormat('dd/MM/yyyy HH:mm').format(dateTime);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Post Details',
            style: AppTheme.heading2.copyWith(color: AppTheme.primaryDark)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: AppTheme.primaryDark),
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            color: AppTheme.surface,
            border: Border(
              bottom: BorderSide(color: AppTheme.primaryLight, width: 1.0),
            ),
          ),
        ),
        actions: [
          PopupMenuButton<String>(
              tooltip: 'User safety options',
              onSelected: (action) async {
                final author = widget.post['userId']?.toString();
                if (author == null || author.isEmpty) return;
                try {
                  if (action == 'block') {
                    await PrivacyService().block(author);
                  } else {
                    await PrivacyService()
                        .report('user', author, 'User report');
                  }
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text(action == 'block'
                          ? 'User blocked.'
                          : 'User report submitted.')));
                  if (action == 'block') Navigator.pop(context);
                } catch (_) {
                  if (mounted)
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                        content:
                            Text('Could not save that action. Please retry.')));
                }
              },
              itemBuilder: (_) => [
                    if (widget.post['userId'] !=
                        FirebaseAuth.instance.currentUser?.uid)
                      const PopupMenuItem(
                          value: 'block', child: Text('Block user')),
                    const PopupMenuItem(
                        value: 'report', child: Text('Report user')),
                  ]),
          IconButton(
            icon: Icon(Icons.report_problem_outlined, color: AppTheme.error),
            onPressed: () {
              _showReportModal(context);
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: AppTheme.surface.withOpacity(0.9),
                border: Border(
                  bottom: BorderSide(
                    color: AppTheme.primaryPale,
                    width: 1.0,
                  ),
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryDark.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.spaceLg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      "Anonymous User",
                      style: AppTheme.heading2,
                    ),
                    SizedBox(height: AppTheme.spaceXs),
                    Text(
                      '${_formatTimestamp(widget.post['timestamp'])}',
                      style: AppTheme.bodySmall
                          .copyWith(color: AppTheme.textSecondary),
                    ),
                    const SizedBox(height: AppTheme.spaceMd),
                    Text(
                      widget.post['message'] ?? 'No Content',
                      style: AppTheme.body,
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppTheme.spaceLg),
              child: Text(
                'Comments',
                style: AppTheme.heading2.copyWith(color: AppTheme.primaryDark),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppTheme.spaceLg),
                itemCount: (widget.post['comments'] as List?)?.length ?? 0,
                itemBuilder: (context, index) {
                  final comment = widget.post['comments'][index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: AppTheme.spaceSm),
                    decoration: AppTheme.cardDecoration,
                    child: Padding(
                      padding: const EdgeInsets.all(AppTheme.spaceMd),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            child: Text("A",
                                style: TextStyle(
                                    color: AppTheme.primaryDark,
                                    fontWeight: FontWeight.bold)),
                            backgroundColor: AppTheme.primaryLight,
                          ),
                          SizedBox(width: AppTheme.spaceMd),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("Anonymous User",
                                    style: AppTheme.heading3),
                                SizedBox(height: AppTheme.spaceXs),
                                Text(
                                  _formatTimestamp(comment['timestamp']),
                                  style: AppTheme.bodySmall
                                      .copyWith(color: AppTheme.textSecondary),
                                ),
                                SizedBox(height: AppTheme.spaceSm),
                                Text(comment['comment'], style: AppTheme.body),
                                if (comment['id'] != null)
                                  TextButton(
                                      onPressed: () async {
                                        try {
                                          await PrivacyService().report(
                                              'comment',
                                              comment['id'].toString(),
                                              'Inappropriate comment');
                                          if (mounted)
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(const SnackBar(
                                                    content: Text(
                                                        'Comment report submitted.')));
                                        } catch (_) {
                                          if (mounted)
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(const SnackBar(
                                                    content: Text(
                                                        'Report could not be submitted.')));
                                        }
                                      },
                                      child: const Text('Report comment')),
                                if (comment['userId'] != null &&
                                    comment['userId'] !=
                                        FirebaseAuth.instance.currentUser?.uid)
                                  PopupMenuButton<String>(
                                      tooltip: 'Comment author safety options',
                                      onSelected: (action) async {
                                        final author =
                                            comment['userId'].toString();
                                        try {
                                          if (action == 'block') {
                                            await PrivacyService()
                                                .block(author);
                                          } else {
                                            await PrivacyService().report(
                                                'user',
                                                author,
                                                'Comment author report');
                                          }
                                          if (!mounted) return;
                                          if (action == 'block')
                                            setState(() => (widget
                                                    .post['comments'] as List)
                                                .removeWhere((c) =>
                                                    c['userId'] == author));
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(SnackBar(
                                                  content: Text(action ==
                                                          'block'
                                                      ? 'User blocked.'
                                                      : 'User report submitted.')));
                                        } catch (_) {
                                          if (mounted)
                                            ScaffoldMessenger.of(context)
                                                .showSnackBar(const SnackBar(
                                                    content: Text(
                                                        'Could not save this action. Please retry.')));
                                        }
                                      },
                                      itemBuilder: (_) => const [
                                            PopupMenuItem(
                                                value: 'block',
                                                child: Text(
                                                    'Block comment author')),
                                            PopupMenuItem(
                                                value: 'report',
                                                child: Text(
                                                    'Report comment author'))
                                          ]),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.all(AppTheme.spaceMd),
              decoration: BoxDecoration(
                color: AppTheme.surface.withOpacity(0.9),
                border: Border(
                  top: BorderSide(color: AppTheme.primaryLight, width: 1.0),
                ),
              ),
              child: SafeArea(
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _commentController,
                        style: AppTheme.body,
                        decoration: InputDecoration(
                          hintText: 'Write a comment...',
                          hintStyle: AppTheme.body
                              .copyWith(color: AppTheme.textSecondary),
                          filled: true,
                          fillColor: AppTheme.background,
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusPill),
                            borderSide: BorderSide.none,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusPill),
                            borderSide: BorderSide(
                                color: AppTheme.primaryPale, width: 1.0),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppTheme.radiusPill),
                            borderSide:
                                BorderSide(color: AppTheme.primary, width: 2.0),
                          ),
                          contentPadding: EdgeInsets.symmetric(
                              horizontal: AppTheme.spaceLg, vertical: 12),
                        ),
                      ),
                    ),
                    SizedBox(width: AppTheme.spaceSm),
                    ElevatedButton(
                      onPressed: _isPosting ? null : _addComment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryDark,
                        foregroundColor: AppTheme.textOnPrimary,
                        padding: EdgeInsets.symmetric(
                            horizontal: AppTheme.spaceLg, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(AppTheme.radiusPill),
                        ),
                      ),
                      child: Text('Post', style: AppTheme.button),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class Comment {
  final String commenter;
  final String content;

  Comment({required this.commenter, required this.content});
}
