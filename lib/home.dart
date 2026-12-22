import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'clouds.dart';
import 'disease_images.dart';
import 'disease_info.dart';
import 'guide.dart';
import 'scan.dart';
import 'theme.dart';
import 'vet.dart';

typedef OpenInfo = void Function([String? highlight]);

// ---------------------------------------------------------------- SHELL (bottom bar)

class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int tab = 0;
  String? hl;
  int stamp = 0;

  void _openInfo([String? highlight]) => setState(() {
        tab = 1;
        hl = highlight;
        stamp++;
      });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: tab, children: [
        HomeTab(onOpenInfo: _openInfo),
        InfoTab(key: ValueKey(stamp), highlight: hl),
        const VetTab(),
      ]),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(border: Border(top: BorderSide(color: C.line))),
        child: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() {
            if (i == 1 && tab != 1) {
              hl = null;
              stamp++;
            }
            tab = i;
          }),
          destinations: const [
            NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
            NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'Info'),
            NavigationDestination(icon: Icon(Icons.location_on_outlined), selectedIcon: Icon(Icons.location_on), label: 'Vet'),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- HOME

class HomeTab extends StatelessWidget {
  final OpenInfo onOpenInfo;
  const HomeTab({super.key, required this.onOpenInfo});

  Future<void> _pick(BuildContext context, ImageSource src) async {
    final x = await ImagePicker().pickImage(source: src, maxWidth: 1600);
    if (x == null || !context.mounted) return;
    Navigator.push(context, MaterialPageRoute(builder: (_) => PreviewPage(file: File(x.path))));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const _HeroSection(),
        Padding(
          padding: const EdgeInsets.fromLTRB(kPad, 6, kPad, 24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(
                child: _BigTile(
                  title: 'Take Photo',
                  icon: Icons.photo_camera_outlined,
                  dark: true,
                  onTap: () => _pick(context, ImageSource.camera),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _BigTile(
                  title: 'Choose from\nGallery',
                  icon: Icons.image_outlined,
                  dark: false,
                  onTap: () => _pick(context, ImageSource.gallery),
                ),
              ),
            ]),
            const SizedBox(height: 14),
            Material(
              color: C.lavenderSoft,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius), side: const BorderSide(color: C.line)),
              child: InkWell(
                customBorder: RoundedRectangleBorder(borderRadius: BorderRadius.circular(kRadius)),
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GuidePage())),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(children: [
                    Icon(Icons.lightbulb_outline, color: C.purple, size: 22),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text('How to use CatoCare', style: T.title),
                        SizedBox(height: 2),
                        Text('Step-by-step guide and photo tips', style: T.small),
                      ]),
                    ),
                    Icon(Icons.chevron_right, color: C.deep),
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(children: [
              const Expanded(child: Text('Common Conditions', style: T.h2)),
              InkWell(
                onTap: () => onOpenInfo(),
                borderRadius: BorderRadius.circular(8),
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                  child: Row(children: [
                    Text('View All', style: TextStyle(color: C.purple, fontWeight: FontWeight.w700)),
                    Icon(Icons.chevron_right, color: C.purple, size: 20),
                  ]),
                ),
              ),
            ]),
            const SizedBox(height: 8),
            Row(children: [
              for (var i = 0; i < kDiseases.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: _ConditionCard(d: kDiseases[i], onTap: () => onOpenInfo(kDiseases[i].name))),
              ],
            ]),
            const SizedBox(height: 22),
            const CardBox(
              color: C.lavenderSoft,
              padding: EdgeInsets.all(14),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.info_outline, color: C.purple, size: 20),
                SizedBox(width: 10),
                Expanded(child: Text("Decision-support only. It does not replace a veterinarian's diagnosis.", style: T.small)),
              ]),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection();
  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    return SizedBox(
      height: 344 + top,
      width: double.infinity,
      child: Stack(children: [
        Positioned.fill(child: CustomPaint(painter: CloudBackPainter())),
        Positioned(right: -4, bottom: 16, child: Image.asset('assets/images/cat_hero.png', width: 196, fit: BoxFit.contain)),
        Positioned.fill(child: CustomPaint(painter: CloudFrontPainter())),
        Positioned(
          top: top + 8,
          left: kPad - 4,
          child: Image.asset('assets/images/logo.png', height: 74, fit: BoxFit.contain),
        ),
        Positioned(
          left: kPad,
          top: top + 96,
          width: 175,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Healthy cats,\nhappier lives', style: T.h1.copyWith(fontSize: 26)),
            const SizedBox(height: 8),
            Text('Scan, detect and care for your feline friend.', style: T.body.copyWith(fontSize: 14, color: C.muted)),
          ]),
        ),
      ]),
    );
  }
}

class _BigTile extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool dark;
  final VoidCallback onTap;
  const _BigTile({required this.title, required this.icon, required this.dark, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final bg = dark ? C.deep : C.lavender;
    final fg = dark ? C.cream : C.deep;
    final chipBg = dark ? C.lilac : C.deep;
    final chipFg = dark ? C.deep : C.cream;
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(kRadius + 2),
      child: InkWell(
        borderRadius: BorderRadius.circular(kRadius + 2),
        onTap: onTap,
        child: SizedBox(
          height: 98,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(icon, color: fg, size: 26),
              const Spacer(),
              Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Expanded(child: Text(title, style: TextStyle(color: fg, fontSize: 15, fontWeight: FontWeight.w800, height: 1.15))),
                Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(color: chipBg, shape: BoxShape.circle),
                  child: Icon(Icons.chevron_right, color: chipFg, size: 18),
                ),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}

class _ConditionCard extends StatelessWidget {
  final DiseaseInfo d;
  final VoidCallback onTap;
  const _ConditionCard({required this.d, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 112,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: C.line)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: Stack(fit: StackFit.expand, children: [
            DiseaseThumb(d.key),
            Positioned(
              left: 4,
              right: 4,
              bottom: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                decoration: BoxDecoration(color: C.surface, borderRadius: BorderRadius.circular(10)),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(d.icon, color: C.purple, size: 13),
                    const SizedBox(width: 3),
                    Text(d.name, style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: C.deep)),
                  ]),
                ),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- INFO TAB

class InfoTab extends StatelessWidget {
  final String? highlight;
  const InfoTab({super.key, this.highlight});
  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(kPad, 16, kPad, 4),
          child: Text('Disease Info', style: T.h1),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(kPad, 0, kPad, 8),
          child: Text('The four conditions CatoCare looks for, with example photos.', style: T.small),
        ),
        Expanded(child: DiseaseInfoBody(highlight: highlight)),
      ]),
    );
  }
}

// ---------------------------------------------------------------- VET TAB

class VetTab extends StatelessWidget {
  const VetTab({super.key});
  @override
  Widget build(BuildContext context) {
    Widget bullet(String t) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Padding(padding: EdgeInsets.only(top: 2), child: Icon(Icons.check_circle_outline, color: C.purple, size: 18)),
            const SizedBox(width: 10),
            Expanded(child: Text(t, style: T.body.copyWith(fontSize: 14.5))),
          ]),
        );
    return SafeArea(
      child: ListView(padding: const EdgeInsets.fromLTRB(kPad, 16, kPad, 24), children: [
        const Text('Nearby Vet', style: T.h1),
        const SizedBox(height: 4),
        const Text('Find a veterinary clinic around your current location.', style: T.small),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: C.lavender, borderRadius: BorderRadius.circular(kRadius + 2)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(color: C.deep, borderRadius: BorderRadius.circular(12)),
              child: const Icon(Icons.location_on_outlined, color: C.cream, size: 26),
            ),
            const SizedBox(height: 14),
            const Text('Search in Maps', style: T.h2),
            const SizedBox(height: 6),
            Text('CatoCare opens your maps app and looks for veterinary clinics near you. Your location is not stored by CatoCare.', style: T.body.copyWith(fontSize: 14.5)),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => openNearbyVets(context),
              icon: const Icon(Icons.map_outlined),
              label: const Text('Search clinics near me'),
            ),
          ]),
        ),
        const SizedBox(height: 16),
        CardBox(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Before you go', style: T.title),
            bullet('Save the PDF report from the result screen and show it to the vet.'),
            bullet('Note when the problem started and whether your cat is scratching.'),
            bullet('Ask before visiting if the clinic accepts walk-ins.'),
          ]),
        ),
      ]),
    );
  }
}
