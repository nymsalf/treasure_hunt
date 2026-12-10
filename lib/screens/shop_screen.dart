import 'package:flutter/material.dart';
import '../data/game_data.dart';
import '../models/avatar_model.dart';
import '../services/audio_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/avatar_portrait.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopItem {
  final String name;
  final String desc;
  final int price;
  final IconData icon;
  final int Function(Inventory) owned;
  final void Function(Inventory) add;
  const _ShopItem(this.name, this.desc, this.price, this.icon, this.owned, this.add);
}

class _ShopScreenState extends State<ShopScreen> {
  static const int _avatarPrice = 300;

  int _coins = 0;
  Inventory _inv = Inventory();
  List<String> _owned = [];
  bool _loading = true;

  final List<_ShopItem> _items = [
    _ShopItem('Waktu +10 detik', 'Tambah waktu saat di tengah soal.', 40,
        Icons.hourglass_bottom, (i) => i.extraTime, (i) => i.extraTime++),
    _ShopItem('Petunjuk', 'Buka petunjuk tanpa bayar koin di pos.', 30,
        Icons.lightbulb, (i) => i.hint, (i) => i.hint++),
    _ShopItem('Lewati Soal', 'Langsung lolos pos (hanya 1 bintang, tanpa koin).', 120,
        Icons.skip_next, (i) => i.skip, (i) => i.skip++),
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await StorageService.loadGameState();
    if (!mounted) return;
    setState(() {
      _coins = data.coins;
      _inv = data.inventory;
      _owned = List.of(data.owned);
      _loading = false;
    });
  }

  bool _canPay(int price) {
    if (_coins >= price) return true;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Koin tidak cukup!')),
    );
    return false;
  }

  Future<void> _buy(_ShopItem item) async {
    if (!_canPay(item.price)) return;
    AudioService.sfx('coin');
    setState(() {
      _coins -= item.price;
      item.add(_inv);
    });
    await StorageService.setCoins(_coins);
    await StorageService.saveInventory(_inv);
  }

  Future<void> _buyAvatar(AvatarModel a) async {
    if (!_canPay(_avatarPrice)) return;
    AudioService.sfx('coin');
    setState(() {
      _coins -= _avatarPrice;
      _owned.add(a.id);
    });
    await StorageService.setCoins(_coins);
    await StorageService.addOwnedAvatar(a.id);
    if (_owned.length >= 3) {
      await StorageService.unlockAchievements(['collector']);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locked = GameData.avatars.where((a) => !_owned.contains(a.id)).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('TOKO PERLENGKAPAN')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.darkBrown,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.monetization_on, color: AppColors.gold),
                      const SizedBox(width: 8),
                      Text('$_coins Koin',
                          style: const TextStyle(
                              color: AppColors.gold,
                              fontWeight: FontWeight.bold,
                              fontSize: 18)),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                ..._items.map((item) => Card(
                      color: AppColors.paper,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                        side: const BorderSide(color: AppColors.brown, width: 1.5),
                      ),
                      child: ListTile(
                        leading: Icon(item.icon, color: AppColors.orange, size: 30),
                        title: Text(item.name,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${item.desc}\nDimiliki: ${item.owned(_inv)}'),
                        isThreeLine: true,
                        trailing: ElevatedButton(
                          onPressed: () => _buy(item),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.orange,
                            foregroundColor: Colors.white,
                          ),
                          child: Text('${item.price}'),
                        ),
                      ),
                    )),
                const Padding(
                  padding: EdgeInsets.fromLTRB(4, 16, 4, 6),
                  child: Text('Avatar Baru',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                if (locked.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(8),
                    child: Text('Semua avatar sudah kamu miliki!'),
                  ),
                ...locked.map((a) => Card(
                      color: AppColors.paper,
                      child: ListTile(
                        leading: AvatarPortrait(
                          type: a.visualType,
                          primaryColor: a.primaryColor,
                          accentColor: a.accentColor,
                          size: 44,
                        ),
                        title: Text(a.name,
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text('${a.skillName}: ${a.skillDescription}'),
                        isThreeLine: true,
                        trailing: ElevatedButton(
                          onPressed: () => _buyAvatar(a),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.orange,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('$_avatarPrice'),
                        ),
                      ),
                    )),
              ],
            ),
    );
  }
}
