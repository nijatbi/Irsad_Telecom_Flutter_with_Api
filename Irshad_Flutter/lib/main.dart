import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get_it/get_it.dart';
import 'package:hive/hive.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:http/http.dart' as http;
import 'package:my_irsad_template_last/firebase_options.dart';
import 'package:my_irsad_template_last/models/Product.dart';
import 'package:my_irsad_template_last/models/ProductFeatures.dart';
import 'package:my_irsad_template_last/models/Tienda.dart';
import 'package:my_irsad_template_last/providers/BrandProvider.dart';
import 'package:my_irsad_template_last/providers/FeaturesProvider.dart';
import 'package:my_irsad_template_last/providers/ProductProvider.dart';
import 'package:my_irsad_template_last/providers/StoreProvider.dart';
import 'package:my_irsad_template_last/providers/VideoProvider.dart';
import 'package:my_irsad_template_last/services/ApiServices.dart';
import 'package:my_irsad_template_last/views/basket/BasketProducts.dart';
import 'package:my_irsad_template_last/views/favourites/Favoutires.dart';
import 'package:my_irsad_template_last/views/home/homepage.dart';
import 'package:my_irsad_template_last/views/settings.dart';

import 'package:provider/provider.dart';
import 'data/LocatStorage.dart';
import 'models/Kampaniya.dart';
import 'routes.dart';

// 🔹 Service locator
final locator = GetIt.instance;

// 🔹 Global navigator key (bildiriş kliklənəndə səhifə yönləndirməsi üçün)
// // final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

// // // 🔹 Local notification plugin və kanal
// // final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
// //     FlutterLocalNotificationsPlugin();

// // const AndroidNotificationChannel channel = AndroidNotificationChannel(
// //   'high_importance_channel',
// //   'High Importance Notifications',
// //   description: 'This channel is used for important notifications.',
// //   importance: Importance.high,
// // );

// 🔹 Background FCM handler
// // @pragma('vm:entry-point')
// // Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
// //   await Firebase.initializeApp();
// //   print("📩 Background message: ${message.notification?.title}");
// // }

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔹 Hive setup
  await Hive.initFlutter();
  Hive.registerAdapter(KampaniyaAdapter());
  Hive.registerAdapter(ProductfeaturesAdapter());
  Hive.registerAdapter(ProductAdapter());
  await Hive.openBox<Kampaniya>('kampaniyaList');
  await Hive.openBox<Tienda>('storeList');

  setup();

  // // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // // await FirebaseMessaging.instance.requestPermission(
  // //   alert: true,
  // //   badge: true,
  // //   sound: true,
  // // );

  // // final androidPlugin = flutterLocalNotificationsPlugin
  // //     .resolvePlatformSpecificImplementation<
  // //       AndroidFlutterLocalNotificationsPlugin
  // //     >();
  // // await androidPlugin?.createNotificationChannel(channel);

  // // const AndroidInitializationSettings initializationSettingsAndroid =
  // //     AndroidInitializationSettings('@mipmap/ic_launcher');
  // // const InitializationSettings initializationSettings = InitializationSettings(
  // //   android: initializationSettingsAndroid,
  // // );

  // // await flutterLocalNotificationsPlugin.initialize(
  // //   initializationSettings,
  // //   onDidReceiveNotificationResponse: (response) {
  // //     final route = response.payload;
  // //     if (route != null && route.isNotEmpty) {
  // //       navigatorKey.currentState?.pushNamed(route);
  // //     }
  // //   },
  // // );

  // // FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  // // FirebaseMessaging messaging = FirebaseMessaging.instance;
  // // String? token = await messaging.getToken();
  // // print("📱 Token: $token");

  // // if (token != null) {
  // //   try {
  // //     var response = await http.post(
  // //       Uri.parse("${Apiservice.baseURL}/product/registerToken"),
  // //       headers: {"Content-Type": "application/json"},
  // //       body: '"$token"',
  // //     );
  // //     print("✅ Token registered: ${response.body}");
  // //   } catch (e) {
  // //     print("⚠️ Token göndərilərkən xəta: $e");
  // //   }
  // // }

  // FirebaseMessaging.onMessage.listen((RemoteMessage message) {
  //   RemoteNotification? notification = message.notification;
  //   AndroidNotification? android = message.notification?.android;

  //   if (notification != null && android != null) {
  //     flutterLocalNotificationsPlugin.show(
  //       notification.hashCode,
  //       notification.title,
  //       notification.body,
  //       NotificationDetails(
  //         android: AndroidNotificationDetails(
  //           channel.id,
  //           channel.name,
  //           icon: '@mipmap/ic_launcher',
  //         ),
  //       ),
  //       payload: message.data['route'] ?? '/notification',
  //     );
  //   }
  // });

  // // FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
  // //   final route = message.data['route'] ?? '/notification';
  // //   print("📲 Notification clicked -> $route");
  // //   navigatorKey.currentState?.pushNamed(route);
  // // });

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => StoreProvider()),
        ChangeNotifierProvider(create: (_) => Videoprovider()),
        ChangeNotifierProvider(create: (_) => BrandProvider()),

        ChangeNotifierProvider(
          create: (_) {
            final featuresProvider = FeaturesProvider();
            featuresProvider.getIpAddress().then((_) {
              featuresProvider.getAllProductsOnBasket();
            });
            featuresProvider.getAllProducts();
            return featuresProvider;
          },
        ),
        ChangeNotifierProvider(
          create: (_) {
            final productProvider = ProductProvider();
            productProvider.getAll();
            return productProvider;
          },
        ),
      ],
      child: const MyApp(),
    ),
  );
}

// 🔹 Hive Local Storage setup
void setup() {
  locator.registerSingleton<LocalStorage<Kampaniya>>(
    HiveLocalStore<Kampaniya>("kampaniyaList"),
  );
  locator.registerSingleton<LocalStorage<Tienda>>(
    HiveLocalStore<Tienda>("storeList"),
  );
  locator.registerSingleton<LocalStorage<Product>>(
    HiveLocalStore<Product>("productList"),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Irsad Telecom',
      debugShowCheckedModeBanner: false,
      // // navigatorKey: navigatorKey,
      onGenerateRoute: RouteGenerator.routeGenerator,
      home: const MainPage(),
    );
  }
}

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  int _currentIndex = 0;

  final List<Widget> widgetOptions = const [
    HomePage(),
    Center(child: Text("Category")),
    FavouritesProduct(),
    Basketproducts(),
    SettingView(),
  ];

  @override
  Widget build(BuildContext context) {
    final storeProvider = Provider.of<FeaturesProvider>(context);

    return SafeArea(
      child: Scaffold(
        bottomNavigationBar: BottomNavigationBar(
          items: [
            const BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: 'Home',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.category),
              label: 'Categorys',
            ),
            BottomNavigationBarItem(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.favorite),
                  if (storeProvider.products.isNotEmpty)
                    Positioned(
                      right: -6,
                      top: -3,
                      child: _badge(storeProvider.products.length),
                    ),
                ],
              ),
              label: 'Favourite',
            ),
            BottomNavigationBarItem(
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  const Icon(Icons.store),
                  if (storeProvider.basketProducts.isNotEmpty)
                    Positioned(
                      right: -6,
                      top: -3,
                      child: _badge(storeProvider.basketProducts.length),
                    ),
                ],
              ),
              label: 'Basket',
            ),
            const BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Account',
            ),
          ],
          currentIndex: _currentIndex,
          onTap: (value) {
            setState(() => _currentIndex = value);
          },
          selectedItemColor: Colors.green,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          type: BottomNavigationBarType.fixed,
        ),
        body: widgetOptions[_currentIndex],
      ),
    );
  }

  Widget _badge(int count) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: const BoxDecoration(
        color: Colors.orange,
        shape: BoxShape.circle,
      ),
      constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
      child: Center(
        child: Text(
          '$count',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
