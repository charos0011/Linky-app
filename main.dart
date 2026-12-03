import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const LinkyApp());
}

// ============================================================================
// LINKY — TO'LIQ KOD (SMS, 0 OBUNACHI, PROFIL/NIK, RASM/VIDEO POST, ISTORIYA, CHAT + BLOK + O'CHIRISH)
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
  String? avatarUrl;
  int followersCount;
  int followingCount;
  bool isFollowedByMe;

  UserProfile({
    required this.id,
    required this.name,
    required this.username,
    required this.phone,
    this.bio = '',
    this.avatarUrl,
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
  final String? localFilePath;
  final DateTime createdAt;
  int likes;
  bool likedByMe;

  PostItem({
    required this.id,
    required this.authorId,
    required this.authorName,
    required this.authorHandle,
    this.authorAvatar,
    required this.caption,
    required this.mediaKind,
    required this.mediaLabel,
    this.localFilePath,
    required this.createdAt,
    this.likes = 0,
    this.likedByMe = false,
  });
}

class StoryItem {
  final String id;
  final String userId;
  String userName;
  String? userAvatar;
  final MediaKind mediaKind;
  final String mediaText;
  final String? localFilePath;
  final DateTime expiresAt;
  final List<String> viewers;

  StoryItem({
    required this.id,
    required this.userId,
    required this.userName,
    this.userAvatar,
    required this.mediaKind,
    required this.mediaText,
    this.localFilePath,
    required this.expiresAt,
    List<String>? viewers,
  }) : viewers = viewers ?? [];
}

class ChatMessageItem {
  final String id;
  final String senderId;
  final String text;
  final DateTime sentAt;

  ChatMessageItem({
    required this.id,
    required this.senderId,
    required this.text,
    required this.sentAt,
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

class LinkyStore extends ChangeNotifier {
  UserProfile? currentUser;

  final List<UserProfile> discoveryUsers = [
    UserProfile(
      id: 'u_aziza',
      name: 'Aziza Karimova',
      username: '@aziza_k',
      phone: '+998901112233',
      bio: 'Sayohat va foto-bloger',
      followersCount: 12,
      followingCount: 5,
    ),
    UserProfile(
      id: 'u_jasur',
      name: 'Jasur Aliyev',
      username: '@jasur_dev',
      phone: '+998904445566',
      bio: 'Mobil ilovalar va videolar',
      followersCount: 8,
      followingCount: 9,
    ),
  ];

  final List<PostItem> posts = [];
  final List<StoryItem> stories = [];
  final List<ChatThreadItem> chats = [];
  final Set<String> blockedUserIds = {};

  String? pendingPhone;
  String sentOtpCode = '123456';

  Future<String> sendSmsCode(String phone) async {
    final cleaned = phone.trim();
    if (cleaned.length < 9) {
      throw Exception('Telefon raqamni to\'liq kiriting');
    }
    await Future.delayed(const Duration(milliseconds: 400));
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
      avatarUrl: null,
      followersCount: 0,
      followingCount: 0,
      isFollowedByMe: false,
    );

    if (posts.isEmpty) {
      posts.addAll([
        PostItem(
          id: 'p1',
          authorId: 'u_aziza',
          authorName: 'Aziza Karimova',
          authorHandle: '@aziza_k',
          caption: 'Bugungi tonggi sayr va yangi kadrlar!',
          mediaKind: MediaKind.image,
          mediaLabel: 'morning_walk.jpg - 2.4 MB',
          createdAt: DateTime.now().subtract(const Duration(hours: 2)),
          likes: 4,
        ),
        PostItem(
          id: 'p2',
          authorId: 'u_jasur',
          authorName: 'Jasur Aliyev',
          authorHandle: '@jasur_dev',
          caption: 'Katta hajmli videoni sinab ko\'rdik - muammosiz yuklandi!',
          mediaKind: MediaKind.video,
          mediaLabel: 'demo_video_hd.mp4 - 420 MB',
          createdAt: DateTime.now().subtract(const Duration(hours: 5)),
          likes: 7,
        ),
      ]);
    }

    if (stories.isEmpty) {
      stories.add(
        StoryItem(
          id: 's_init_1',
          userId: 'u_aziza',
          userName: 'Aziza Karimova',
          mediaKind: MediaKind.image,
          mediaText: 'Bugungi istoriya: Yangi loyiha ustida ishlayapmiz',
          expiresAt: DateTime.now().add(const Duration(hours: 24)),
        ),
      );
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
              text: 'Salom! Linky chatiga xush kelibsiz.',
              sentAt: DateTime.now().subtract(const Duration(minutes: 10)),
            ),
          ],
        ),
      );
    }

    notifyListeners();
  }

  void updateProfile({
    required String name,
    required String username,
    required String bio,
    String? avatarUrl,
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
    if (avatarUrl != null) {
      u.avatarUrl = avatarUrl;
    }

    for (final p in posts) {
      if (p.authorId == u.id) {
        p.authorName = u.name;
        p.authorHandle = u.username;
        p.authorAvatar = u.avatarUrl;
      }
    }

    for (final s in stories) {
      if (s.userId == u.id) {
        s.userName = u.name;
        s.userAvatar = u.avatarUrl;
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

  void sendMessage(ChatThreadItem thread, String text) {
    final u = currentUser;
    if (u == null) return;
    if (blockedUserIds.contains(thread.peerId)) return;
    final clean = text.trim();
    if (clean.isEmpty) return;

    thread.messages.add(
      ChatMessageItem(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        senderId: u.id,
        text: clean,
        sentAt: DateTime.now(),
      ),
    );
    notifyListeners();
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
    String? localFilePath,
    required void Function(double progress) onProgress,
  }) async {
    final u = currentUser;
    if (u == null) return;

    if (localFilePath != null && localFilePath.isNotEmpty) {
      final file = File(localFilePath);
      if (await file.exists()) {
        final totalBytes = await file.length();
        int sentBytes = 0;
        if (totalBytes > 0) {
          await for (final chunk in file.openRead()) {
            sentBytes += chunk.length;
            onProgress((sentBytes / totalBytes).clamp(0.0, 1.0));
          }
        } else {
          onProgress(1.0);
        }
      } else {
        onProgress(1.0);
      }
    } else {
      for (int step = 1; step <= 5; step++) {
        await Future.delayed(const Duration(milliseconds: 140));
        onProgress(step / 5);
      }
    }

    posts.insert(
      0,
      PostItem(
        id: 'post_${DateTime.now().millisecondsSinceEpoch}',
        authorId: u.id,
        authorName: u.name,
        authorHandle: u.username,
        authorAvatar: u.avatarUrl,
        caption: caption.trim().isEmpty ? 'Yangi post' : caption.trim(),
        mediaKind: mediaKind,
        mediaLabel: mediaLabel,
        localFilePath: localFilePath,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void toggleLike(PostItem post) {
    post.likedByMe = !post.likedByMe;
    post.likes += post.likedByMe ? 1 : -1;
    notifyListeners();
  }

  void addStory({
    required MediaKind mediaKind,
    required String mediaText,
    String? localFilePath,
  }) {
    final u = currentUser;
    if (u == null) return;

    stories.insert(
      0,
      StoryItem(
        id: 'story_${DateTime.now().millisecondsSinceEpoch}',
        userId: u.id,
        userName: u.name,
        userAvatar: u.avatarUrl,
        mediaKind: mediaKind,
        mediaText: mediaText.trim().isEmpty ? 'Yangi istoriya' : mediaText.trim(),
        localFilePath: localFilePath,
        expiresAt: DateTime.now().add(const Duration(hours: 24)),
      ),
    );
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

// --- Asosiy sahifa (Lenta + Chatlar + Kuzatuv + Profil) ---

class LinkyHomeShell extends StatefulWidget {
  final LinkyStore store;
  const LinkyHomeShell({super.key, required this.store});

  @override
  State<LinkyHomeShell> createState() => _LinkyHomeShellState();
}

class _LinkyHomeShellState extends State<LinkyHomeShell> {
  int tabIndex = 0;
  final ImagePicker _picker = ImagePicker();

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final pages = [
          FeedAndStoriesTab(store: widget.store),
          ChatsListTab(store: widget.store),
          UsersFollowTab(
            store: widget.store,
            onOpenChat: (peer) {
              final thread = widget.store.openOrCreateChat(peer);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ChatRoomPage(store: widget.store, thread: thread),
                ),
              );
            },
          ),
          ProfileSettingsTab(store: widget.store, picker: _picker),
        ];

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
                tooltip: 'Yangi post (rasm/video)',
                icon: const Icon(Icons.post_add),
                onPressed: () => _openAddPostSheet(context),
              ),
            ],
          ),
          body: pages[tabIndex],
          bottomNavigationBar: NavigationBar(
            selectedIndex: tabIndex,
            onDestinationSelected: (i) => setState(() => tabIndex = i),
            destinations: const [
              NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Lenta'),
              NavigationDestination(icon: Icon(Icons.chat_bubble_outline), label: 'Chatlar'),
              NavigationDestination(icon: Icon(Icons.group_outlined), label: 'Kuzatuv'),
              NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
            ],
          ),
        );
      },
    );
  }

  void _openAddStoryDialog(BuildContext context) {
    final textCtrl = TextEditingController();
    MediaKind kind = MediaKind.image;
    String? pickedPath;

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
              OutlinedButton.icon(
                onPressed: () async {
                  final XFile? file = kind == MediaKind.video
                                            ? await _picker.pickVideo(source: ImageSource.gallery)
                      : await _picker.pickImage(source: ImageSource.gallery);
                  if (file != null) {
                    setLocal(() {
                      pickedPath = file.path;
                      if (textCtrl.text.trim().isEmpty) {
                        textCtrl.text = file.name;
                      }
                    });
                  }
                },
                icon: const Icon(Icons.photo_library),
                label: Text(pickedPath == null ? 'Galereyadan tanlash' : 'Boshqa fayl tanlash'),
              ),
              if (pickedPath != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    'Tanlandi: ${pickedPath!.split('/').last}',
                    style: const TextStyle(fontSize: 12, color: Colors.indigo),
                  ),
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
                widget.store.addStory(
                  mediaKind: kind,
                  mediaText: textCtrl.text,
                  localFilePath: pickedPath,
                );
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
    MediaKind kind = MediaKind.video;
    String? pickedPath;
    String mediaLabel = 'Hali fayl tanlanmagan';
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
                'Yangi post (Rasm yoki hajmi katta video)',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              SegmentedButton<MediaKind>(
                segments: const [
                  ButtonSegment(value: MediaKind.image, label: Text('Rasm post')),
                  ButtonSegment(value: MediaKind.video, label: Text('Video post')),
                ],
                selected: {kind},
                onSelectionChanged: (s) {
                  setLocal(() {
                    kind = s.first;
                  });
                },
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: uploading
                    ? null
                    : () async {
                        final XFile? file = kind == MediaKind.video
                            ? await _picker.pickVideo(source: ImageSource.gallery)
                            : await _picker.pickImage(source: ImageSource.gallery);
                        if (file != null) {
                          final lenBytes = await File(file.path).length();
                          final mb = (lenBytes / (1024 * 1024)).toStringAsFixed(1);
                          setLocal(() {
                            pickedPath = file.path;
                            mediaLabel = '${file.name} - $mb MB';
                          });
                        }
                      },
                icon: const Icon(Icons.video_library),
                label: Text(
                  kind == MediaKind.video
                      ? 'Galereyadan video tanlash (hajm cheklovsiz)'
                      : 'Galereyadan rasm tanlash',
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Fayl: $mediaLabel',
                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: captionCtrl,
                decoration: const InputDecoration(
                  labelText: 'Post izohi',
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
                        if (pickedPath == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Avval galereyadan rasm yoki video tanlang')),
                          );
                          return;
                        }
                        setLocal(() => uploading = true);
                        await widget.store.addPost(
                          caption: captionCtrl.text,
                          mediaKind: kind,
                          mediaLabel: mediaLabel,
                          localFilePath: pickedPath,
                          onProgress: (p) => setLocal(() => progress = p),
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                child: Text(uploading ? 'Yuklanmoqda...' : 'Post joylash'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Chatlar ro'yxati (O'chirish va Bloklash bilan) ---

class ChatsListTab extends StatelessWidget {
  final LinkyStore store;
  const ChatsListTab({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    if (store.chats.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(Icons.chat_bubble_outline, size: 48, color: Colors.grey),
            SizedBox(height: 8),
            Text('Hali chatlar yo\'q'),
            SizedBox(height: 4),
            Text(
              'Kuzatuv bo\'limidan kimnidir tanlab "Yozish" tugmasini bosing',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: store.chats.length,
      itemBuilder: (context, index) {
        final c = store.chats[index];
        final blocked = store.isBlocked(c.peerId);
        final lastMsg =
            c.messages.isNotEmpty ? c.messages.last.text : 'Hali xabar yozilmagan';

        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: CircleAvatar(
              child: Text(c.peerName[0].toUpperCase()),
            ),
            title: Row(
              children: [
                Expanded(child: Text(c.peerName)),
                if (blocked)
                  const Chip(
                    label: Text('Bloklangan', style: TextStyle(fontSize: 11)),
                  ),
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
                  builder: (_) => ChatRoomPage(store: store, thread: c),
                ),
              );
            },
            trailing: PopupMenuButton<String>(
              onSelected: (val) {
                if (val == 'block') {
                  store.toggleBlockUser(c.peerId);
                } else if (val == 'delete') {
                  store.deleteChat(c.peerId);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Chat o\'chirildi')),
                  );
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
      },
    );
  }
}

// --- Chat yozishish oynasi (Xabar yozish, Chatni o'chirish, Bloklash) ---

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
                        child: Text(
                          m.text,
                          style: TextStyle(color: isMine ? Colors.white : Colors.black87),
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

// --- Istoriyalar va Postlar lentasi ---

class FeedAndStoriesTab extends StatelessWidget {
  final LinkyStore store;
  const FeedAndStoriesTab({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final activeStories = store.stories.where((s) => s.expiresAt.isAfter(now)).toList();

    return ListView(
      children: [
        SizedBox(
          height: 104,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            itemCount: activeStories.length,
            itemBuilder: (context, index) {
              final st = activeStories[index];
              final hasLocalImage =
                  st.mediaKind == MediaKind.image &&
                  st.localFilePath != null &&
                  File(st.localFilePath!).existsSync();

              return GestureDetector(
                onTap: () {
                  store.markStoryViewed(st);
                  showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: Text('${st.userName} - Istoriya'),
                      content: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Turi: ${st.mediaKind == MediaKind.video ? "Video" : "Rasm"}'),
                          if (hasLocalImage) ...[
                            const SizedBox(height: 8),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                File(st.localFilePath!),
                                height: 150,
                                fit: BoxFit.cover,
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          Text(st.mediaText),
                          const SizedBox(height: 10),
                          Text(
                            'Ko\'rganlar (${st.viewers.length}): ${st.viewers.join(", ")}',
                            style: const TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                        ],
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Yopish'),
                        ),
                      ],
                    ),
                  );
                },
                child: Container(
                  width: 82,
                  margin: const EdgeInsets.only(right: 10),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundImage: hasLocalImage ? FileImage(File(st.localFilePath!)) : null,
                        child: hasLocalImage
                            ? null
                            : Icon(
                                st.mediaKind == MediaKind.video
                                    ? Icons.play_arrow
                                    : Icons.auto_stories,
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
          final hasLocalImage =
              !isVideo &&
              post.localFilePath != null &&
              File(post.localFilePath!).existsSync();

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
                      Chip(label: Text(isVideo ? 'VIDEO' : 'RASM')),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(post.caption),
                  const SizedBox(height: 10),
                  if (hasLocalImage)
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.file(
                        File(post.localFilePath!),
                        height: 200,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    )
                  else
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
                              isVideo ? Icons.videocam : Icons.image,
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

// --- Boshqalarni kuzatish va yozish ---

class UsersFollowTab extends StatelessWidget {
  final LinkyStore store;
  final void Function(UserProfile peer) onOpenChat;
  const UsersFollowTab({super.key, required this.store, required this.onOpenChat});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: store.discoveryUsers.length,
      itemBuilder: (context, index) {
        final u = store.discoveryUsers[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          child: ListTile(
            leading: CircleAvatar(child: Text(u.name[0].toUpperCase())),
            title: Text(u.name),
            subtitle: Text('${u.username} - Obunachilar: ${u.followersCount}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Xabar yozish',
                  icon: const Icon(Icons.chat_outlined),
                  onPressed: () => onOpenChat(u),
                ),
                FilledButton.tonal(
                  onPressed: () => store.toggleFollow(u),
                  child: Text(u.isFollowedByMe ? 'Kuzatilmoqda' : 'Kuzatish'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// --- Profil va Profil sozlamalari ---

class ProfileSettingsTab extends StatefulWidget {
  final LinkyStore store;
  final ImagePicker picker;
  const ProfileSettingsTab({super.key, required this.store, required this.picker});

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
    selectedAvatar = u.avatarUrl;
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
      avatarUrl: selectedAvatar,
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
    final hasAvatarFile = selectedAvatar != null && File(selectedAvatar!).existsSync();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: Column(
            children: [
              CircleAvatar(
                radius: 40,
                backgroundImage: hasAvatarFile ? FileImage(File(selectedAvatar!)) : null,
                child: hasAvatarFile
                    ? null
                    : Text(
                        u.name.isNotEmpty ? u.name[0].toUpperCase() : 'U',
                        style: const TextStyle(fontSize: 28),
                      ),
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
                onPressed: () async {
                  final XFile? picked =
                      await widget.picker.pickImage(source: ImageSource.gallery);
                  if (picked != null) {
                    selectedAvatar = picked.path;
                    _saveNow();
                  }
                },
                icon: const Icon(Icons.photo_camera),
                label: const Text('Galereyadan profil rasm qo\'yish'),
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
