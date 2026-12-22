import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:permission_handler/permission_handler.dart';

class CallButton extends StatelessWidget {
  final String phoneNumber;
  final double? iconSize;

  const CallButton({super.key, required this.phoneNumber,this.iconSize});

  Future<void> _makeCall() async {
    final Uri phoneUri = Uri.parse('tel:$phoneNumber');

    try {
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      } else {
        throw 'Could not launch $phoneNumber';
      }
    } catch (e) {
      print('Error: $e');
      // Handle the error, possibly show a user-friendly message.
    }
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.call, size: iconSize ?? 40, color: Colors.green),
      onPressed: () async {
        if (await Permission.phone.isGranted) {
          _makeCall();
        } else {
          await Permission.phone.request();
        }
      },
    );
  }
}
