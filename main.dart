import 'package:flutter/material.dart';

void main() {
  runApp(const LinkyApp());
}

// ============================================================================
// LINKY — TO'LIQ, XATOSIZ YIG'ILADIGAN KOD (lib/main.dart)
// ============================================================================

class LinkyApp extends StatelessWidget {
  const LinkyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Linky',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
      ),
      home: const LinkyAuthGate(),
    );
  }
}

class UserProfile {
  final String id;
  String name;
  String username;
  String phone;
  String bio;
  String? avatarLabel;
  int followersCount;
  int followingCount;
  bool isFollowedByMe;

  UserProfile({
    required this.id,
    required this.name,
    required this.username,
    required this.phone,
    this.bio = '',
    this.avatarLabel,
    this.followersCount = 0,
    this.followingCount = 0,
    this.isFollowedByMe = false,
  });
}

enum MediaKind { image, video }

class PostItem {
  final String id;
  final String authorId;
  String authorName;
  String authorHandle;
  String? authorAvatar;
  final String caption;
  final MediaKind mediaKind;
  final String mediaLabel;
  final DateTime createdAt;
  int likes;
  bool likedByMe;
  bool savedToGallery;

  PostItem({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.authorHandle,
    this.authorAvatar,
    required this.caption,
    required this.mediaKind,
    required this.mediaLabel,
    required this.createdAt,
    this.likes = 0,
    this.likedByMe = false,
    this.savedToGallery = false,
  });
}

class StoryItem {
  final String id;
  final String userId;
  String userName;
  String? userAvatar;
  final MediaKind mediaKind;
  final String mediaText;
  final DateTime expiresAt;
  final List<String> viewers;
  int likes;
  bool likedByMe;

  StoryItem({
    required this.id,
    required this.userId,
    required this.userName,
    this.userAvatar,
    required this.mediaKind,
    required this.mediaText,
    required this.expiresAt,
    List<String>? viewers,
    this.likes = 0,
    this.likedByMe = false,
  }) : viewers = viewers ?? [];
}

class ChatMessageItem {
  final String id;
  final String senderId;
  final String text;
  final DateTime sentAt;
  final PostItem? sharedPost;

  ChatMessageItem({
    required this.id,
    required this.senderId,
    required this.text,
    required this.sentAt,
    this.sharedPost,
  });
}

class ChatThreadItem {
  final String peerId;
  final String peerName;
  final String peerUsername;
  final List<ChatMessageItem> messages;

  ChatThreadItem({
    required this.peerId,
    required this.peerName,
    required this.peerUsername,
    List<ChatMessageItem>? messages,
  }) : messages = messages ?? [];
}

enum NoticeKind { follow, like, message, download }

class NotificationItem {
  final String id;
  final NoticeKind kind;
  final String title;
  final String subtitle;
  final DateTime createdAt;
  bool isRead;

  NotificationItem({
    required this.id,
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.createdAt,
    this.isRead = false,
  });
}

class LinkyStore extends ChangeNotifier {
  UserProfile? currentUser;

  final List<UserProfile> discoveryUsers = [
    UserProfile(
      id: 'u_aziza',
      name: 'Aziza Karimova',
      username: '@aziza_k',
      phone: '+998901112233',
      bio: 'Sayohat, Reels va foto-bloger',
      followersCount: 12,
      followingCount: 5,
    ),
    UserProfile(
      id: 'u_jasur',
      name: 'Jasur Aliyev',
      username: '@jasur_dev',
      phone: '+998904445566',
      bio: 'Reels videolar va ilovalar',
      followersCount: 8,
      followingCount: 9,
    ),
    UserProfile(
      id: 'u_malika',
      name: 'Malika Rustamova',
      username: '@malika_art',
      phone: '+998907778899',
      bio: 'Dizayn va qisqa videolar',
      followersCount: 19,
      followingCount: 11,
    ),
  ];

  final List<PostItem> posts = [];
  final List<StoryItem> stories = [];
  final List<ChatThreadItem> chats = [];
  final List<NotificationItem> notifications = [];
  final Set<String> blockedUserIds = {};

  String? pendingPhone;
  String sentOtpCode = '123456';

  int get unreadNotificationsCount =>
      notifications.where((n) => !n.isRead).length;

  void pushNotification({
    required NoticeKind kind,
    required String title,
    required String subtitle,
  }) {
    notifications.insert(
      0,
      NotificationItem(
        id: 'notif_${DateTime.now().microsecondsSinceEpoch}',
        kind: kind,
        title: title,
        subtitle: subtitle,
        createdAt: DateTime.now(),
      ),
    );
  }

  void markAllNotificationsRead() {
    for (final n in notifications) {
      n.isRead = true;
    }
    notifyListeners();
  }

  Future<String> sendSmsCode(String phone) async {
    final cleaned = phone.trim();
    if (cleaned.length < 9) {
      throw Exception('Telefon raqamni to\'liq kiriting');
    }
    await Future.delayed(const Duration(milliseconds: 350));
    pendingPhone = cleaned;
    sentOtpCode = '123456';
    notifyListeners();
    return sentOtpCode;
  }

  Future<void> verifySmsAndSignIn(String smsCode, {String? initialName}) async {
    if (pendingPhone == null) {
      throw Exception('Avval telefon raqam kiriting');
    }
    if (smsCode.trim() != sentOtpCode) {
      throw Exception('SMS kod noto\'g\'ri. Sinov kodi: $sentOtpCode');
    }

    await Future.delayed(const Duration(milliseconds: 300));

    final phone = pendingPhone!;
    final digits = phone.replaceAll(RegExp(r'[^0-9]'), '');
    final suffix = digits.length >= 4 ? digits.substring(digits.length - 4) : digits;

    currentUser = UserProfile(
      id: 'user_$suffix',
      name: (initialName != null && initialName.trim().isNotEmpty)
          ? initialName.trim()
          : 'Foydalanuvchi $suffix',
      username: '@linky_$suffix',
      phone: phone,
      bio: 'Salom! Men Linky\'daman.',
      avatarLabel: null,
      followersCount: 0,
      followingCount: 0,
      isFollowedByMe: false,
    );

    if (posts.isEmpty) {
      posts.addAll([
        PostItem(
          id: 'p_reel_1',
          authorId: 'u_jasur',
          authorName: 'Jasur Aliyev',
          authorHandle: '@jasur_dev',
          caption: 'Yangi Reels: Samarqand kechasi va qisqa kadrlar!',
          mediaKind: MediaKind.video,
          mediaLabel: 'samarqand_reel.mp4 - 85 MB',
          createdAt: DateTime.now().subtract(const Duration(hours: 1)),
          likes: 14,
        ),
        PostItem(
          id: 'p_img_1',
          authorId: 'u_aziza',
          authorName: 'Aziza Karimova',
          authorHandle: '@aziza_k',
          caption: 'Bugungi tonggi sayr va yangi suratlar!',
          mediaKind: MediaKind.image,
          mediaLabel: 'morning_walk.jpg - 2.4 MB',
          createdAt: DateTime.now().subtract(const Duration(hours: 3)),
          likes: 9,
        ),
        PostItem(
          id: 'p_reel_2',
          authorId: 'u_malika',
          authorName: 'Malika Rustamova',
          authorHandle: '@malika_art',
          caption: 'Reels video: Ijodiy jarayondan qisqa lavha',
          mediaKind: MediaKind.video,
          mediaLabel: 'creative_reel.mp4 - 160 MB',
          createdAt: DateTime.now().subtract(const Duration(hours: 5)),
          likes: 21,
        ),
      ]);
    }

    if (stories.isEmpty) {
      stories.addAll([
        StoryItem(
          id: 's_init_1',
          userId: 'u_aziza',
          userName: 'Aziza Karimova',
          mediaKind: MediaKind.image,
          mediaText: 'Bugungi istoriya: Yangi loyiha ustida ishlayapmiz',
          expiresAt: DateTime.now().add(const Duration(hours: 24)),
          likes: 3,
        ),
        StoryItem(
          id: 's_init_2',
          userId: 'u_jasur',
          userName: 'Jasur Aliyev',
          mediaKind: MediaKind.video,
          mediaText: 'Istoriya video: Kechki sayr va musiqa',
          expiresAt: DateTime.now().add(const Duration(hours: 24)),
          likes: 5,
        ),
      ]);
    }

    if (chats.isEmpty) {
      chats.add(
        ChatThreadItem(
          peerId: 'u_aziza',
          peerName: 'Aziza Karimova',
          peerUsername: '@aziza_k',
          messages: [
            ChatMessageItem(
              id: 'm1',
              senderId: 'u_aziza',
              text: 'Salom! Reels yoki rasmlarni shu chatga yuborishingiz mumkin.',
              sentAt: DateTime.now().subtract(const Duration(minutes: 10)),
            ),
          ],
        ),
      );
    }

    if (notifications.isEmpty) {
      notifications.addAll([
        NotificationItem(
          id: 'n_demo_1',
          kind: NoticeKind.follow,
          title: 'Sizga Aziza Karimova obuna bo\'ldi',
          subtitle: '@aziza_k sizning sahifangizni kuzatishni boshladi',
          createdAt: DateTime.now().subtract(const Duration(minutes: 25)),
        ),
        NotificationItem(
          id: 'n_demo_2',
          kind: NoticeKind.like,
          title: 'Jasur Aliyev Reels/videongizga layk bosdi',
          subtitle: '@jasur_dev sizning postingizni yoqtirdi',
          createdAt: DateTime.now().subtract(const Duration(minutes: 12)),
        ),
      ]);
    }

    notifyListeners();
  }

  void updateProfile({
    required String name,
    required String username,
    required String bio,
    String? avatarLabel,
  }) {
    final u = currentUser;
    if (u == null) return;

    final cleanName = name.trim();
    if (cleanName.isNotEmpty) {
      u.name = cleanName;
    }

    var rawHandle = username.trim().replaceAll(' ', '');
    if (rawHandle.startsWith('@')) {
      rawHandle = rawHandle.substring(1);
    }
    if (rawHandle.isNotEmpty) {
      u.username = '@$rawHandle';
    }

    u.bio = bio.trim();
    if (avatarLabel != null) {
      u.avatarLabel = avatarLabel;
    }

    for (final p in posts) {
      if (p.authorId == u.id) {
        p.authorName = u.name;
        p.authorHandle = u.username;
        p.authorAvatar = u.avatarLabel;
      }
    }

    for (final s in stories) {
      if (s.userId == u.id) {
        s.userName = u.name;
        s.userAvatar = u.avatarLabel;
      }
    }

    notifyListeners();
  }

  void toggleFollow(UserProfile target) {
    final u = currentUser;
    if (u == null) return;

    if (target.isFollowedByMe) {
      target.isFollowedByMe = false;
      target.followersCount = (target.followersCount - 1).clamp(0, 999999999);
      u.followingCount = (u.followingCount - 1).clamp(0, 999999999);
    } else {
      target.isFollowedByMe = true;
      target.followersCount += 1;
      u.followingCount += 1;

      pushNotification(
        kind: NoticeKind.follow,
        title: 'Siz ${target.name} ga obuna bo\'ldingiz',
        subtitle: 'Obuna bo\'lganda: "Sizga ${target.name} obuna bo\'ldi"',
      );
    }
    notifyListeners();
  }

  ChatThreadItem openOrCreateChat(UserProfile peer) {
    final existing = chats.where((c) => c.peerId == peer.id).toList();
    if (existing.isNotEmpty) {
      return existing.first;
    }
    final created = ChatThreadItem(
      peerId: peer.id,
      peerName: peer.name,
      peerUsername: peer.username,
    );
    chats.insert(0, created);
    notifyListeners();
    return created;
  }

  void sendMessage(ChatThreadItem thread, String text, {PostItem? sharedPost}) {
    final u = currentUser;
    if (u == null) return;
    if (blockedUserIds.contains(thread.peerId)) return;

    final clean = text.trim();
    if (clean.isEmpty && sharedPost == null) return;

    final finalText = clean.isNotEmpty
        ? clean
        : (sharedPost!.mediaKind == MediaKind.video
            ? 'Reels yuborildi: ${sharedPost.caption}'
            : 'Post yuborildi: ${sharedPost.caption}');

    thread.messages.add(
      ChatMessageItem(
        id: 'msg_${DateTime.now().microsecondsSinceEpoch}',
        senderId: u.id,
        text: finalText,
        sentAt: DateTime.now(),
        sharedPost: sharedPost,
      ),
    );

    pushNotification(
      kind: NoticeKind.message,
      title: 'Sizga ${thread.peerName} chatida xabar yuborildi',
      subtitle: finalText,
    );

    notifyListeners();
  }

  void sharePostToPeer(UserProfile peer, PostItem post) {
    final thread = openOrCreateChat(peer);
    if (blockedUserIds.contains(peer.id)) return;
    sendMessage(thread, '', sharedPost: post);
  }

  void deleteChat(String peerId) {
    chats.removeWhere((c) => c.peerId == peerId);
    notifyListeners();
  }

  bool isBlocked(String userId) => blockedUserIds.contains(userId);

  void toggleBlockUser(String userId) {
    if (blockedUserIds.contains(userId)) {
      blockedUserIds.remove(userId);
    } else {
      blockedUserIds.add(userId);
    }
    notifyListeners();
  }

  Future<void> addPost({
    required String caption,
    required MediaKind mediaKind,
    required String mediaLabel,
    required void Function(double progress) onProgress,
  }) async {
    final u = currentUser;
    if (u == null) return;

    for (int step = 1; step <= 5; step++) {
      await Future.delayed(const Duration(milliseconds: 140));
      onProgress(step / 5);
    }

    posts.insert(
      0,
      PostItem(
        id: 'post_${DateTime.now().millisecondsSinceEpoch}',
        authorId: u.id,
        authorName: u.name,
        authorHandle: u.username,
        authorAvatar: u.avatarLabel,
        caption: caption.trim().isEmpty
            ? (mediaKind == MediaKind.video ? 'Yangi Reels' : 'Yangi post')
            : caption.trim(),
        mediaKind: mediaKind,
        mediaLabel: mediaLabel,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void deletePost(String postId) {
    posts.removeWhere((p) => p.id == postId);
    notifyListeners();
  }

  void toggleLike(PostItem post) {
    final u = currentUser;
    post.likedByMe = !post.likedByMe;
    post.likes += post.likedByMe ? 1 : -1;

    if (post.likedByMe) {
      final who = u?.name ?? 'Foydalanuvchi';
      final mediaType = post.mediaKind == MediaKind.video ? 'Reels/videoga' : 'rasmga';
      pushNotification(
        kind: NoticeKind.like,
        title: '$who $mediaType layk bosdi',
        subtitle: '${post.authorName}: ${post.caption}',
      );
    }
    notifyListeners();
  }

  void toggleStoryLike(StoryItem story) {
    final u = currentUser;
    story.likedByMe = !story.likedByMe;
    story.likes += story.likedByMe ? 1 : -1;

    if (story.likedByMe) {
      final who = u?.name ?? 'Foydalanuvchi';
      pushNotification(
        kind: NoticeKind.like,
        title: '$who istoriyaga layk bosdi',
        subtitle: '${story.userName}: ${story.mediaText}',
      );
    }
    notifyListeners();
  }

  String downloadPostToGallery(PostItem post) {
    post.savedToGallery = true;
    pushNotification(
      kind: NoticeKind.download,
      title: 'Galereyaga yuklab olindi',
      subtitle: post.mediaLabel,
    );
    notifyListeners();
    return 'Galereyaga saqlandi: ${post.mediaLabel}';
  }

  void addStory({
    required MediaKind mediaKind,
    required String mediaText,
  }) {
    final u = currentUser;
    if (u == null) return;

    stories.insert(
      0,
      StoryItem(
        id: 'story_${DateTime.now().millisecondsSinceEpoch}',
        userId: u.id,
        userName: u.name,
        userAvatar: u.avatarLabel,
        mediaKind: mediaKind,
        mediaText: mediaText.trim().isEmpty ? 'Yangi istoriya' : mediaText.trim(),
        expiresAt: DateTime.now().add(const Duration(hours: 24)),
      ),
    );
    notifyListeners();
  }

  void deleteStory(String storyId) {
    stories.removeWhere((s) => s.id == storyId);
    notifyListeners();
  }

  void markStoryViewed(StoryItem story) {
    final u = currentUser;
    if (u == null) return;
    if (!story.viewers.contains(u.name)) {
      story.viewers.add(u.name);
      notifyListeners();
    }
  }

  void signOut() {
    currentUser = null;
    pendingPhone = null;
    notifyListeners();
  }
}

// --- Kirish va SMS sahifasi ---

class LinkyAuthGate extends StatefulWidget {
  const LinkyAuthGate({super.key});

  @override
  State<LinkyAuthGate> createState() => _LinkyAuthGateState();
}

class _LinkyAuthGateState extends State<LinkyAuthGate> {
  final LinkyStore store = LinkyStore();
  final TextEditingController phoneCtrl = TextEditingController(text: '+998901234567');
  final TextEditingController nameCtrl = TextEditingController();
  final TextEditingController otpCtrl = TextEditingController();

  bool codeSent = false;
  bool loading = false;
  String? errorText;
  String? hintOtp;

  @override
  void dispose() {
    phoneCtrl.dispose();
    nameCtrl.dispose();
    otpCtrl.dispose();
    store.dispose();
    super.dispose();
  }

  Future<void> _handleSendSms() async {
    setState(() {
      loading = true;
      errorText = null;
    });
    try {
      final code = await store.sendSmsCode(phoneCtrl.text);
      setState(() {
        codeSent = true;
        hintOtp = 'Sinov SMS kodi: $code';
      });
    } catch (e) {
      setState(() => errorText = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      setState(() => loading = false);
    }
  }

  Future<void> _handleVerify() async {
    setState(() {
      loading = true;
      errorText = null;
    });
    try {
      await store.verifySmsAndSignIn(otpCtrl.text, initialName: nameCtrl.text);
      if (!mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => LinkyHomeShell(store: store)),
      );
    } catch (e) {
      setState(() => errorText = e.toString().replaceFirst('Exception: ', ''));
    } finally {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Linky - Telefon orqali kirish')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const Text(
              'Akkaunt ochish yoki kirish',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            const Text(
              'Telefon raqamingizni kiriting. Yangi akkaunt 0 obunachi bilan ochiladi.',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: 'Ismingiz (ixtiyoriy)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Telefon raqam (+998...)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            if (codeSent) ...[
              if (hintOtp != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    hintOtp!,
                    style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.w600),
                  ),
                ),
              TextField(
                controller: otpCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'SMS kodni kiriting',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
            ],
            if (errorText != null) ...[
              Text(errorText!, style: const TextStyle(color: Colors.red)),
                            lor: Colors.red)),
              const SizedBox(height: 8),
            ],
            if (!codeSent)
              FilledButton(
                onPressed: loading ? null : _handleSendSms,
                child: Text(loading ? 'SMS yuborilmoqda...' : 'SMS kod yuborish'),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: FilledButton(
                      onPressed: loading ? null : _handleVerify,
                      child: Text(loading ? 'Tekshirilmoqda...' : 'Tasdiqlash va kirish'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: loading ? null : () => setState(() => codeSent = false),
                    child: const Text('Raqamni o\'zgartirish'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

// --- Asosiy sahifa ---

class LinkyHomeShell extends StatefulWidget {
  final LinkyStore store;
  const LinkyHomeShell({super.key, required this.store});

  @override
  State<LinkyHomeShell> createState() => _LinkyHomeShellState();
}

class _LinkyHomeShellState extends State<LinkyHomeShell> {
  int tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final pages = [
          FeedAndStoriesTab(
            store: widget.store,
            onSharePostToChat: (post) => _openShareToChatSheet(context, post),
          ),
          ReelsTab(
            store: widget.store,
            onSharePostToChat: (post) => _openShareToChatSheet(context, post),
          ),
          ChatsListTab(store: widget.store),
          NotificationsTab(store: widget.store),
          ProfileSettingsTab(store: widget.store),
        ];

        final unread = widget.store.unreadNotificationsCount;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Linky'),
            actions: [
              IconButton(
                tooltip: 'Yangi istoriya',
                icon: const Icon(Icons.add_circle_outline),
                onPressed: () => _openAddStoryDialog(context),
              ),
              IconButton(
                tooltip: 'Yangi Reels / post',
                icon: const Icon(Icons.post_add),
                onPressed: () => _openAddPostSheet(context),
              ),
            ],
          ),
          body: pages[tabIndex],
          bottomNavigationBar: NavigationBar(
            selectedIndex: tabIndex,
            onDestinationSelected: (i) => setState(() => tabIndex = i),
            destinations: [
              const NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Lenta'),
              const NavigationDestination(icon: Icon(Icons.movie_outlined), label: 'Reels'),
              const NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Chat'),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: unread > 0,
                  label: Text('$unread'),
                  child: const Icon(Icons.notifications_outlined),
                ),
                label: 'Xabarlar',
              ),
              const NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
            ],
          ),
        );
      },
    );
  }

  void _openShareToChatSheet(BuildContext context, PostItem post) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Chatdagi odamga yuborish: ${post.caption}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...widget.store.discoveryUsers.map((peer) {
              final blocked = widget.store.isBlocked(peer.id);
              return ListTile(
                leading: CircleAvatar(child: Text(peer.name[0].toUpperCase())),
                title: Text(peer.name),
                subtitle: Text(blocked ? 'Bloklangan' : peer.username),
                trailing: FilledButton.tonal(
                  onPressed: blocked
                      ? null
                      : () {
                          widget.store.sharePostToPeer(peer, post);
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('${peer.name} chatiga yuborildi')),
                          );
                        },
                  child: const Text('Yuborish'),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  void _openAddStoryDialog(BuildContext context) {
    final textCtrl = TextEditingController();
    MediaKind kind = MediaKind.image;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Yangi istoriya (24 soat)'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SegmentedButton<MediaKind>(
                segments: const [
                  ButtonSegment(value: MediaKind.image, label: Text('Rasm')),
                  ButtonSegment(value: MediaKind.video, label: Text('Video')),
                ],
                selected: {kind},
                onSelectionChanged: (s) => setLocal(() => kind = s.first),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: textCtrl,
                decoration: const InputDecoration(
                  labelText: 'Istoriya matni / tavsifi',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Bekor')),
            FilledButton(
              onPressed: () {
                widget.store.addStory(mediaKind: kind, mediaText: textCtrl.text);
                Navigator.pop(ctx);
              },
              child: const Text('Joylashtirish'),
            ),
          ],
        ),
      ),
    );
  }

  void _openAddPostSheet(BuildContext context) {
    final captionCtrl = TextEditingController();
    final fileNameCtrl = TextEditingController(text: 'new_reel.mp4');
    final sizeMbCtrl = TextEditingController(text: '120');
    MediaKind kind = MediaKind.video;
    double progress = 0;
    bool uploading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Yangi Reels yoki Rasm post',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              SegmentedButton<MediaKind>(
                segments: const [
                  ButtonSegment(value: MediaKind.image, label: Text('Rasm post')),
                  ButtonSegment(value: MediaKind.video, label: Text('Reels / Video')),
                ],
                selected: {kind},
                onSelectionChanged: (s) {
                  setLocal(() {
                    kind = s.first;
                    fileNameCtrl.text =
                        kind == MediaKind.video ? 'new_reel.mp4' : 'photo_post.jpg';
                  });
                },
              ),
              const SizedBox(height: 10),
              TextField(
                controller: fileNameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Fayl nomi',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: sizeMbCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Hajmi (MB - cheklov yo\'q)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: captionCtrl,
                decoration: const InputDecoration(
                  labelText: 'Izoh',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              if (uploading) ...[
                LinearProgressIndicator(value: progress),
                const SizedBox(height: 6),
                Text('Yuklanmoqda: ${(progress * 100).round()}%'),
                const SizedBox(height: 10),
              ],
              FilledButton(
                onPressed: uploading
                    ? null
                    : () async {
                        setLocal(() => uploading = true);
                        final mb = sizeMbCtrl.text.trim().isEmpty ? '?' : sizeMbCtrl.text.trim();
                        await widget.store.addPost(
                          caption: captionCtrl.text,
                          mediaKind: kind,
                          mediaLabel: '${fileNameCtrl.text.trim()} - $mb MB',
                          onProgress: (p) => setLocal(() => progress = p),
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                child: Text(uploading ? 'Yuklanmoqda...' : 'Joylashtirish'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Istoriyalar (layk va o'chirish bilan) va Postlar lentasi ---

class FeedAndStoriesTab extends StatelessWidget {
  final LinkyStore store;
  final void Function(PostItem post) onSharePostToChat;
  const FeedAndStoriesTab({
    super.key,
    required this.store,
    required this.onSharePostToChat,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final activeStories = store.stories.where((s) => s.expiresAt.isAfter(now)).toList();
    final myId = store.currentUser?.id;

    return ListView(
      children: [
        SizedBox(
          height: 112,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: activeStories.length,
            itemBuilder: (context, index) {
              final st = activeStories[index];
              final isMine = myId != null && st.userId == myId;

              return GestureDetector(
                onTap: () {
                  store.markStoryViewed(st);
                  showDialog(
                    context: context,
                    builder: (_) => StatefulBuilder(
                      builder: (dCtx, setLocal) => AlertDialog(
                        title: Text('${st.userName} - Istoriya'),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Turi: ${st.mediaKind == MediaKind.video ? "Video" : "Rasm"}'),
                            const SizedBox(height: 8),
                            Text(st.mediaText),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                IconButton(
                                  icon: Icon(
                                    st.likedByMe ? Icons.favorite : Icons.favorite_border,
                                    color: st.likedByMe ? Colors.red : null,
                                  ),
                                  onPressed: () {
                                    store.toggleStoryLike(st);
                                    setLocal(() {});
                                  },
                                ),
                                Text('Layk: ${st.likes}'),
                              ],
                            ),
                            Text(
                              'Ko\'rganlar (${st.viewers.length}): ${st.viewers.join(", ")}',
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                        actions: [
                          if (isMine)
                            TextButton(
                              onPressed: () {
                                store.deleteStory(st.id);
                                Navigator.pop(dCtx);
                              },
                              child: const Text('O\'chirish', style: TextStyle(color: Colors.red)),
                            ),
                          TextButton(
                            onPressed: () => Navigator.pop(dCtx),
                            child: const Text('Yopish'),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                child: Container(
                  width: 84,
                  margin: const EdgeInsets.only(right: 10),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        child: Icon(
                          st.mediaKind == MediaKind.video ? Icons.play_arrow : Icons.auto_stories,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        st.userName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        const Divider(height: 1),
        ...store.posts.map((post) {
          final isVideo = post.mediaKind == MediaKind.video;
          final isMine = myId != null && post.authorId == myId;

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        child: Text(
                          post.authorName.isNotEmpty ? post.authorName[0].toUpperCase() : 'U',
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              post.authorName,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            Text(
                              post.authorHandle,
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                      Chip(label: Text(isVideo ? 'REELS' : 'RASM')),
                      if (isMine)
                        IconButton(
                          tooltip: 'Postni o\'chirish',
                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                          onPressed: () => store.deletePost(post.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(post.caption),
                  const SizedBox(height: 10),
                  Container(
                    height: 140,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: isVideo ? Colors.black87 : Colors.indigo.shade50,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isVideo ? Icons.movie : Icons.image,
                            size: 36,
                            color: isVideo ? Colors.white : Colors.indigo,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            post.mediaLabel,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: isVideo ? Colors.white : Colors.indigo.shade900,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(
                          post.likedByMe ? Icons.favorite : Icons.favorite_border,
                          color: post.likedByMe ? Colors.red : null,
                        ),
                        onPressed: () => store.toggleLike(post),
                      ),
                      Text('${post.likes}'),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Chatga yuborish',
                        icon: const Icon(Icons.send_outlined),
                        onPressed: () => onSharePostToChat(post),
                      ),
                      IconButton(
                        tooltip: 'Galereyaga yuklab olish',
                        icon: Icon(
                          post.savedToGallery ? Icons.download_done : Icons.download_outlined,
                          color: post.savedToGallery ? Colors.green : null,
                        ),
                        onPressed: () {
                          final msg = store.downloadPostToGallery(post);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(msg)),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

// --- Reels bo'limi ---

class ReelsTab extends StatelessWidget {
  final LinkyStore store;
  final void Function(PostItem post) onSharePostToChat;
  const ReelsTab({
    super.key,
    required this.store,
    required this.onSharePostToChat,
  });

  @override
  Widget build(BuildContext context) {
    final reels = store.posts.where((p) => p.mediaKind == MediaKind.video).toList();
    final myId = store.currentUser?.id;

    if (reels.isEmpty) {
      return const Center(child: Text('Hali Reels videolar yo\'q'));
    }

        .builder(
      padding: const EdgeInsets.all(12),
      itemCount: reels.length,
      itemBuilder: (context, index) {
        final reel = reels[index];
        final isMine = myId != null && reel.authorId == myId;

        return Card(
          margin: const EdgeInsets.only(bottom: 14),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(child: Text(reel.authorName[0].toUpperCase())),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(reel.authorName, style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text(reel.authorHandle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        ],
                      ),
                    ),
                    const Chip(label: Text('REELS')),
                    if (isMine)
                      IconButton(
                        tooltip: 'Reelsni o\'chirish',
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () => store.deletePost(reel.id),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(reel.caption),
                const SizedBox(height: 10),
                Container(
                  height: 210,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.black87,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.play_circle_fill, size: 54, color: Colors.white),
                        const SizedBox(height: 8),
                        Text(
                          reel.mediaLabel,
                          style: const TextStyle(color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    IconButton(
                      icon: Icon(
                        reel.likedByMe ? Icons.favorite : Icons.favorite_border,
                        color: reel.likedByMe ? Colors.red : null,
                      ),
                      onPressed: () => store.toggleLike(reel),
                    ),
                    Text('${reel.likes}'),
                    const SizedBox(width: 12),
                    FilledButton.tonalIcon(
                      onPressed: () => onSharePostToChat(reel),
                      icon: const Icon(Icons.send),
                      label: const Text('Chatga yuborish'),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Galereyaga yuklab olish',
                      icon: Icon(
                        reel.savedToGallery ? Icons.download_done : Icons.download,
                        color: reel.savedToGallery ? Colors.green : null,
                      ),
                      onPressed: () {
                        final msg = store.downloadPostToGallery(reel);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(msg)),
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// --- Chatlar, qidiruv, obuna, o'chirish va bloklash ---

class ChatsListTab extends StatefulWidget {
  final LinkyStore store;
  const ChatsListTab({super.key, required this.store});

  @override
  State<ChatsListTab> createState() => _ChatsListTabState();
}

class _ChatsListTabState extends State<ChatsListTab> {
  final TextEditingController searchCtrl = TextEditingController();
  String query = '';

  @override
  void dispose() {
    searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = query.trim().toLowerCase();
    final filteredUsers = q.isEmpty
        ? widget.store.discoveryUsers
        : widget.store.discoveryUsers.where((u) {
            return u.name.toLowerCase().contains(q) ||
                u.username.toLowerCase().contains(q);
          }).toList();

    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        TextField(
          controller: searchCtrl,
          onChanged: (v) => setState(() => query = v),
          decoration: const InputDecoration(
            hintText: 'Ism yoki @nik bo\'yicha qidirish...',
            prefixIcon: Icon(Icons.search),
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Foydalanuvchilar (obuna va chat)',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...filteredUsers.map((peer) {
          final blocked = widget.store.isBlocked(peer.id);
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(child: Text(peer.name[0].toUpperCase())),
              title: Text(peer.name),
              subtitle: Text('${peer.username} - Obunachilar: ${peer.followersCount}'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Chat ochish',
                    icon: const Icon(Icons.chat_outlined),
                    onPressed: () {
                      final thread = widget.store.openOrCreateChat(peer);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ChatRoomPage(store: widget.store, thread: thread),
                        ),
                      );
                    },
                  ),
                  FilledButton.tonal(
                    onPressed: () => widget.store.toggleFollow(peer),
                    child: Text(peer.isFollowedByMe ? 'Obuna bo\'lingan' : 'Obuna'),
                  ),
                ],
              ),
              tileColor: blocked ? Colors.red.shade50 : null,
            ),
          );
        }),
        const SizedBox(height: 12),
        const Text(
          'Faol chatlar',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (widget.store.chats.isEmpty)
          const Padding(
            padding: EdgeInsets.all(16),
            child: Center(child: Text('Hali ochiq chatlar yo\'q')),
          )
        else
          ...widget.store.chats.map((c) {
            final blocked = widget.store.isBlocked(c.peerId);
            final lastMsg =
                c.messages.isNotEmpty ? c.messages.last.text : 'Hali xabar yozilmagan';
            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(child: Text(c.peerName[0].toUpperCase())),
                title: Row(
                  children: [
                    Expanded(child: Text(c.peerName)),
                    if (blocked)
                      const Chip(label: Text('Bloklangan', style: TextStyle(fontSize: 11))),
                  ],
                ),
                subtitle: Text(
                  blocked ? 'Bu foydalanuvchi bloklangan' : lastMsg,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ChatRoomPage(store: widget.store, thread: c),
                    ),
                  );
                },
                trailing: PopupMenuButton<String>(
                  onSelected: (val) {
                    if (val == 'block') {
                      widget.store.toggleBlockUser(c.peerId);
                    } else if (val == 'delete') {
                      widget.store.deleteChat(c.peerId);
                    }
                  },
                  itemBuilder: (_) => [
                    PopupMenuItem(
                      value: 'block',
                      child: Text(blocked ? 'Blokdan chiqarish' : 'Odamni bloklash'),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Chatni o\'chirish'),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}

// --- Chat oynasi ---

class ChatRoomPage extends StatefulWidget {
  final LinkyStore store;
  final ChatThreadItem thread;

  const ChatRoomPage({super.key, required this.store, required this.thread});

  @override
  State<ChatRoomPage> createState() => _ChatRoomPageState();
}

class _ChatRoomPageState extends State<ChatRoomPage> {
  final TextEditingController msgCtrl = TextEditingController();

  @override
  void dispose() {
    msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final meId = widget.store.currentUser?.id ?? 'me';
        final blocked = widget.store.isBlocked(widget.thread.peerId);

        return Scaffold(
          appBar: AppBar(
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.thread.peerName, style: const TextStyle(fontSize: 16)),
                Text(
                  blocked ? 'Bloklangan' : widget.thread.peerUsername,
                  style: TextStyle(
                    fontSize: 12,
                    color: blocked ? Colors.red : Colors.grey,
                  ),
                ),
              ],
            ),
            actions: [
              PopupMenuButton<String>(
                onSelected: (val) {
                  if (val == 'block') {
                    widget.store.toggleBlockUser(widget.thread.peerId);
                  } else if (val == 'delete') {
                    widget.store.deleteChat(widget.thread.peerId);
                    Navigator.of(context).pop();
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'block',
                    child: Text(blocked ? 'Blokdan chiqarish' : 'Odamni bloklash'),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Text('Chatni o\'chirish'),
                  ),
                ],
              ),
            ],
          ),
          body: Column(
            children: [
              if (blocked)
                Container(
                  width: double.infinity,
                  color: Colors.red.shade50,
                  padding: const EdgeInsets.all(10),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Siz bu odamni bloklagansiz. Xabar yuborib bo\'lmaydi.',
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                      TextButton(
                        onPressed: () => widget.store.toggleBlockUser(widget.thread.peerId),
                        child: const Text('Blokdan chiqarish'),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: widget.thread.messages.length,
                  itemBuilder: (context, index) {
                    final m = widget.thread.messages[index];
                    final isMine = m.senderId == meId;
                    return Align(
                      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isMine ? Colors.indigo : Colors.grey.shade200,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (m.sharedPost != null)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  '[${m.sharedPost!.mediaKind == MediaKind.video ? "REELS" : "POST"}: ${m.sharedPost!.mediaLabel}]',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: isMine ? Colors.amberAccent : Colors.indigo,
                                  ),
                                ),
                              ),
                            Text(
                              m.text,
                              style: TextStyle(color: isMine ? Colors.white : Colors.black87),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: msgCtrl,
                          enabled: !blocked,
                          decoration: InputDecoration(
                            hintText: blocked ? 'Bloklangan' : 'Xabar yozing...',
                            border: const OutlineInputBorder(),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: blocked
                            ? null
                            : () {
                                widget.store.sendMessage(widget.thread, msgCtrl.text);
                                msgCtrl.clear();
                              },
                        icon: const Icon(Icons.send),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// --- Bildirishnomalar bo'limi ---

class NotificationsTab extends StatelessWidget {
  final LinkyStore store;
  const NotificationsTab({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Bildirishnomalar',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
              TextButton(
                onPressed: store.markAllNotificationsRead,
                child: const Text('Barchasini o\'qilgan qilish'),
              ),
            ],
          ),
        ),
        Expanded(
          child: store.notifications.isEmpty
              ? const Center(child: Text('Hali bildirishnomalar yo\'q'))
              : ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: store.notifications.length,
                  itemBuilder: (context, index) {
                    final n = store.notifications[index];
                    IconData ic = Icons.notifications;
                    if (n.kind == NoticeKind.follow) ic = Icons.person_add;
                    if (n.kind == NoticeKind.like) ic = Icons.favorite;
                    if (n.kind == NoticeKind.message) ic = Icons.sms;
                    if (n.kind == NoticeKind.download) ic = Icons.download_done;

                    return Card(
                      color: n.isRead ? null : Colors.indigo.shade50,
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(child: Icon(ic)),
                        title: Text(
                          n.title,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(n.subtitle),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// --- Profil va Profil sozlamalari ---

class ProfileSettingsTab extends StatefulWidget {
  final LinkyStore store;
  const ProfileSettingsTab({super.key, required this.store});

  @override
  State<ProfileSettingsTab> createState() => _ProfileSettingsTabState();
}

class _ProfileSettingsTabState extends State<ProfileSettingsTab> {
  late TextEditingController nameCtrl;
  late TextEditingController handleCtrl;
  late TextEditingController bioCtrl;
  String? selectedAvatar;

  @override
  void initState() {
    super.initState();
    final u = widget.store.currentUser!;
    nameCtrl = TextEditingController(text: u.name);
    handleCtrl = TextEditingController(text: u.username);
    bioCtrl = TextEditingController(text: u.bio);
    selectedAvatar = u.avatarLabel;
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    handleCtrl.dispose();
    bioCtrl.dispose();
    super.dispose();
  }

  void _saveNow() {
    if (nameCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ism bo\'sh bo\'lmasligi kerak')),
      );
      return;
    }
    if (handleCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nik (@username) bo\'sh bo\'lmasligi kerak')),
      );
      return;
    }

    widget.store.updateProfile(
      name: nameCtrl.text,
      username: handleCtrl.text,
      bio: bioCtrl.text,
      avatarLabel: selectedAvatar,
    );

    handleCtrl.text = widget.store.currentUser!.username;
    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Saqlandi! Xohlagan vaqt yana o\'zgartira olasiz.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final u = widget.store.currentUser!;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: Column(
            children: [
              CircleAvatar(
                radius: 40,
                child: selectedAvatar != null
                    ? const Icon(Icons.check_circle, size: 36)
                    : Text(
                        u.name.isNotEmpty ? u.name[0].toUpperCase() : 'U',
                        style: const TextStyle(fontSize: 28),
                                    ),
              const SizedBox(height: 8),
              Text(
                u.name,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Text(
                u.username,
                style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () {
                  selectedAvatar = 'avatar_${DateTime.now().millisecondsSinceEpoch}';
                  _saveNow();
                },
                icon: const Icon(Icons.photo_camera),
                label: const Text('Profil rasm belgisini o\'zgartirish'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _StatBox(label: 'Obunachilar', value: u.followersCount),
            _StatBox(label: 'Kuzatuvlar', value: u.followingCount),
          ],
        ),
        const SizedBox(height: 16),
        Text('Telefon: ${u.phone}', style: const TextStyle(color: Colors.grey)),
        const SizedBox(height: 12),
        TextField(
          controller: nameCtrl,
          decoration: const InputDecoration(
            labelText: 'Profil ismi (xohlagan vaqt o\'zgartiring)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: handleCtrl,
          decoration: const InputDecoration(
            labelText: 'Nik (masalan: ali_pro yoki @ali_pro)',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 10),
        TextField(
          controller: bioCtrl,
          decoration: const InputDecoration(
            labelText: 'Bio',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: _saveNow,
          child: const Text('Saqlash'),
        ),
        const SizedBox(height: 10),
        TextButton(
          onPressed: () {
            widget.store.signOut();
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const LinkyAuthGate()),
            );
          },
          child: const Text('Akkauntdan chiqish'),
        ),
      ],
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final int value;
  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text('$value', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
          
      
