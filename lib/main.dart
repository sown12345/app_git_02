import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter_application_1/app.dart';
import 'package:flutter_application_1/features/shop/controllers/home_controller.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(HomeController(), permanent: true);

  runApp(const App());
}
