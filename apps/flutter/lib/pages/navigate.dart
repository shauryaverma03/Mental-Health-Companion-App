import 'package:saathi/release_features.dart';
import 'package:flutter/material.dart';
import 'package:saathi/pages/breathe.dart'; //
import 'package:saathi/pages/cbt/disclaimer.dart'; //
import 'package:saathi/pages/chat_screen.dart'; //
import 'package:saathi/pages/community.dart'; //
import 'package:saathi/pages/dashboard.dart'; //
import 'package:saathi/pages/login.dart'; //
import 'package:saathi/pages/journal.dart'; //
import 'package:saathi/pages/meditation.dart'; //
import 'package:saathi/pages/mood.dart'; //
import 'package:saathi/pages/music_player.dart'; //
import 'package:saathi/pages/type.dart'; //
import 'package:saathi/widgets/basic_button.dart';
import 'package:saathi/pages/cards.dart'; //

class Navigate extends StatefulWidget {
  const Navigate({super.key});

  @override
  State<Navigate> createState() => _NavigateState();
}

class _NavigateState extends State<Navigate> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(16.0), // Padding around the container
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              BasicButton('Mood', onMood),
              BasicButton('Dashboard', onDash),
              BasicButton('Breathe', onBreathe),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              BasicButton('Type', onType),
              BasicButton('Journal', onJournal),
              if (enableChatAndCommunity) BasicButton('Community', onCommunity),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              BasicButton('Meditation', onMeditation),
              if (enableChatAndCommunity) BasicButton('Chat', onChat),
              BasicButton('Music', onMusic),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              BasicButton('Login', onLogin),
              BasicButton('Card', onCard),
              BasicButton('CBT', onCBT),
            ],
          ),
        ],
      ),
    );
  }

  void onMood() {
    Navigator.push(
        context, MaterialPageRoute(builder: (context) => MoodScreen()));
  }

  void onBreathe() {
    Navigator.push(
        context, MaterialPageRoute(builder: (context) => BreathingScreen()));
  }

  void onDash() {
    Navigator.push(
        context, MaterialPageRoute(builder: (context) => DashboardPage()));
  }

  void onType() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => Type()));
  }

  void onJournal() {
    Navigator.push(context, MaterialPageRoute(builder: (context) => Journal()));
  }

  void onCommunity() {
    Navigator.push(
        context, MaterialPageRoute(builder: (context) => CommunityPage()));
  }

  void onMeditation() {
    Navigator.push(
        context, MaterialPageRoute(builder: (context) => MeditationScreen()));
  }

  void onChat() {
    Navigator.push(
        context, MaterialPageRoute(builder: (context) => ChatScreen()));
  }

  void onMusic() {
    Navigator.push(
        context, MaterialPageRoute(builder: (context) => MusicPlayerPage()));
  }

  void onLogin() {
    Navigator.push(
        context, MaterialPageRoute(builder: (context) => LoginPage()));
  }

  void onCard() {
    Navigator.push(
        context, MaterialPageRoute(builder: (context) => FlashCard()));
  }

  void onCBT() {
    Navigator.push(
        context, MaterialPageRoute(builder: (context) => Disclaimer()));
  }
}
