import 'package:dukannwalaa/common/widgets/buttons.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/utility/strings.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NoInternetConnectionScreen extends StatelessWidget {
  const NoInternetConnectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          children: [
            regularDynamic(Strings.noInternetConnection),
            flatButton('Retry', () {
              Get.back();
            })
          ],
        ),
      ),
    );
  }
}
