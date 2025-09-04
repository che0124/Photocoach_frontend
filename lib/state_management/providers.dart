// 所有的provider都統一在這裡管理

import 'package:photo_coach/controllers/user_pref_controller.dart';
import 'package:photo_coach/services/analyze_service.dart';
import 'package:provider/provider.dart';
import 'package:provider/single_child_widget.dart';
import '../controllers/auth_controller.dart';
import '../controllers/analyze_controller.dart';
import '../controllers/task_controller.dart';
import '../controllers/chat_controller.dart';
import '../controllers/gallery_controller.dart';
import '../controllers/learning_record_controller.dart';
import '../services/auth_service.dart';
import '../services/task_service.dart';
import '../services/gallery_service.dart';
import '../services/user_pref_service.dart';
import '../services/learning_record_service.dart';

const String _baseUrl = 'http://10.0.2.2:8000';  
// const String _baseUrl = 'https://photocoach-api-444316056067.asia-east1.run.app';

final List<SingleChildWidget> appProviders = [
  // 1. 提供 AuthController（有 token）
  ChangeNotifierProvider<AuthController>(
    create: (_) => AuthController(authService: AuthService(baseUrl: _baseUrl)),
  ),

  // 2. 使用 ProxyProvider 把 AuthController 的 token 傳給 AnalyzeService，再傳給 AnalyzeController
  ChangeNotifierProxyProvider<AuthController, AnalyzeController>(
    create: (_) => AnalyzeController(
      analyzeService: AnalyzeService(baseUrl: _baseUrl, token: '')
    ),
    update: (_, auth, previous) => AnalyzeController(
      analyzeService: AnalyzeService(baseUrl: _baseUrl, token: auth.token ?? ''),
    ),
  ),

  // 3. 使用 ProxyProvider 把 AuthController 的 token 傳給 TaskService，再傳給 TaskController
  ChangeNotifierProxyProvider<AuthController, TaskController>(
    create: (_) => TaskController(
      taskService: TaskService(baseUrl: _baseUrl, token: ''),
    ),
    update: (_, auth, previous) => TaskController(
      taskService: TaskService(baseUrl: _baseUrl, token: auth.token ?? ''),
    ),
  ),

  ChangeNotifierProxyProvider<AuthController, ChatController>(
    create: (_) => ChatController(
      taskService: TaskService(baseUrl: _baseUrl, token: ''),
    ),
    update: (_, auth, previous) => ChatController(
      initialPrompt: previous?.initialPrompt,
      placeType: previous?.placeType,
      taskService: TaskService(baseUrl: _baseUrl, token: auth.token ?? ''),
    ),
  ),

  ChangeNotifierProxyProvider<AuthController, GalleryController>(
    create: (_) => GalleryController(
      galleryService: GalleryService(baseUrl: _baseUrl, token: ''),
    ),
    update: (_, auth, previous) => GalleryController(
      galleryService: GalleryService(baseUrl: _baseUrl, token: auth.token ?? ''),
    ),
  ),

  ChangeNotifierProxyProvider<AuthController, UserPrefController>(
    create: (_) => UserPrefController(
      userPrefService: UserPrefService(baseUrl: _baseUrl, token: ''),
    ),
    update: (_, auth, previous) => UserPrefController(
      userPrefService: UserPrefService(baseUrl: _baseUrl, token: auth.token ?? ''),
    ),
  ),

  ChangeNotifierProxyProvider<AuthController, LearningRecordController>(
    create: (_) => LearningRecordController(
      learningRecordService: LearningRecordService(baseUrl: _baseUrl, token: ''),
    ),
    update: (_, auth, previous) => LearningRecordController(
      learningRecordService: LearningRecordService(baseUrl: _baseUrl, token: auth.token ?? ''),
    ),
  ),
];