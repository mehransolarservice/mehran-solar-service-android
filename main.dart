import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'lib/staff_portal.dart';

const site = 'https://mehransolarservice.com';
const api = '$site/wp-json/wp/v2';
const phone = '03029533395';
const whatsapp = 'https://wa.me/923029533395';
const maps = 'https://maps.app.goo.gl/cMjtEdW3bNsvLGU79';
const workshopPhoto = '$site/wp-content/uploads/2026/11/IMG-20261017-WA0022-1.jpg';

const navy = Color(0xFF102B46);
const solarGold = Color(0xFFFFB928);
const pale = Color(0xFFF4F7FA);

Future<void> openLink(String value) async {
  final uri = Uri.parse(value);
  // Android package visibility can make canLaunchUrl return false even when
  // the browser/phone app is installed. Launch directly instead.
  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    debugPrint('Could not open link: $value');
  }
}

class WpItem {
  final int id;
  final String title;
  final String excerpt;
  final String content;
  final String link;
  final String image;

  WpItem({
    required this.id,
    required this.title,
    required this.excerpt,
    required this.content,
    required this.link,
    this.image = '',
  });

  factory WpItem.fromJson(Map<String, dynamic> j) {
    String plain(dynamic v) {
      if (v is Map) return (v['rendered'] ?? '').toString();
      return (v ?? '').toString();
    }

    String image = '';
    final embedded = j['_embedded'];
    if (embedded is Map && embedded['wp:featuredmedia'] is List) {
      final media = embedded['wp:featuredmedia'] as List;
      if (media.isNotEmpty && media.first is Map) {
        image = (media.first['source_url'] ?? '').toString();
      }
    }

    return WpItem(
      id: (j['id'] as num?)?.toInt() ?? 0,
      title: plain(j['title']),
      excerpt: plain(j['excerpt']),
      content: plain(j['content']),
      link: (j['link'] ?? site).toString(),
      image: image,
    );
  }
}

class WpService {
  Future<List<WpItem>> getItems(String type) async {
    final uri = Uri.parse('$api/$type?per_page=50&_embed=1');
    final response = await http.get(uri).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('Website se data load nahi ho saka (${response.statusCode}).');
    }
    final data = jsonDecode(response.body);
    if (data is! List) throw Exception('Website ka response samajh nahi aaya.');
    return data
        .whereType<Map<String, dynamic>>()
        .map(WpItem.fromJson)
        .toList();
  }
}

void main() => runApp(const MehranApp());

class MehranApp extends StatelessWidget {
  const MehranApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mehran Solar Service',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF3F6FA),
        colorScheme: ColorScheme.fromSeed(seedColor: navy, primary: navy, secondary: solarGold),
        appBarTheme: const AppBarTheme(
          backgroundColor: navy,
          foregroundColor: Colors.white,
          centerTitle: false,
          titleTextStyle: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: Colors.white),
        ),
        cardTheme: CardThemeData(
          color: Colors.white, elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          margin: const EdgeInsets.only(bottom: 12),
        ),
        fontFamily: 'Roboto',
      ),
      home: const MainShell(),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int index = 0;
  final pages = const [HomeTab(), PagesTab(), ServicesTab(), ArticlesTab(), ContactTab(), StaffPortalTab()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: (v) => setState(() => index = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Pages'),
          NavigationDestination(icon: Icon(Icons.handyman_outlined), selectedIcon: Icon(Icons.handyman), label: 'Services'),
          NavigationDestination(icon: Icon(Icons.article_outlined), selectedIcon: Icon(Icons.article), label: 'Blog'),
          NavigationDestination(icon: Icon(Icons.call_outlined), selectedIcon: Icon(Icons.call), label: 'Contact'),
          NavigationDestination(icon: Icon(Icons.admin_panel_settings_outlined), selectedIcon: Icon(Icons.admin_panel_settings), label: 'Staff'),
        ],
      ),
    );
  }
}

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverAppBar(
          pinned: true,
          expandedHeight: 250,
          backgroundColor: navy,
          title: const Text('Mehran Solar Service', style: TextStyle(fontWeight: FontWeight.w800)),
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(fit: StackFit.expand, children: [
              Image.network(workshopPhoto, fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(color: navy)),
              Container(color: navy.withOpacity(.72)),
              SafeArea(child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 68, 22, 20),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Icon(Icons.solar_power, color: solarGold, size: 48),
                  const Spacer(),
                  const Text('Reliable Solar & Inverter Solutions',
                    style: TextStyle(color: Colors.white, fontSize: 25, height: 1.15, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 7),
                  const Text('Inverter repair, VFD service aur solar installation in Hyderabad.',
                    style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.4)),
                ]),
              )),
            ]),
          ),
        ),
        SliverToBoxAdapter(child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: _ActionCard(icon: Icons.chat, title: 'WhatsApp', onTap: () => openLink(whatsapp))),
              const SizedBox(width: 10),
              Expanded(child: _ActionCard(icon: Icons.call, title: 'Call Now', onTap: () => openLink('tel:$phone'))),
            ]),
            const SizedBox(height: 22),
            const Text('Our Services', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: navy)),
            const SizedBox(height: 10),
            const ServiceTile(icon: Icons.memory, title: 'Solar Inverter Repair', detail: 'PCB-level diagnosis and repair for supported inverter brands.'),
            const ServiceTile(icon: Icons.solar_power, title: 'Solar System Installation', detail: 'On-grid, off-grid and hybrid system installation.'),
            const ServiceTile(icon: Icons.electrical_services, title: 'VFD Repair', detail: 'Industrial drive diagnosis and electronic repair.'),
            const ServiceTile(icon: Icons.fact_check, title: 'Inspection & Maintenance', detail: 'System inspection, troubleshooting and technical support.'),
            const SizedBox(height: 18),
            const Text('Latest from our website', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: navy)),
            const SizedBox(height: 8),
            const LatestPosts(),
            const SizedBox(height: 20),
            Card(color: navy, child: ListTile(
              title: const Text('Visit our workshop', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              subtitle: const Text('Naseem Nagar Road, Sheedi Goth, Phase-2 Block-B, Qasimabad, Hyderabad',
                style: TextStyle(color: Colors.white70)),
              trailing: const Icon(Icons.directions, color: solarGold),
              onTap: () => openLink(maps),
            )),
          ]),
        )),
      ],
    );
  }
}

class LatestPosts extends StatefulWidget {
  const LatestPosts({super.key});
  @override
  State<LatestPosts> createState() => _LatestPostsState();
}
class _LatestPostsState extends State<LatestPosts> {
  late Future<List<WpItem>> future;
  @override
  void initState() { super.initState(); future = WpService().getItems('posts'); }
  @override
  Widget build(BuildContext context) => FutureBuilder<List<WpItem>>(
    future: future,
    builder: (context, snap) {
      if (snap.connectionState == ConnectionState.waiting) return const LinearProgressIndicator();
      if (snap.hasError) return Text('Articles load nahi ho sake. ${snap.error}', style: const TextStyle(color: Colors.black54));
      return Column(children: snap.data!.take(3).map((p) => Card(
        child: ListTile(
          leading: const Icon(Icons.article, color: navy),
          title: Text(p.title, maxLines: 2, overflow: TextOverflow.ellipsis),
          trailing: const Icon(Icons.open_in_new),
          onTap: () => openLink(p.link),
        ),
      )).toList());
    },
  );
}


class PagesTab extends StatefulWidget {
  const PagesTab({super.key});
  @override
  State<PagesTab> createState() => _PagesTabState();
}
class _PagesTabState extends State<PagesTab> {
  late Future<List<WpItem>> future;
  @override
  void initState() { super.initState(); future = WpService().getItems('pages'); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Website Pages')),
    body: FutureBuilder<List<WpItem>>(
      future: future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snap.hasError) return ErrorView(message: snap.error.toString(), retry: () => setState(() => future = WpService().getItems('pages')));
        final items = (snap.data ?? []).where((p) => p.title.trim().isNotEmpty).toList();
        if (items.isEmpty) return const Center(child: Text('Website pages available nahi hain.'));
        return ListView.builder(
          padding: const EdgeInsets.all(14),
          itemCount: items.length,
          itemBuilder: (context, i) => Card(child: ListTile(
            leading: const Icon(Icons.web, color: navy),
            title: Text(items[i].title, maxLines: 2, overflow: TextOverflow.ellipsis),
            trailing: const Icon(Icons.open_in_new),
            onTap: () => openLink(items[i].link),
          )),
        );
      },
    ),
  );
}

class ServicesTab extends StatelessWidget {
  const ServicesTab({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Our Services')),
    body: ListView(padding: const EdgeInsets.all(16), children: const [
      ServiceTile(icon: Icons.memory, title: 'Solar Inverter Repair', detail: 'Hybrid, on-grid and off-grid inverter fault diagnosis, PCB repair and component replacement.'),
      ServiceTile(icon: Icons.solar_power, title: 'Solar Installation', detail: 'Solar system installation and technical assessment.'),
      ServiceTile(icon: Icons.electrical_services, title: 'VFD Repair', detail: 'Three-phase VFD diagnosis, PCB-level repair and testing.'),
      ServiceTile(icon: Icons.battery_charging_full, title: 'Battery & BMS Support', detail: 'Battery and BMS inspection and supported repair services. Lithium battery repair is not offered.'),
      ServiceTile(icon: Icons.tune, title: 'Charge Controller', detail: 'Charge controller troubleshooting and repair.'),
      ServiceTile(icon: Icons.fact_check, title: 'Inspection & Maintenance', detail: 'System inspection, fault diagnostics and technical guidance.'),
    ]),
  );
}

class ArticlesTab extends StatefulWidget {
  const ArticlesTab({super.key});
  @override
  State<ArticlesTab> createState() => _ArticlesTabState();
}
class _ArticlesTabState extends State<ArticlesTab> {
  late Future<List<WpItem>> future;
  @override
  void initState() { super.initState(); future = WpService().getItems('posts'); }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Articles & Guides')),
    body: FutureBuilder<List<WpItem>>(
      future: future,
      builder: (context, snap) {
        if (snap.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snap.hasError) return ErrorView(message: snap.error.toString(), retry: () => setState(() => future = WpService().getItems('posts')));
        final items = snap.data ?? [];
        if (items.isEmpty) return const Center(child: Text('Abhi koi article available nahi.'));
        return ListView.builder(
          padding: const EdgeInsets.all(14),
          itemCount: items.length,
          itemBuilder: (context, i) {
            final p = items[i];
            return Card(
              clipBehavior: Clip.antiAlias,
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (p.image.isNotEmpty) Image.network(p.image, height: 170, width: double.infinity, fit: BoxFit.cover),
                Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(p.title, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: navy)),
                  const SizedBox(height: 8),
                  Text(p.excerpt.replaceAll(RegExp(r'<[^>]*>'), ' ').replaceAll('&nbsp;', ' ').replaceAll('&amp;', '&'), maxLines: 4, overflow: TextOverflow.ellipsis),
                  TextButton.icon(onPressed: () => openLink(p.link), icon: const Icon(Icons.open_in_new), label: const Text('Read full article')),
                ])),
              ]),
            );
          },
        );
      },
    ),
  );
}

class ContactTab extends StatelessWidget {
  const ContactTab({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Contact Mehran Solar Service')),
    body: ListView(padding: const EdgeInsets.all(16), children: [
      const SizedBox(height: 12),
      const Center(child: Icon(Icons.solar_power, size: 76, color: navy)),
      const SizedBox(height: 14),
      const Text('Mehran Solar Service And Inverter Repairing Center', textAlign: TextAlign.center,
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: navy)),
      const SizedBox(height: 18),
      _ContactRow(icon: Icons.phone, title: 'Phone / WhatsApp', value: '0302-9533395', onTap: () => openLink(whatsapp)),
      _ContactRow(icon: Icons.location_on, title: 'Address', value: 'Naseem Nagar Road, Sheedi Goth, Phase-2 Block-B, Qasimabad, Hyderabad', onTap: () => openLink(maps)),
      _ContactRow(icon: Icons.language, title: 'Website', value: 'mehransolarservice.com', onTap: () => openLink(site)),
      _ContactRow(icon: Icons.facebook, title: 'Facebook', value: 'Mehran Solar Service', onTap: () => openLink('https://www.facebook.com/mehransolarservice')),
      _ContactRow(icon: Icons.video_library, title: 'TikTok', value: '@mehran_solar_service', onTap: () => openLink('https://tiktok.com/@mehran_solar_service')),
      const SizedBox(height: 10),
      const Card(child: Padding(padding: EdgeInsets.all(16), child: Text(
        'Working Hours\nMonday–Thursday: 9:00 AM – 11:00 PM\nFriday: 3:00 PM – 11:00 PM\nSaturday–Sunday: 9:00 AM – 11:00 PM',
        style: TextStyle(height: 1.7),
      ))),
    ]),
  );
}

class _ActionCard extends StatelessWidget {
  final IconData icon; final String title; final VoidCallback onTap;
  const _ActionCard({required this.icon, required this.title, required this.onTap});
  @override
  Widget build(BuildContext context) => Card(child: InkWell(onTap: onTap, borderRadius: BorderRadius.circular(14),
    child: Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Row(mainAxisAlignment: MainAxisAlignment.center,
      children: [Icon(icon, color: navy), const SizedBox(width: 8), Text(title, style: const TextStyle(fontWeight: FontWeight.bold))]))));
}

class ServiceTile extends StatelessWidget {
  final IconData icon; final String title; final String detail;
  const ServiceTile({super.key, required this.icon, required this.title, required this.detail});
  @override
  Widget build(BuildContext context) => Card(
    child: ListTile(
      contentPadding: const EdgeInsets.all(14),
      leading: CircleAvatar(backgroundColor: solarGold.withOpacity(.2), child: Icon(icon, color: navy)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: navy)),
      subtitle: Padding(padding: const EdgeInsets.only(top: 5), child: Text(detail)),
    ),
  );
}

class _ContactRow extends StatelessWidget {
  final IconData icon; final String title; final String value; final VoidCallback onTap;
  const _ContactRow({required this.icon, required this.title, required this.value, required this.onTap});
  @override
  Widget build(BuildContext context) => Card(child: ListTile(
    leading: Icon(icon, color: navy), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
    subtitle: Text(value), trailing: const Icon(Icons.chevron_right), onTap: onTap,
  ));
}

class ErrorView extends StatelessWidget {
  final String message; final VoidCallback retry;
  const ErrorView({super.key, required this.message, required this.retry});
  @override
  Widget build(BuildContext context) => Center(child: Padding(padding: const EdgeInsets.all(24),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.cloud_off, size: 44, color: navy),
      const SizedBox(height: 10), Text(message, textAlign: TextAlign.center),
      const SizedBox(height: 12), FilledButton(onPressed: retry, child: const Text('Try again')),
    ]),
  ));
}
