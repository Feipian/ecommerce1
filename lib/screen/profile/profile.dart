import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:ecommerce/screen/profile/paymetMethods.dart';
import 'package:ecommerce/screen/profile/wishlist/wishlist.dart';
import 'package:ecommerce/screen/profile/seller/sellerDashboard.dart';
import 'package:ecommerce/screen/profile/seller/sellerDashboardWeb.dart';
import 'package:ecommerce/screen/profile/address/Address.dart';
import 'package:ecommerce/screen/profile/editProfile.dart';
import 'package:ecommerce/screen/profile/myOrders.dart';
import 'package:ecommerce/screen/profile/notification.dart';
import '../../auth/signInScreen.dart';
import '../../service/app_database.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:drift/drift.dart' as drift;

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final db = AppDatabase();

  String userName = "User";
  String userEmail = "No email";
  String userGender = "Male";
  String userRole = "buyer";
  String userUid = "";

  @override
  void initState() {
    super.initState();
    _loadUserInfo();
  }

  /// Load user info from SQLite
  Future<void> _loadUserInfo() async {
    // ✅ Replace this with your actual local auth system
    // Example: saved UID from login (use shared_preferences or SQLite)

    final fb.User? firebaseUser = fb.FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) return; // no user logged in
    final currentUid = firebaseUser.uid;

    final user = await db.getUserByUid(currentUid);
    if (user != null) {
      setState(() {
        userUid = user.firebaseUid;
        userName = user.displayName.isNotEmpty ? user.displayName : 'User';
        userEmail = user.email;
        userGender = user.gender.isNotEmpty ? user.gender : 'unknown';
        userRole = user.role.isNotEmpty ? user.role : 'buyer';
      });
    } else {
      debugPrint('⚠️ No user found with UID: $currentUid');
    }
  }

  /// Change role to seller in SQLite
  Future<void> _becomeSeller() async {
    if (userUid.isEmpty) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Become a Seller"),
        content: const Text(
          "Do you want to become a seller? You'll be able to add and manage your products.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Yes, continue"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await (db.update(db.users)
        ..where((tbl) => tbl.firebaseUid.equals(userUid)))
          .write(const UsersCompanion(role: drift.Value('seller')));

      setState(() => userRole = 'seller');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("🎉 You are now a seller!")),
      );
    }
  }

  /// Local logout — optional if not using Firebase
  Future<void> _logout(BuildContext context) async {
    // clear your local auth data here if needed (e.g., shared_preferences)
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) =>  SignInScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: const Text("My Profile"),
        backgroundColor: Colors.grey.shade100,
        elevation: 0.5,
        centerTitle: true,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            /// --- User Info Section ---
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: Colors.grey.shade100,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.grey.shade300,
                    child: FaIcon(
                      userGender == "Male"
                          ? FontAwesomeIcons.person
                          : FontAwesomeIcons.personDress,
                      size: 45,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          userEmail,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 6),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.edit, size: 16),
                          label: const Text("Edit Profile"),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Colors.black45),
                            foregroundColor: Colors.black87,
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            textStyle: const TextStyle(fontSize: 14),
                          ),
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => EditProfilePage(
                                  firebaseUid: userUid,
                                ),
                              ),
                            );

                            if (result != null) {
                              setState(() {
                                userName = result['displayname'];
                                userGender = result['gender'];
                              });

                              await (db.update(db.users)
                                ..where((tbl) => tbl.firebaseUid.equals(userUid)))
                                  .write(
                                UsersCompanion(
                                  displayName: drift.Value(userName),
                                  gender: drift.Value(userGender),
                                ),
                              );
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            /// --- Account Settings ---
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                "Account Settings",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),

            const SizedBox(height: 10),

            ListTile(
              leading: const Icon(Icons.shopping_bag_outlined,
                  color: Colors.black87),
              title: const Text("My Orders"),
              trailing: const Icon(Icons.arrow_forward_ios,
                  size: 16, color: Colors.black54),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const MyOrdersPage()),
                );
              },
            ),
            const Divider(thickness: 1, color: Colors.black12),

            ListTile(
              leading: const Icon(Icons.location_on_outlined,
                  color: Colors.black87),
              title: const Text("Saved Addresses"),
              trailing: const Icon(Icons.arrow_forward_ios,
                  size: 16, color: Colors.black54),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const Address()),
                );
              },
            ),
            const Divider(thickness: 1, color: Colors.black12),

            ListTile(
              leading:
              const Icon(Icons.credit_card_outlined, color: Colors.black87),
              title: const Text("Payment Methods"),
              trailing: const Icon(Icons.arrow_forward_ios,
                  size: 16, color: Colors.black54),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const PaymentMethodsPage()),
                );
              },
            ),
            const Divider(thickness: 1, color: Colors.black12),

            ListTile(
              leading:
              const Icon(Icons.favorite_border, color: Colors.black87),
              title: const Text("Wishlist / Favorites"),
              trailing: const Icon(Icons.arrow_forward_ios,
                  size: 16, color: Colors.black54),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const WishlistPage()),
                );
              },
            ),
            const Divider(thickness: 1, color: Colors.black12),

            ListTile(
              leading:
              const Icon(Icons.notifications_none, color: Colors.black87),
              title: const Text("Notifications"),
              trailing: const Icon(Icons.arrow_forward_ios,
                  size: 16, color: Colors.black54),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const NotificationsPage()),
                );
              },
            ),
            const Divider(thickness: 1, color: Colors.black12),

            ListTile(
              leading: const Icon(Icons.store_outlined, color: Colors.black87),
              title: Text(
                userRole == 'seller' ? "Manage My Store" : "Become a Seller",
                style: const TextStyle(color: Colors.black87),
              ),
              trailing: const Icon(Icons.arrow_forward_ios,
                  size: 16, color: Colors.black54),
              onTap: () {
                if (userRole == 'seller') {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Opening Seller Dashboard...")),
                  );
                  // You can uncomment this once your seller dashboard works:
                  // Navigator.push(
                  //   context,
                  //   MaterialPageRoute(
                  //     builder: (context) => kIsWeb
                  //         ? const SellerDashboardWeb()
                  //         : const SellerDashboard(),
                  //   ),
                  // );
                } else {
                  _becomeSeller();
                }
              },
            ),
            const Divider(thickness: 1, color: Colors.black12),

            const SizedBox(height: 30),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: OutlinedButton.icon(
                icon: const Icon(Icons.logout, color: Colors.black87, size: 18),
                label: const Text(
                  "Logout",
                  style: TextStyle(color: Colors.black87, fontSize: 16),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.black45),
                  foregroundColor: Colors.black87,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 20, vertical: 10),
                  minimumSize: const Size(double.infinity, 45),
                ),
                onPressed: () => _logout(context),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }
}
