import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import '../sub/question_page.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_remote_config/firebase_remote_config.dart';
// import 'package:google_mobile_ads/google_mobile_ads.dart'; // 🚨 AdMob 제거

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<StatefulWidget> createState() {
    return _MainPage();
  }
}

class _MainPage extends State<MainPage> {
  final FirebaseRemoteConfig remoteConfig = FirebaseRemoteConfig.instance;

  String welcomeTitle = '';
  bool bannerUse = false;
  int itemHeight = 80;

  @override
  void initState() {
    super.initState();
    remoteConfigInit();
  }

  // 🚨 AdMob 변수 및 로드 함수 제거

  void remoteConfigInit() async {
    await remoteConfig.fetch();
    await remoteConfig.activate();
    welcomeTitle = remoteConfig.getString('welcome');
    bannerUse = remoteConfig.getBool('banner');
    itemHeight = remoteConfig.getInt('item_height');

    setState(() {});
  }

  // 🚨 로컬 list.json 파일에서 데이터를 로드하는 함수 유지
  Future<List<String>> loadAsset() async {
    try {
      final String jsonString = await rootBundle.loadString('res/api/list.json');
      final Map<String, dynamic> jsonMap = jsonDecode(jsonString);

      final List<dynamic> questions = jsonMap['questions'] as List<dynamic>;
      return questions.map((item) => jsonEncode(item)).toList();
    } catch (e) {
      print('Failed to load local list data: $e');
      return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(remoteConfig.getString('welcome')),
        elevation: 0,
      ),

      // 🚨 body가 다시 FutureBuilder를 직접 포함하도록 Column 구조 제거
      body: FutureBuilder<List<String>>(
        future: loadAsset(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                Map<String, dynamic> item = jsonDecode(snapshot.data![index]);

                return InkWell(
                  onTap: () async {
                    try {
                      await FirebaseAnalytics.instance.logEvent(
                        name: 'test_click',
                        parameters: {'test_name': item['title'].toString()},
                      );
                      Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => QuestionPage(question: item),
                      ));
                    } catch (e) {
                      print('Analytics log failed: $e');
                    }
                  },
                  child: Container(
                    height: itemHeight.toDouble(),
                    margin: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18.0),
                      border: Border.all(color: Colors.grey.shade200),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.15),
                          spreadRadius: 1,
                          blurRadius: 8,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                      child: Row(
                        children: [
                          const Icon(Icons.psychology_alt, color: Color(0xFF00695C), size: 30),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Text(
                              item['title'].toString(),
                              style: const TextStyle(
                                  fontSize: 19,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black87
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const Icon(Icons.arrow_forward_ios, size: 18, color: Colors.grey),
                        ],
                      ),
                    ),
                  ),
                );
              },
            );
          } else {
            return const Center(child: Text('테스트 데이터 파일을 확인하세요. (res/api/list.json)'));
          }
        },
      ),

      // FloatingActionButton 유지 (로컬 데이터 새로고침)
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.teal.shade700,
        foregroundColor: Colors.white,
        child: const Icon(Icons.refresh),
        onPressed: () {
          setState(() {});
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('로컬 데이터를 새로고침했습니다.')),
          );
        },
      ),
    );
  }
}