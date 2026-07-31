import 'package:flutter/material.dart';
import 'package:womensafteyhackfair/Dashboard/DashWidgets/Emergencies/AmbulanceEmergency.dart';
import 'package:womensafteyhackfair/Dashboard/DashWidgets/Emergencies/ArmyEmergency.dart';
import 'package:womensafteyhackfair/Dashboard/DashWidgets/Emergencies/FirebrigadeEmergency.dart';
import 'package:womensafteyhackfair/Dashboard/DashWidgets/Emergencies/PoliceEmergency.dart';

class Emergency extends StatelessWidget {
  const Emergency({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      height: 180,
      child: ListView(
        physics: const BouncingScrollPhysics(),
        scrollDirection: Axis.horizontal,
        children: const [
          PoliceEmergency(),
          AmbulanceEmergency(),
          FireEmergency(),
          ArmyEmergency()
        ],
      ),
    );
  }
}