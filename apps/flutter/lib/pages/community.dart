import 'privacy_account.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:saathi/pages/dashboard.dart';
import 'package:saathi/pages/post_details.dart';
import 'package:saathi/services/community_service.dart';
import 'package:saathi/themes/app_theme.dart';
import 'package:saathi/widgets/sleeping_panda_widget.dart';
import 'package:intl/intl.dart';

class CommunityPage extends StatefulWidget {
  const CommunityPage({super.key});
  static String id = 'community_screen';

  @override
  _CommunityPageState createState() => _CommunityPageState();
}

class _CommunityPageState extends State<CommunityPage> {
  final TextEditingController _controller = TextEditingController();
  List<dynamic> _posts = [];
  bool _isPosting = false;
  bool _consentReviewed = false;
  bool _isLoading = false;
  bool _isPandaSleeping = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (await reviewDataConsent(context, ai: false) && mounted) {
        setState(() => _consentReviewed = true);
        await _fetchCommunityMessages();
      }
    });
  }

  Future<void> _fetchCommunityMessages() async {
    setState(() {
      _isLoading = true;
      _isPandaSleeping = false;
    });
    try {
      final communityService = CommunityService();
      final messages = await communityService.getCommunityMessages();
      if (!mounted) return;
      setState(() {
        _posts = messages;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _isPandaSleeping = true;
      });
    }
  }

  String _formatTimestamp(int timestamp) {
    final dateTime = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return DateFormat('yyyy/MM/dd HH:mm').format(dateTime);
  }

  Future<void> _addPost() async {
    if (_isPosting) return;
    if (!await reviewDataConsent(context, ai: false) || !mounted) return;
    final message = _controller.text.trim();
    final user = FirebaseAuth.instance.currentUser;
    if (message.isEmpty || user == null) return;
    setState(() => _isPosting = true);
    try {
      await CommunityService().createCommunityMessage(user.uid, message);
      if (!mounted || FirebaseAuth.instance.currentUser?.uid != user.uid)
        return;
      _controller.clear();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Post submitted for moderator approval.')));
      // Fetch server-issued IDs rather than fabricate a local post identifier.
      await _fetchCommunityMessages();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Could not publish your post. Please try again.'),
        ));
      }
    } finally {
      if (mounted) setState(() => _isPosting = false);
    }
  }

  Future<bool> _onWillPop(BuildContext context) async {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const DashboardPage(),
      ),
    );
    return false;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () => _onWillPop(context),
      child: Scaffold(
        appBar: AppTheme.standardAppBar('Community'),
        body: Container(
          decoration: const BoxDecoration(
            gradient: AppTheme.backgroundGradient,
          ),
          child: SafeArea(
            child: Column(
              children: <Widget>[
                Expanded(
                  child: !_consentReviewed
                      ? Center(
                          child: TextButton(
                              onPressed: () async {
                                if (await reviewDataConsent(context,
                                        ai: false) &&
                                    mounted) {
                                  setState(() => _consentReviewed = true);
                                  await _fetchCommunityMessages();
                                }
                              },
                              child: const Text(
                                  'Review community terms to continue')))
                      : _isLoading
                          ? const Center(
                              child: CircularProgressIndicator(
                                  color: AppTheme.primary),
                            )
                          : _isPandaSleeping
                              ? SleepingPandaWidget(
                                  title: "Community is Sleeping...",
                                  message:
                                      "Community could not be loaded. Check your connection and privacy choices, then try again.",
                                  onRetry: () async {
                                    if (await reviewDataConsent(context,
                                            ai: false) &&
                                        mounted)
                                      await _fetchCommunityMessages();
                                  },
                                  retryButtonText: "Check Again",
                                  showUpdateNotice: true,
                                )
                              : _posts.isEmpty
                                  ? Center(
                                      child: Text(
                                        'No approved posts yet. New contributions are reviewed before publication.',
                                        style: AppTheme.body.copyWith(
                                            color: AppTheme.textSecondary),
                                      ),
                                    )
                                  : ListView.builder(
                                      itemCount: _posts.length,
                                      itemBuilder: (context, index) {
                                        final post = _posts[index];
                                        return Container(
                                          margin: const EdgeInsets.symmetric(
                                              vertical: AppTheme.spaceSm,
                                              horizontal: AppTheme.spaceLg),
                                          decoration: AppTheme.cardDecoration,
                                          child: Padding(
                                            padding: const EdgeInsets.all(
                                                AppTheme.spaceMd),
                                            child: ListTile(
                                              title: Text('Anonymous User',
                                                  style: AppTheme.heading2),
                                              subtitle: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  const SizedBox(
                                                      height: AppTheme.spaceXs),
                                                  Text(
                                                    _formatTimestamp(
                                                        post['timestamp']),
                                                    style: AppTheme.bodySmall
                                                        .copyWith(
                                                            color: AppTheme
                                                                .textSecondary),
                                                  ),
                                                  const SizedBox(
                                                      height: AppTheme.spaceSm),
                                                  Text(
                                                    post['message'],
                                                    style: AppTheme.body,
                                                  ),
                                                ],
                                              ),
                                              onTap: () async {
                                                await Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        PostDetailsPage(
                                                            post: post),
                                                  ),
                                                );
                                                if (mounted)
                                                  await _fetchCommunityMessages();
                                              },
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                ),
                Container(
                  padding: const EdgeInsets.all(AppTheme.spaceMd),
                  decoration: BoxDecoration(
                    color: AppTheme.surface.withOpacity(0.8),
                    border: Border(
                      top: BorderSide(color: AppTheme.primaryLight, width: 1.0),
                    ),
                  ),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          controller: _controller,
                          style: AppTheme.body,
                          decoration: InputDecoration(
                            hintText: 'Write a post...',
                            hintStyle: AppTheme.body
                                .copyWith(color: AppTheme.textSecondary),
                            contentPadding: const EdgeInsets.symmetric(
                                vertical: 12.0, horizontal: AppTheme.spaceLg),
                            filled: true,
                            fillColor: AppTheme.surface,
                            border: const OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                  Radius.circular(AppTheme.radiusPill)),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: const OutlineInputBorder(
                              borderSide: BorderSide(
                                  color: AppTheme.primaryPale, width: 1.0),
                              borderRadius: BorderRadius.all(
                                  Radius.circular(AppTheme.radiusPill)),
                            ),
                            focusedBorder: const OutlineInputBorder(
                              borderSide: BorderSide(
                                  color: AppTheme.primary, width: 2.0),
                              borderRadius: BorderRadius.all(
                                  Radius.circular(AppTheme.radiusPill)),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: AppTheme.spaceSm),
                      Container(
                        decoration: const BoxDecoration(
                          color: AppTheme.primary,
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          icon: const Icon(Icons.send,
                              color: AppTheme.textOnPrimary),
                          onPressed: _isPosting ? null : _addPost,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
