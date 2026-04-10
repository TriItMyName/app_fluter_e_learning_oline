import 'package:flutter/material.dart';
import 'package:app_fluter_e_learning_oline/theme/color.dart';
import 'package:app_fluter_e_learning_oline/utils/data.dart' as appdata;
import 'package:app_fluter_e_learning_oline/widgets/custom_image.dart';
import 'package:app_fluter_e_learning_oline/widgets/setting_box.dart';
import 'package:app_fluter_e_learning_oline/widgets/setting_item.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:app_fluter_e_learning_oline/pages/cart_page.dart';
import 'login.dart';
import 'package:app_fluter_e_learning_oline/utils/purchased_store.dart';

class AccountPage extends StatefulWidget {
  const AccountPage({Key? key}) : super(key: key);

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  final _secureStorage = const FlutterSecureStorage();

  Future<void> _logout() async {
    // 1. Hiển thị hộp thoại xác nhận
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Đăng xuất'),
        content: const Text('Bạn có chắc chắn muốn đăng xuất không?'),
        actions: [
          TextButton(
            child: const Text('Hủy'),
            onPressed: () => Navigator.of(ctx).pop(false),
          ),
          TextButton(
            child: const Text('Đăng xuất'),
            onPressed: () => Navigator.of(ctx).pop(true),
          ),
        ],
      ),
    );

    if (shouldLogout != true) return;

    // 2. Thực hiện các thao tác dọn dẹp
    await _secureStorage.delete(key: 'token');
    await appdata.clearProfile();
    // Quan trọng: Thông báo cho PurchasedStore rằng người dùng đã đăng xuất
    await PurchasedStore.I.switchUser(null);

    // 3. Điều hướng về trang đăng nhập
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar(
          backgroundColor: AppColor.appBgColor,
          pinned: true,
          snap: true,
          floating: true,
          title: _buildHeader(),
        ),
        SliverToBoxAdapter(child: _buildBody()),
      ],
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: const [
        Text(
          "Account",
          style: TextStyle(
            color: AppColor.textColor,
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildBody() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        children: [
          _buildProfile(),
          const SizedBox(height: 20),
          _buildSection1(),
          const SizedBox(height: 20),
          _buildSection2(),
          const SizedBox(height: 20),
          _buildSection3(),
        ],
      ),
    );
  }

  Widget _buildProfile() {
    final raw = appdata.profile["image"];
    final image = (raw == null) ? '' : raw.toString().trim();
    final name = (appdata.profile["name"] ?? 'Guest').toString();

    ImageProvider avatarProvider;
    if (image.isEmpty) {
      avatarProvider = const AssetImage('assets/image/icon_user.png');
    } else if (image.startsWith('http://') || image.startsWith('https://')) {
      avatarProvider = NetworkImage(image);
    } else {
      avatarProvider = AssetImage(image);
    }

    return Column(
      children: [
        CircleAvatar(
          radius: 35,
          backgroundColor: Colors.transparent,
          backgroundImage: avatarProvider,
        ),
        const SizedBox(height: 10),
        Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildSection1() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        color: AppColor.cardColor,
        boxShadow: [BoxShadow(color: AppColor.shadowColor.withAlpha(26), spreadRadius: 1, blurRadius: 1, offset: const Offset(0, 1))],
      ),
      child: Column(
        children: [
          SettingItem(
            title: 'Giỏ hàng',
            leadingIcon: 'assets/icons/bag.svg',
            bgIconColor: AppColor.orange,
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CartPage())),
          ),
          SettingItem(
            title: "Bookmark",
            leadingIcon: "assets/icons/bookmark.svg",
            bgIconColor: AppColor.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildSection2() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        color: AppColor.cardColor,
        boxShadow: [BoxShadow(color: AppColor.shadowColor.withAlpha(26), spreadRadius: 1, blurRadius: 1, offset: const Offset(0, 1))],
      ),
      child: Column(
        children: [
          SettingItem(title: "Notification", leadingIcon: "assets/icons/bell.svg", bgIconColor: AppColor.purple),
          Padding(padding: const EdgeInsets.only(left: 45), child: Divider(height: 0, color: Colors.grey.withAlpha(204))),
          SettingItem(title: "Privacy", leadingIcon: "assets/icons/shield.svg", bgIconColor: AppColor.orange),
        ],
      ),
    );
  }

  Widget _buildSection3() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        color: AppColor.cardColor,
        boxShadow: [BoxShadow(color: AppColor.shadowColor.withAlpha(26), spreadRadius: 1, blurRadius: 1, offset: const Offset(0, 1))],
      ),
      child: SettingItem(
        title: "Log Out",
        leadingIcon: "assets/icons/logout.svg",
        bgIconColor: AppColor.darker,
        onTap: _logout, // Gọi hàm _logout
      ),
    );
  }
}
