import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the phone's maps app searching for veterinary clinics near the user's
/// current location. No API key and no location permission is needed in CatoCare.
Future<void> openNearbyVets(BuildContext context) async {
  final geo = Uri.parse('geo:0,0?q=veterinary+clinic');
  final web = Uri.parse('https://www.google.com/maps/search/veterinary+clinic+near+me');
  var ok = false;
  try {
    ok = await launchUrl(geo, mode: LaunchMode.externalApplication);
  } catch (_) {}
  if (!ok) {
    try {
      ok = await launchUrl(web, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }
  if (!ok && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open a maps app.')));
  }
}
