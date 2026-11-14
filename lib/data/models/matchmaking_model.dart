import 'package:flutter/material.dart';

class MatchmakingModel {
  final String challengeId;
  final String hostCaptain;
  final String hostTeam;
  final String turfName;
  final String turfLocation;
  final DateTime date;
  final String timeSlot;
  final String format; // '5v5', '6v6', '7v7'
  final String skillLevel; // 'Casual', 'Intermediate', 'Competitive'
  final String requestType; // 'Need Opponent Team', 'Need 2 Extra Players', 'Need Goalkeeper'
  final String contactWhatsApp;
  final int entryFeeShare;
  final int filledSpots;
  final int totalSpots;
  final String teamRecord;
  final Color badgeColor;
  final bool isVerifiedCaptain;

  const MatchmakingModel({
    required this.challengeId,
    required this.hostCaptain,
    required this.hostTeam,
    required this.turfName,
    required this.turfLocation,
    required this.date,
    required this.timeSlot,
    required this.format,
    required this.skillLevel,
    required this.requestType,
    required this.contactWhatsApp,
    this.entryFeeShare = 150,
    this.filledSpots = 5,
    this.totalSpots = 6,
    this.teamRecord = '9W - 2L',
    this.badgeColor = const Color(0xFF0E6838),
    this.isVerifiedCaptain = true,
  });
}
