
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  AuthService authService = AuthService();
  ImagePicker imagePicker = ImagePicker();

  File? profileImage;
  String userEmail = '';

  @override
  void initState() {
    super.initState();

    var user = authService.getCurrentUser();

    if (user != null) {
      userEmail = user.email ?? 'No email';
    }
  }

  // Take a profile photo using the camera
  void pickFromCamera() async {
    XFile? pickedFile =
        await imagePicker.pickImage(source: ImageSource.camera);

    if (pickedFile != null && mounted) {
      setState(() {
        profileImage = File(pickedFile.path);
      });
    }
  }

  // Choose a photo from the gallery
  void pickFromGallery() async {
    XFile? pickedFile =
        await imagePicker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null && mounted) {
      setState(() {
        profileImage = File(pickedFile.path);
      });
    }
  }

  // Display photo selection options
  void showPhotoOptions() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Change Profile Photo',
                style: TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 16),
              ),
              SizedBox(height: 16),
              ListTile(
                leading: Icon(Icons.camera_alt, color: Colors.blue),
                title: Text('Take a Photo'),
                onTap: () {
                  Navigator.pop(context);
                  pickFromCamera();
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library, color: Colors.blue),
                title: Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  pickFromGallery();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // Log out
  void logout() async {
    await authService.logout();

    if (!mounted) return;

    Navigator.pushReplacementNamed(context, '/login');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Profile'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            SizedBox(height: 20),

            // Profile photo
            GestureDetector(
              onTap: showPhotoOptions,
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 60,
                    backgroundColor: Colors.grey[300],
                    backgroundImage: profileImage != null
                        ? FileImage(profileImage!)
                        : null,
                    child: profileImage == null
                        ? Icon(Icons.person,
                            size: 60, color: Colors.grey)
                        : null,
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 16),

            // User email
            Text(
              userEmail,
              style: TextStyle(
                  fontSize: 18, fontWeight: FontWeight.bold),
            ),

            SizedBox(height: 32),

            // Profile information
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: Icon(Icons.email, color: Colors.blue),
                    title: Text('Email'),
                    subtitle: Text(userEmail),
                  ),
                  Divider(),
                  ListTile(
                    leading: Icon(Icons.shopping_bag,
                        color: Colors.blue),
                    title: Text('My Orders'),
                    subtitle: Text('View in the Orders tab'),
                    trailing:
                        Icon(Icons.arrow_forward_ios, size: 14),
                  ),
                ],
              ),
            ),

            SizedBox(height: 28),

            // Logout button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: logout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: Text(
                  'Logout',
                  style: TextStyle(
                      fontSize: 16, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
