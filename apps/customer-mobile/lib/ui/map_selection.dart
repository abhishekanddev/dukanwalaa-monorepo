import 'package:dukannwalaa/common/constant/color.dart';
import 'package:dukannwalaa/common/widgets/texts.dart';
import 'package:dukannwalaa/utility/utility.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

class MapSelectionScreen extends StatefulWidget {
  const MapSelectionScreen({super.key});

  @override
  MapSelectionScreenState createState() => MapSelectionScreenState();
}

class MapSelectionScreenState extends State<MapSelectionScreen> {
  late GoogleMapController mapController;
  late LatLng selectedLocation;
  String selectedAddress = 'Fetching address...';

  @override
  void initState() {
    super.initState();
    selectedLocation = Get.arguments;
    Future<void>(() async {
      selectedAddress = await getAddressFromLatLng(selectedLocation);
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: semiBoldDynamic('Select Location on Map',
            textColor: Colors.black87, textSize: 18.sp),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location, color: Colors.black87),
            onPressed: () async {
              // Get current location
              try {
                Position position = await Geolocator.getCurrentPosition(
                  locationSettings:
                      const LocationSettings(accuracy: LocationAccuracy.best),
                );
                LatLng currentLocation =
                    LatLng(position.latitude, position.longitude);

                // Move camera to current location
                mapController.animateCamera(
                  CameraUpdate.newLatLngZoom(currentLocation, 16),
                );

                // Update selected location
                setState(() {
                  selectedLocation = currentLocation;
                  selectedAddress = 'Fetching address...';
                });

                // Fetch address
                String address = await getAddressFromLatLng(currentLocation);
                setState(() {
                  selectedAddress = address;
                });
              } catch (e) {
                Get.snackbar(
                  'Error',
                  'Could not get current location',
                  snackPosition: SnackPosition.BOTTOM,
                );
              }
            },
            tooltip: 'My Location',
          ),
        ],
      ),
      body: SafeArea(
        child: Stack(
          children: [
            GoogleMap(
              onMapCreated: (GoogleMapController controller) {
                mapController = controller;
              },
              onTap: (LatLng location) async {
                setState(() {
                  selectedLocation = location;
                  selectedAddress = 'Fetching address...'; // Show loading text
                });
                String address = await getAddressFromLatLng(location);
                setState(() {
                  selectedAddress = address;
                });
              },
              markers: {
                Marker(
                  markerId: const MarkerId('selectedLocation'),
                  position: selectedLocation,
                  draggable: true,
                  onDragEnd: (newPosition) async {
                    setState(() {
                      selectedLocation = newPosition;
                      selectedAddress =
                          'Fetching address...'; // Show loading text
                    });

                    // Fetch the new address outside of setState
                    String newAddress = await getAddressFromLatLng(newPosition);

                    // Update the state with the fetched address
                    setState(() {
                      selectedAddress = newAddress;
                    });
                  },
                  icon: BitmapDescriptor.defaultMarkerWithHue(
                    BitmapDescriptor.hueRed, // Custom color for marker
                  ),
                ),
              },
              initialCameraPosition: CameraPosition(
                target: selectedLocation,
                zoom: 15,
              ),
              compassEnabled: true,
              zoomGesturesEnabled: true,
              mapToolbarEnabled: true,
              myLocationEnabled: true,
              mapType: MapType.normal,
              zoomControlsEnabled: false,
              myLocationButtonEnabled: true,
            ),
            Positioned(
              bottom: 3.h,
              left: 3.w,
              right: 3.w,
              child: Card(
                elevation: 8,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: EdgeInsets.all(3.w),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            color: MyColor.green616,
                            size: 5.w,
                          ),
                          SizedBox(width: 2.w),
                          Text(
                            'Selected Location',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              fontSize: 16.sp,
                              color: MyColor.black1B,
                            ),
                          ),
                          const Spacer(),
                          if (selectedAddress == 'Fetching address...')
                            SizedBox(
                              width: 4.w,
                              height: 4.w,
                              child: const CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    MyColor.green616),
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 2.w),
                      Container(
                        padding: EdgeInsets.all(2.w),
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(1.w),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: Text(
                          selectedAddress,
                          style: TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: 14.sp,
                            color: selectedAddress == 'Fetching address...'
                                ? Colors.grey[500]
                                : MyColor.grey81,
                          ),
                          maxLines: 3,
                        ),
                      ),
                      SizedBox(height: 3.w),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => Get.back(),
                              icon: Icon(Icons.arrow_back, size: 5.w),
                              label: Text(
                                'Cancel',
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 15.sp,
                                  color: MyColor.grey5C,
                                ),
                              ),
                              style: OutlinedButton.styleFrom(
                                padding: EdgeInsets.symmetric(vertical: 1.5.h),
                                side: BorderSide(color: Colors.grey[300]!),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(2.w),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 3.w),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              onPressed:
                                  selectedAddress == 'Fetching address...'
                                      ? null
                                      : () {
                                          Get.back(result: {
                                            'latLng': selectedLocation,
                                            'address': selectedAddress
                                          });
                                        },
                              icon: Icon(Icons.check_circle_outline, size: 5.w),
                              label: Text(
                                'Confirm Location',
                                style: TextStyle(
                                  fontWeight: FontWeight.w500,
                                  fontSize: 15.sp,
                                  color: MyColor.white,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                padding: EdgeInsets.symmetric(vertical: 1.5.h),
                                backgroundColor: MyColor.green616,
                                disabledBackgroundColor: Colors.grey[400],
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(2.w),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
