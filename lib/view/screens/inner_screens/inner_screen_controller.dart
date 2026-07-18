import 'dart:developer';

import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:tuncbt/core/models/comment_model.dart';
import 'package:tuncbt/core/models/user_model.dart';
import 'package:tuncbt/core/models/task_model.dart';
import 'package:tuncbt/core/models/team.dart';
import 'package:tuncbt/core/models/team_member.dart';
import 'package:tuncbt/core/services/team_controller.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';
import 'package:tuncbt/core/config/constants.dart';

class InnerScreenController extends GetxController {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  late final TeamController _teamController;

  // Common variables
  final RxBool isLoading = false.obs;
  final RxString currentUserId = ''.obs;
  final RxString errorMessage = ''.obs;

  // Form keys
  final formKey = GlobalKey<FormState>();
  final uploadTaskFormKey = GlobalKey<FormState>();

  // Controllers
  final Rx<UserModel> currentUser = UserModel.empty().obs;
  final RxBool isSameUser = false.obs;

  // Team related variables
  final Rx<Team?> currentTeam = Rx<Team?>(null);
  final Rx<TeamMember?> currentTeamMember = Rx<TeamMember?>(null);
  final RxInt teamMemberCount = 0.obs;
  final RxBool isTeamAdmin = false.obs;

  // Task related variables
  final Rx<TaskModel> currentTask = TaskModel.empty().obs;
  final RxBool isCommenting = false.obs;
  final RxBool canUpdateTaskStatus = false.obs;
  final RxBool canAddComment = false.obs;
  final TextEditingController commentController = TextEditingController();

  // Upload Task variables
  final TextEditingController taskCategoryController =
      TextEditingController(text: 'Görev kategorisi seçin');
  final TextEditingController taskTitleController = TextEditingController();
  final TextEditingController taskDescriptionController =
      TextEditingController();
  final TextEditingController deadlineDateController =
      TextEditingController(text: 'Görev son tarihini seçin');
  final Rx<DateTime?> picked = Rx<DateTime?>(null);
  final Rx<Timestamp?> deadlineDateTimeStamp = Rx<Timestamp?>(null);

  // Comment editing variables
  final TextEditingController editCommentController = TextEditingController();
  final RxBool isEditingComment = false.obs;
  final RxString editingCommentId = ''.obs;

  InnerScreenController() {
    _teamController = Get.find<TeamController>();
  }

  @override
  void onInit() {
    super.onInit();
    ever(currentUserId, (_) => getUserData(currentUserId.value));
    if (Get.arguments != null && Get.arguments['userId'] != null) {
      currentUserId.value = Get.arguments['userId'];
    } else {
      final User? user = _auth.currentUser;
      if (user != null) {
        currentUserId.value = user.uid;
      } else {
        log("No user ID provided and no user is logged in");
      }
    }
  }

  String getCurrentUserId() {
    return FirebaseAuth.instance.currentUser?.uid ?? '';
  }

  Future<void> getUserData(String userId) async {
    try {
      isLoading.value = true;
      final DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(userId).get();

      if (userDoc.exists) {
        currentUser.value = UserModel.fromFirestore(userDoc);
        final User? user = _auth.currentUser;
        isSameUser.value = user?.uid == userId;

        // Fetch team data
        await _fetchTeamData(userId);
      } else {
        log('User document does not exist for userId: $userId');
        currentUser.value = UserModel.empty();
      }
    } catch (e) {
      log('Error retrieving user data: $e');
      Get.snackbar('Error', 'User data not found or error occurred');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _fetchTeamData(String teamId) async {
    try {
      // Fetch team data
      final teamDoc = await _firestore.collection('teams').doc(teamId).get();
      if (teamDoc.exists) {
        currentTeam.value = Team.fromJson(teamDoc.data()!);
        teamMemberCount.value = currentTeam.value!.memberCount;
      }

      // Fetch team member data
      final teamMemberDoc = await _firestore
          .collection('team_members')
          .where('teamId', isEqualTo: teamId)
          .where('userId', isEqualTo: currentUserId.value)
          .get();

      if (teamMemberDoc.docs.isNotEmpty) {
        currentTeamMember.value =
            TeamMember.fromJson(teamMemberDoc.docs.first.data());
        isTeamAdmin.value =
            currentTeamMember.value!.role.name.toLowerCase() == 'admin';
      }
    } catch (e) {
      log('Error fetching team data: $e');
    }
  }

  Future<void> leaveTeam() async {
    try {
      if (currentUser.value.teamId == null || currentTeamMember.value == null) {
        throw Exception('Team data not found');
      }

      isLoading.value = true;

      // Update team member status
      await _firestore
          .collection('team_members')
          .doc('${currentUser.value.teamId}_${currentUserId.value}')
          .update({'isActive': false});

      // Update user's team ID
      await _firestore
          .collection('users')
          .doc(currentUserId.value)
          .update({'teamId': null, 'teamRole': null});

      // Update team member count
      await _firestore
          .collection('teams')
          .doc(currentUser.value.teamId)
          .update({
        'memberCount': FieldValue.increment(-1),
      });

      // Clear local team data
      currentTeam.value = null;
      currentTeamMember.value = null;
      teamMemberCount.value = 0;
      isTeamAdmin.value = false;

      Get.snackbar(
        'Success',
        'You have left the team',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.successColor,
        colorText: Colors.white,
      );
    } catch (e) {
      log('Error leaving team: $e');
      Get.snackbar(
        'Error',
        'An error occurred while leaving the team',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.errorColor,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void copyReferralCode() {
    if (currentTeam.value != null) {
      Clipboard.setData(
          ClipboardData(text: currentTeam.value!.referralCode ?? ''));
      Get.snackbar(
        'Success',
        'Referral code copied',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppTheme.successColor,
        colorText: Colors.white,
      );
    }
  }

  Future<void> launchURL(String url) async {
    if (await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url));
    } else {
      Get.snackbar('Error', '$url not found');
    }
  }

  void openWhatsAppChat() => launchURL(
      'https://wa.me/${currentUser.value.phoneNumber}?text=Hello From TuncBT');
  void mailTo() => launchURL('mailto:${currentUser.value.email}');
  void callPhoneNumber() => launchURL('tel://${currentUser.value.phoneNumber}');

  Future<void> signOut() async {
    await FirebaseAuth.instance.signOut();
  }

  Future<void> getTaskData(String taskId) async {
    try {
      isLoading.value = true;
      errorMessage.value = '';

      debugPrint(
          'InnerScreenController: Task details are being loaded - TaskID: $taskId');

      // Kullanıcı kontrolü
      final user = _auth.currentUser;
      if (user == null) {
        errorMessage.value = 'You need to sign in';
        return;
      }

      // Kullanıcı verilerini al
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (!userDoc.exists) {
        errorMessage.value = 'User data not found';
        return;
      }

      final userData = UserModel.fromFirestore(userDoc);
      if (userData.teamId == null || !userData.hasTeam) {
        errorMessage.value = 'Team data not found';
        return;
      }

      debugPrint('InnerScreenController: Team ID: ${userData.teamId}');

      // Task data is being loaded
      final taskDoc = await _firestore
          .collection('teams')
          .doc(userData.teamId)
          .collection('tasks')
          .doc(taskId)
          .get();

      if (!taskDoc.exists) {
        errorMessage.value = 'Task not found';
        return;
      }

      final taskData = taskDoc.data()!;
      debugPrint('InnerScreenController: Task data: $taskData');

      // Görevi oluşturan kullanıcının bilgilerini al
      final uploaderDoc = await _firestore
          .collection('users')
          .doc(taskData['uploadedBy'])
          .get();

      if (!uploaderDoc.exists) {
        errorMessage.value = 'Task owner data not found';
        return;
      }

      final uploaderData = UserModel.fromFirestore(uploaderDoc);
      currentUser.value = uploaderData;

      // Görev modelini oluştur
      currentTask.value = TaskModel(
        id: taskId,
        title: taskData['taskTitle'] ?? '',
        description: taskData['taskDescription'] ?? '',
        isDone: taskData['isDone'] ?? false,
        uploadedBy: taskData['uploadedBy'] ?? '',
        createdAt: (taskData['createdAt'] as Timestamp).toDate(),
        deadline: (taskData['deadlineDateTimeStamp'] as Timestamp?)?.toDate() ??
            DateTime.now(),
        deadlineDate: taskData['deadlineDate'] ?? '',
        comments: await _loadComments(taskData),
        teamId: userData.teamId!,
        category: taskData['taskCategory'] ?? 'Genel',
      );

      // Yorum yapma ve durum güncelleme yetkilerini kontrol et
      canAddComment.value = true; // Tüm üyeler yorum yapabilir
      canUpdateTaskStatus.value = user.uid == taskData['uploadedBy'] ||
          userData.teamRole?.name == 'admin' ||
          userData.teamRole?.name == 'manager';

      debugPrint('InnerScreenController: Task details loaded');
    } catch (e) {
      debugPrint('InnerScreenController Error: $e');
      errorMessage.value =
          'An error occurred while loading the task details: $e';
    } finally {
      isLoading.value = false;
    }
  }

  Future<List<CommentModel>> _loadComments(
      Map<String, dynamic> taskData) async {
    try {
      debugPrint('_loadComments starting...');
      debugPrint('Task Data: $taskData');

      final List<CommentModel> comments = [];
      final commentsList =
          List<Map<String, dynamic>>.from(taskData['taskComments'] ?? []);

      debugPrint('Comments loading - Raw data: $commentsList');
      debugPrint('Comments loading - Total: ${commentsList.length}');

      for (var commentData in commentsList) {
        try {
          debugPrint('Comment data being processed: $commentData');

          // Yorum verilerini kontrol et
          if (commentData == {}) {
            debugPrint('Comment data is null, skipping');
            continue;
          }

          // ID kontrolü
          String commentId = commentData['id'] as String? ?? '';
          if (commentId.isEmpty) {
            debugPrint('Comment ID is empty, new ID is being created');
            commentId = const Uuid().v4();
          }

          // UserID kontrolü
          final userId = commentData['userId'] as String?;
          if (userId == null || userId.isEmpty) {
            debugPrint('UserID is empty, skipping this comment');
            continue;
          }

          // Body kontrolü
          String commentBody = commentData['body'] as String? ?? '';
          if (commentBody.isEmpty) {
            debugPrint('Comment body is empty, skipping this comment');
            continue;
          }

          // Kullanıcı bilgilerini al
          final userDoc =
              await _firestore.collection('users').doc(userId).get();

          String userName = commentData['name'] as String? ?? '';
          String userImage = commentData['userImageUrl'] as String? ?? '';
          String teamRole = commentData['teamRole'] as String? ?? 'member';
          DateTime commentTime;

          if (commentData['time'] is Timestamp) {
            commentTime = (commentData['time'] as Timestamp).toDate();
          } else {
            commentTime = DateTime.now();
            debugPrint('Timestamp not found, current time is being used');
          }

          if (userDoc.exists) {
            final userData = UserModel.fromFirestore(userDoc);
            userName = userData.name;
            userImage = userData.imageUrl;
            teamRole = userData.teamRole?.name ?? teamRole;
            debugPrint('User data from Firestore: $userName');
          } else {
            debugPrint('User document not found: $userId');
          }

          final comment = CommentModel(
            id: commentId,
            userId: userId,
            name: userName,
            userImageUrl: userImage,
            body: commentBody,
            time: commentTime,
            teamRole: teamRole,
          );

          comments.add(comment);
          debugPrint('Comment successfully added: ${comment.body}');
        } catch (e) {
          debugPrint('Comment loading error: $e');
          continue;
        }
      }

      debugPrint('Comments successfully loaded - Total: ${comments.length}');
      debugPrint('Loaded comments: $comments');
      return comments;
    } catch (e) {
      debugPrint('Error loading comments: $e');
      return [];
    }
  }

  Future<UserModel> getUserById(String userId) async {
    try {
      final DocumentSnapshot userDoc =
          await _firestore.collection('users').doc(userId).get();

      if (userDoc.exists) {
        return UserModel.fromFirestore(userDoc);
      } else {
        log('User document does not exist for userId: $userId');
        return UserModel.empty();
      }
    } catch (e) {
      log('Error retrieving user data: $e');
      throw Exception('User data not found');
    }
  }

  Future<void> loadUserData(String userId) async {
    try {
      isLoading.value = true;
      final userData = await getUserById(userId);
      currentUser.value = userData;

      final User? user = _auth.currentUser;
      isSameUser.value = user?.uid == userId;
    } catch (e) {
      log('Error loading user data: $e');
      Get.snackbar('Error', 'User data not loaded');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addComment(String taskID) async {
    if (commentController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Comment cannot be empty');
      return;
    }

    if (commentController.text.length < 7) {
      Get.snackbar('Error', 'Comment must be at least 7 characters');
      return;
    }

    try {
      final User? user = _auth.currentUser;
      if (user == null) {
        Get.snackbar('Error', 'You need to sign in');
        return;
      }

      // Kullanıcı verilerini al
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (!userDoc.exists) {
        Get.snackbar('Error', 'User data not found');
        return;
      }

      final userData = UserModel.fromFirestore(userDoc);
      if (userData.teamId == null) {
        Get.snackbar('Error', 'Team data not found');
        return;
      }

      debugPrint('Comment adding - TaskID: $taskID, UserID: ${user.uid}');

      final commentId = const Uuid().v4();
      final now = DateTime.now();

      final comment = CommentModel(
        id: commentId,
        userId: user.uid,
        name: userData.name,
        userImageUrl: userData.imageUrl,
        body: commentController.text.trim(),
        time: now,
        teamRole: userData.teamRole?.name ?? 'member',
      );

      // Önce mevcut görevi al
      final taskDoc = await _firestore
          .collection('teams')
          .doc(userData.teamId)
          .collection('tasks')
          .doc(taskID)
          .get();

      if (!taskDoc.exists) {
        Get.snackbar('Error', 'Task not found');
        return;
      }

      // Yorumu tasks koleksiyonuna ekle
      await _firestore
          .collection('teams')
          .doc(userData.teamId)
          .collection('tasks')
          .doc(taskID)
          .update({
        'taskComments': FieldValue.arrayUnion([comment.toMap()]),
      });

      // Yerel listeyi güncelle
      currentTask.update((task) {
        if (task != null) {
          task.comments.add(comment);
        }
      });

      // Yorum kontrollerini sıfırla
      commentController.clear();
      isCommenting.value = false;

      debugPrint('Comment successfully added');
      Get.snackbar('Success', 'Your comment has been added');

      // Yorum bildirimi oluştur
      await _createCommentNotification(taskID, commentId);
    } catch (e) {
      debugPrint('Error adding comment: $e');
      Get.snackbar('Error', 'An error occurred while adding the comment');
    }
  }

  Future<void> _createCommentNotification(
      String taskID, String commentId) async {
    try {
      await _firestore.collection('notifications').add({
        'message': 'New comment added',
        'taskId': taskID,
        'commentId': commentId,
        'createdAt': FieldValue.serverTimestamp(),
        'read': false,
        'type': 'new_comment',
      });
      log("Comment notification created successfully");
    } catch (e) {
      log('Error creating comment notification: $e');
    }
  }

  Future<void> updateUserName(String newName) async {
    try {
      final User? user = _auth.currentUser;
      if (user != null) {
        await _firestore.collection('users').doc(user.uid).update({
          'name': newName,
        });
        currentUser.update((val) {
          val!.name = newName;
        });
        Get.snackbar('Success', 'Name updated');
      } else {
        Get.snackbar('Error', 'User not found');
      }
    } catch (e) {
      log('Error updating user name: $e');
      Get.snackbar('Error', 'An error occurred while updating the name');
    }
  }

  Future<void> updateUserProfile({
    required String name,
    required String phoneNumber,
    required String position,
  }) async {
    try {
      isLoading.value = true;
      final User? user = _auth.currentUser;
      if (user == null) {
        Get.snackbar('Error', 'User not found');
        return;
      }

      await _firestore.collection('users').doc(user.uid).update({
        'name': name,
        'phoneNumber': phoneNumber,
        'position': position,
      });

      // Kullanıcı verilerini yeniden yükle
      await getUserData(user.uid);

      Get.snackbar(
        'Success',
        'Your profile information has been updated',
        backgroundColor: AppTheme.successColor,
        colorText: Colors.white,
      );
    } catch (e) {
      log('Error updating user profile: $e');
      Get.snackbar(
        'Error',
        'An error occurred while updating the profile',
        backgroundColor: AppTheme.errorColor,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  void toggleCommenting() {
    isCommenting.value = !isCommenting.value;
  }

  Future<void> updateTaskStatus(String taskId, bool newStatus) async {
    if (!canUpdateTaskStatus.value) {
      Get.snackbar(
          'Error', 'You do not have permission to perform this action');
      return;
    }

    try {
      final user = _auth.currentUser;
      if (user == null) {
        Get.snackbar('Error', 'You need to sign in');
        return;
      }

      // Kullanıcı verilerini al
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (!userDoc.exists) {
        Get.snackbar('Error', 'User data not found');
        return;
      }

      final userData = UserModel.fromFirestore(userDoc);
      if (userData.teamId == null) {
        Get.snackbar('Error', 'Team data not found');
        return;
      }

      debugPrint(
          'Task status is being updated - TaskID: $taskId, NewStatus: $newStatus');

      // Görevi güncelle
      await _firestore
          .collection('teams')
          .doc(userData.teamId)
          .collection('tasks')
          .doc(taskId)
          .update({'isDone': newStatus});

      // Yerel state'i güncelle
      currentTask.update((task) {
        task!.isDone = newStatus;
      });

      // Bildirim oluştur
      await _createStatusUpdateNotification(taskId, newStatus);

      debugPrint('Görev durumu başarıyla güncellendi');
      Get.snackbar(
        'Başarılı',
        'Görev durumu güncellendi',
        backgroundColor: AppTheme.successColor,
        colorText: Colors.white,
      );
    } catch (err) {
      debugPrint('Görev durumu güncelleme hatası: $err');
      Get.snackbar(
        'Hata',
        'İşlem gerçekleştirilemedi: $err',
        backgroundColor: AppTheme.errorColor,
        colorText: Colors.white,
      );
    }
  }

  Future<void> _createStatusUpdateNotification(
      String taskId, bool newStatus) async {
    try {
      final user = _auth.currentUser;
      if (user == null) return;

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final userData = UserModel.fromFirestore(userDoc);
      if (userData.teamId == null) return;

      debugPrint('Görev durumu bildirimi oluşturuluyor');

      await _firestore.collection('notifications').add({
        'taskId': taskId,
        'teamId': userData.teamId,
        'type': 'status_update',
        'message':
            'Görev durumu ${newStatus ? "tamamlandı" : "devam ediyor"} olarak güncellendi',
        'updatedBy': user.uid,
        'updaterName': userData.name,
        'createdAt': FieldValue.serverTimestamp(),
        'read': false,
      });

      debugPrint('Görev durumu bildirimi oluşturuldu');
    } catch (e) {
      debugPrint('Bildirim oluşturma hatası: $e');
    }
  }

  Future<String?> getLastUploadedTaskID() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (!userDoc.exists) return null;

      final userData = UserModel.fromFirestore(userDoc);
      if (userData.teamId == null) return null;

      var querySnapshot = await _firestore
          .collection('teams')
          .doc(userData.teamId)
          .collection('tasks')
          .orderBy('createdAt', descending: true)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return querySnapshot.docs.first.id;
      }
    } catch (e) {
      debugPrint('Son yüklenen görev ID\'si alınamadı: $e');
    }
    return null;
  }

  Future<void> uploadTask() async {
    if (isLoading.value) return;

    // Validate form before proceeding
    if (!_validateForm()) {
      return;
    }

    isLoading.value = true;

    try {
      final teamController = Get.find<TeamController>();
      final teamId = teamController.teamId;
      final userId = _auth.currentUser?.uid;

      if (teamId == null) {
        Get.snackbar(
          '   Error',
          'Team data not found',
          backgroundColor: AppTheme.errorColor,
          colorText: Colors.white,
        );
        return;
      }

      if (userId == null) {
        Get.snackbar(
          'Hata',
          'Kullanıcı bilgisi bulunamadı',
          backgroundColor: AppTheme.errorColor,
          colorText: Colors.white,
        );
        return;
      }

      // Yeni görev oluştur
      final taskRef =
          _firestore.collection('teams').doc(teamId).collection('tasks').doc();

      final now = DateTime.now();
      final task = TaskModel(
        id: taskRef.id,
        uploadedBy: userId,
        title: taskTitleController.text,
        description: taskDescriptionController.text,
        deadline: deadlineDateTimeStamp.value?.toDate() ?? now,
        deadlineDate: deadlineDateController.text,
        category: taskCategoryController.text,
        comments: [],
        isDone: false,
        createdAt: now,
        teamId: teamId,
      );

      await taskRef.set(task.toFirestore());

      // Bildirim oluştur
      await _createTaskNotification(taskRef.id, teamId);

      // Başarılı mesajı göster
      Get.back(); // Görev oluşturma ekranını kapat
      Get.snackbar(
        'Success',
        'Task successfully created',
        backgroundColor: AppTheme.successColor,
        colorText: Colors.white,
      );

      // Form alanlarını temizle
      _resetForm();
    } catch (e) {
      debugPrint('Error creating task: $e');
      Get.snackbar(
        'Error',
        'An error occurred while creating the task',
        backgroundColor: AppTheme.errorColor,
        colorText: Colors.white,
      );
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> _createTaskNotification(String taskId, String teamId) async {
    try {
      await _firestore.collection('notifications').add({
        'taskId': taskId,
        'teamId': teamId,
        'type': 'new_task',
        'message': 'Yeni görev eklendi: ${taskTitleController.text}',
        'createdAt': FieldValue.serverTimestamp(),
        'read': false,
      });
      debugPrint('Görev bildirimi oluşturuldu');
    } catch (e) {
      debugPrint('Bildirim oluşturma hatası: $e');
    }
  }

  bool _validateForm() {
    if (taskTitleController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Task title cannot be empty');
      return false;
    }

    if (taskDescriptionController.text.trim().isEmpty) {
      Get.snackbar('Error', 'Task description cannot be empty');
      return false;
    }

    if (taskCategoryController.text == 'Görev kategorisi seçin') {
      Get.snackbar('Error', 'Please select a category');
      return false;
    }

    if (deadlineDateController.text == 'Görev son tarihini seçin') {
      Get.snackbar('Error', 'Please select a deadline');
      return false;
    }

    return true;
  }

  void _resetForm() {
    taskTitleController.clear();
    taskDescriptionController.clear();
    taskCategoryController.text = 'Görev kategorisi seçin';
    deadlineDateController.text = 'Görev son tarihini seçin';
    deadlineDateTimeStamp.value = null;
  }

  void showTaskCategoriesDialog(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    Get.dialog(
      AlertDialog(
        title: Text(
          'Görev Kategorisi',
          style: TextStyle(fontSize: 20, color: Colors.white),
        ),
        content: SizedBox(
          width: size.width * 0.9,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: Constants.taskCategoryList.length,
            itemBuilder: (ctx, index) {
              return InkWell(
                onTap: () {
                  taskCategoryController.text =
                      Constants.taskCategoryList[index];
                  Get.back();
                },
                child: Row(
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      color: Colors.white,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        Constants.taskCategoryList[index],
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    )
                  ],
                ),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text(
              'İptal',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void pickDateDialog(BuildContext context) async {
    picked.value = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 0)),
      lastDate: DateTime(2100),
    );

    if (picked.value != null) {
      deadlineDateController.text =
          '${picked.value!.year}-${picked.value!.month}-${picked.value!.day}';
      deadlineDateTimeStamp.value = Timestamp.fromDate(picked.value!);
    }
  }

  Future<void> deleteComment(String commentId) async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        Get.snackbar('Hata', 'Oturum açmanız gerekiyor');
        return;
      }

      // Yorumu buluyor
      final comment = currentTask.value.comments.firstWhere(
        (c) => c.id == commentId,
        orElse: () => CommentModel.empty(),
      );

      if (comment.id.isEmpty) {
        Get.snackbar('Hata', 'Yorum bulunamadı');
        return;
      }

      // Yorum sahibi veya admin/manager kontrolü
      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final userData = UserModel.fromFirestore(userDoc);
      final isAdmin = userData.teamRole?.name.toLowerCase() == 'admin';
      final isManager = userData.teamRole?.name.toLowerCase() == 'manager';
      final isCommentOwner = comment.userId == user.uid;

      if (!isCommentOwner && !isAdmin && !isManager) {
        Get.snackbar('Hata', 'Bu yorumu silme yetkiniz yok');
        return;
      }

      debugPrint('Yorum siliniyor - CommentID: $commentId');

      // Yorumu tasks koleksiyonundan sil
      await _firestore
          .collection('teams')
          .doc(userData.teamId)
          .collection('tasks')
          .doc(currentTask.value.id)
          .update({
        'taskComments': FieldValue.arrayRemove([comment.toMap()]),
      });

      // Yerel listeden yorumu kaldır
      currentTask.update((task) {
        task!.comments.removeWhere((c) => c.id == commentId);
      });

      debugPrint('Yorum başarıyla silindi');
      Get.snackbar('Başarılı', 'Yorum silindi');
    } catch (e) {
      debugPrint('Yorum silme hatası: $e');
      Get.snackbar('Hata', 'Yorum silinirken hata oluştu');
    }
  }

  void startEditingComment(CommentModel comment) {
    editingCommentId.value = comment.id;
    editCommentController.text = comment.body;
    isEditingComment.value = true;
  }

  Future<void> updateComment(String commentId) async {
    if (editCommentController.text.length < 7) {
      Get.snackbar('Hata', 'Yorum en az 7 karakter olmalıdır');
      return;
    }

    try {
      final user = _auth.currentUser;
      if (user == null) {
        Get.snackbar('Hata', 'Oturum açmanız gerekiyor');
        return;
      }

      // Yorumu buluyor
      final oldComment = currentTask.value.comments.firstWhere(
        (c) => c.id == commentId,
        orElse: () => CommentModel.empty(),
      );

      if (oldComment.id.isEmpty) {
        Get.snackbar('Hata', 'Yorum bulunamadı');
        return;
      }

      // Yorum sahibi kontrolü
      if (oldComment.userId != user.uid) {
        Get.snackbar('Hata', 'Sadece kendi yorumunuzu düzenleyebilirsiniz');
        return;
      }

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      final userData = UserModel.fromFirestore(userDoc);

      debugPrint('Yorum düzenleniyor - CommentID: $commentId');

      // Yeni yorum objesi oluştur
      final updatedComment = CommentModel(
        id: oldComment.id,
        userId: oldComment.userId,
        name: oldComment.name,
        userImageUrl: oldComment.userImageUrl,
        body: editCommentController.text,
        time: DateTime.now(), // Düzenleme zamanını güncelle
        teamRole: oldComment.teamRole,
      );

      // Eski yorumu kaldır ve yenisini ekle
      await _firestore
          .collection('teams')
          .doc(userData.teamId)
          .collection('tasks')
          .doc(currentTask.value.id)
          .update({
        'taskComments': FieldValue.arrayRemove([oldComment.toMap()]),
      });

      await _firestore
          .collection('teams')
          .doc(userData.teamId)
          .collection('tasks')
          .doc(currentTask.value.id)
          .update({
        'taskComments': FieldValue.arrayUnion([updatedComment.toMap()]),
      });

      // Yerel listeyi güncelle
      currentTask.update((task) {
        final index = task!.comments.indexWhere((c) => c.id == commentId);
        if (index != -1) {
          task.comments[index] = updatedComment;
        }
      });

      debugPrint('Yorum başarıyla güncellendi');
      Get.snackbar('Başarılı', 'Yorum güncellendi');

      // Düzenleme modunu kapat
      isEditingComment.value = false;
      editingCommentId.value = '';
      editCommentController.clear();
    } catch (e) {
      debugPrint('Yorum güncelleme hatası: $e');
      Get.snackbar('Hata', 'Yorum güncellenirken hata oluştu');
    }
  }

  void cancelEditingComment() {
    isEditingComment.value = false;
    editingCommentId.value = '';
    editCommentController.clear();
  }
}
