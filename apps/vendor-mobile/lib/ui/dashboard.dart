import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:vendor/common/constant/color.dart';
import 'package:vendor/common/widgets/texts.dart';
import 'package:vendor/controller/dashboard.dart';

class Dashboard extends GetView<DashboardController> {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<DashboardController>(builder: (context) {
      return PopScope(
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop) {
            controller.onWillPop();
          }
        },
        canPop: false, // Prevent default back navigation
        child: Scaffold(
          backgroundColor: MyColor.white,
          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SizedBox(
              height: 6.h,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(
                  controller.navItems.length,
                  (index) => _buildNavItem(
                    icon: controller.navItems[index]['icon'],
                    label: controller.navItems[index]['label'],
                    isSelected: controller.currentIndex == index,
                    onTap: () {
                      if (index == 3) {
                        controller.updateVendorData();
                      }
                      controller.currentIndex = index;
                      controller.update();
                    },
                  ),
                ),
              ),
            ),
          ),
          body: controller.pages[controller.currentIndex],
        ),
      );
    });
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isSelected ? MyColor.green3C : MyColor.grey75,
            size: 2.5.h,
          ),
          isSelected
              ? mediumDynamic(label,
                  textSize: 15.sp, textColor: MyColor.green3C)
              : regularDynamic(label,
                  textSize: 14.sp, textColor: MyColor.grey75)
        ],
      ),
    );
  }
}
