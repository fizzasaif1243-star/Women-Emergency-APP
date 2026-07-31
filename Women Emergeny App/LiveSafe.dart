import 'package:flutter/material.dart';
import 'package:womensafteyhackfair/Dashboard/DashWidgets/LiveSafeSpots/BusStationCard.dart';
import 'package:womensafteyhackfair/Dashboard/DashWidgets/LiveSafeSpots/HospitalCard.dart';
import 'package:womensafteyhackfair/Dashboard/DashWidgets/LiveSafeSpots/PharmacyCard.dart';
import 'package:womensafteyhackfair/Dashboard/DashWidgets/LiveSafeSpots/PoliceStationCard.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:fluttertoast/fluttertoast.dart';

class LiveSafe extends StatelessWidget {
  const LiveSafe({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 90,
      width: MediaQuery.of(context).size.width,
      child: ListView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          children: const [
            PoliceStationCard(openMapFunc: openMap),
            HospitalCard(openMapFunc: openMap),
            PharmacyCard(openMapFunc: openMap),
            BusStationCard(openMapFunc: openMap)
          ]),
    );
  }

  static Future<void> openMap(String location) async {
    String googleUrl =
        'https://www.google.com/maps/search/?api=1&query=$location';

    try {
      await launchUrl(Uri.parse(googleUrl), mode: LaunchMode.externalApplication);
    } catch (e) {
      print(e);
      Fluttertoast.showToast(
          msg: "Something went wrong! Call emergency numbers.");
    }
  }
}