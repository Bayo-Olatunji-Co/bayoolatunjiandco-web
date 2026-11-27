import 'package:flutter/material.dart';
import 'app.dart';
import 'admin_router.dart';
import 'data/data.dart';

void main() => runApp(App(router: adminRouter, title: '$firmName Admin'));