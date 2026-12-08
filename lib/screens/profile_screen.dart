import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // 1. Declare necessary variables
  bool isSignedIn = false;
  String fullName = ''; // Example name
  String userName = ""; // Example username
  int favoriteCandiCount = 0;
  late Color iconColor;
  String _imageFile = ''; 
  final picker = ImagePicker(); 
 
  Future<void> _getImage(ImageSource source) async {
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _imageFile = pickedFile.path;
      });
    }
  }

void _showPicker() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text(
                'Image Source',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.of(context).pop();
                _getImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Camera'),
              onTap: () {
                Navigator.of(context).pop();
                _getImage(ImageSource.camera);
              },
            ),
          ],
        );
      },
    );
  }

  //5. implementasi fungsi signIn
  void signIn() {
    Navigator.pushNamed(context, "/signin");
    // setState(() {
    //   isSignedIn = !isSignedIn;
    //   userName = 'faiz';
    //   fullName = 'Faiz Ganteng';
    //   favoriteCandiCount = 3;
    // });
  }

  //6. implementasi fungsi signOut
  void signOut() async {
  SharedPreferences prefs = await SharedPreferences.getInstance();
  await prefs.setBool('isSignedIn', false);

  if (!mounted) return;

  setState(() {
    isSignedIn = false;
    userName = '';
    fullName = '';
  });
}

  // void _checkSignInStatus() async {
  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   setState(() {
  //     isSignedIn = prefs.getBool("isSignedIn") ?? false;
  //   });
  // }

  // void _identitas() async {

  //   SharedPreferences prefs = await SharedPreferences.getInstance();
  //   setState(() {
  //     fullName = prefs.getString("fullname") ?? "";
  //     userName = prefs.getString("username") ?? "";
  //   });


Future<void> _loadProfile() async {
  SharedPreferences prefs =
      await SharedPreferences.getInstance();

  bool signedIn = prefs.getBool('isSignedIn') ?? false;

  String name = '';
  String username = '';

  if (signedIn) {
    String encryptedName = prefs.getString('fullname') ?? '';
    String encryptedUsername = prefs.getString('username') ?? '';
    String keyString = prefs.getString('key') ?? '';
    String ivString = prefs.getString('iv') ?? '';

    try {
      if (encryptedName.isNotEmpty &&
          encryptedUsername.isNotEmpty &&
          keyString.isNotEmpty &&
          ivString.isNotEmpty) {
        final key = encrypt.Key.fromBase64(keyString);
        final iv = encrypt.IV.fromBase64(ivString);

        final encrypter = encrypt.Encrypter(
          encrypt.AES(key),
        );

        name = encrypter.decrypt64(encryptedName, iv: iv);
        username = encrypter.decrypt64(encryptedUsername, iv: iv);
      } else {
        signedIn = false;
      }
    } catch (e) {
      signedIn = false;
      name = '';
      username = '';
    }
  }

  if (!mounted) return;

  setState(() {
    isSignedIn = signedIn;
    fullName = name;
    userName = username;
  });
}

  //   final keyString = prefs.getString('key') ?? '';
  //   final ivString = prefs.getString('iv') ?? '';
  //   final encrypt.Key key = encrypt.Key.fromBase64(keyString);
  //   final iv = encrypt.IV.fromBase64(ivString);

  //   final encrypter = encrypt.Encrypter(encrypt.AES(key));
  //   fullName = encrypter.decrypt64(fullName, iv: iv);
  //   userName = encrypter.decrypt64(userName, iv: iv);
  // }

  @override
void initState() {
  super.initState();
  _loadProfile();
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            height: 200,
            width: double.infinity,
            color: Colors.deepPurple,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(top: 150), // 200 - 50 = 150
                    child: Stack(
                      alignment: Alignment.bottomRight,
                      children: [
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: Colors.deepPurple,
                              width: 2,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: CircleAvatar(
                            radius: 50,
                            backgroundImage: AssetImage(
                              'images/placeholder_image.png',
                            ),
                          ),
                        ),
                        if (isSignedIn)
                          IconButton(
                            onPressed: _showPicker,
                            icon: Icon(
                              Icons.camera_alt,
                              color: Colors.deepPurple[50],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: 20),
                Divider(color: Colors.deepPurple[100]),
                SizedBox(height: 4),
                Row(
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 3,
                      child: Row(
                        children: [
                          Icon(Icons.lock, color: Colors.amber),
                          SizedBox(width: 8),
                          Text(
                            'Pengguna',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Text(
                        ': $userName',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Divider(color: Colors.deepPurple[100]),
                SizedBox(height: 4),
                Row(
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 3,
                      child: Row(
                        children: [
                          Icon(Icons.person, color: Colors.blue),
                          SizedBox(width: 8),
                          Text(
                            'Nama',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Text(
                        ': $fullName',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Divider(color: Colors.deepPurple[100]),
                SizedBox(height: 4),
                Row(
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width / 3,
                      child: Row(
                        children: [
                          Icon(Icons.favorite, color: Colors.red),
                          SizedBox(width: 8),
                          Text(
                            'Favorite',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Text(
                        ': $favoriteCandiCount',
                        style: TextStyle(fontSize: 18),
                      ),
                    ),
                  ],
                ),
                isSignedIn
                    ? TextButton(onPressed: signOut, child: Text('Sign Out'))
                    : TextButton(onPressed: signIn, child: Text('Sign In')),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
