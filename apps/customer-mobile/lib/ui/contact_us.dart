import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/common/widgets/utility.dart';
import 'package:flutter/material.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:url_launcher/url_launcher.dart';

class ContactUsPage extends StatelessWidget {
  const ContactUsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: appBar('Contact Us'),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            boldDynamic('Get in Touch', textSize: 20.sp),
            SizedBox(height: 1.h),
            regularDynamic(
                textSize: 16.sp,
                'We\'d love to hear from you! Please feel free to reach out to us using the contact information below.'),
            SizedBox(height: 3.h),
            // _buildContactInfo(
            //   icon: Icons.phone,
            //   label: 'Phone Number',
            //   value: '8318627817',
            //   onTap: () => _launchPhone('8318627817'),
            // ),
            const SizedBox(height: 16),
            _buildContactInfo(
              icon: Icons.email,
              label: 'Email',
              value: 'dukanwalaa@gmail.com',
              onTap: () => _launchEmail('dukanwalaa@gmail.com'),
            ),
            const SizedBox(height: 16),
            _buildContactInfo(
                icon: Icons.location_on,
                label: 'Address',
                value:
                    'HNo 56 Krishna Nagar Kachhauna Patseni Hardoi Uttar Pradesh',
                onTap: () => _launchMap(
                    'HNo 56 Krishna Nagar Kachhauna Patseni Hardoi Uttar Pradesh')),
            const SizedBox(height: 24)
          ],
        ),
      ),
    );
  }

  Widget _buildContactInfo({
    required IconData icon,
    required String label,
    required String value,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: MyColor.black1B),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                semiBoldDynamic(label,
                    textColor: MyColor.black1B, textSize: 16.sp),
                regularDynamic(value, textColor: MyColor.black1B),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _launchEmail(String email) async {
    final Uri launchUri = Uri(
      scheme: 'mailto',
      path: email,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      throw 'Could not launch $launchUri';
    }
  }

  void _launchMap(String address) async {
    final Uri launchUri = Uri(
      scheme: 'https',
      path: 'www.google.com/maps/search/?api=1&query=$address',
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      throw 'Could not launch $launchUri';
    }
  }
}
