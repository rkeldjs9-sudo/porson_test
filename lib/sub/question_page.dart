import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../detail/detail_page.dart';
import 'package:firebase_analytics/firebase_analytics.dart';

class QuestionPage extends StatefulWidget {
  final Map<String, dynamic> question;
  const QuestionPage({super.key, required this.question});

  @override
  State<StatefulWidget> createState() {
    return _QuestionPage();
  }
}

class _QuestionPage extends State<QuestionPage> {
  String title = '로딩 중...';
  int? selectedOption;

  Map<String, dynamic> detailQuestion = {};
  String fileName = '';

  @override
  void initState() {
    super.initState();
    fileName = widget.question['file'] as String;
    loadDetailQuestion();
  }

  void loadDetailQuestion() async {
    try {
      final String jsonString = await rootBundle.loadString('res/api/$fileName.json');
      detailQuestion = jsonDecode(jsonString);
      setState(() {
        title = detailQuestion['title'] as String;
      });
    } catch (e) {
      print('Error loading detail question ($fileName.json): $e');
      setState(() {
        title = '오류 발생';
        detailQuestion = {'question': '데이터 파일을 찾을 수 없습니다: $fileName.json', 'selects': [], 'answer': []};
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (detailQuestion.isEmpty || detailQuestion['question'] == null) {
      return Scaffold(
        appBar: AppBar(title: Text(title), elevation: 0),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(title),
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(25.0),
              decoration: BoxDecoration(
                color: Colors.teal.shade50,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: Colors.teal.shade300, width: 1.5),
              ),
              child: Text(
                detailQuestion['question'] as String,
                textAlign: TextAlign.center,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal.shade900
                ),
              ),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: (detailQuestion['selects'] as List<dynamic>).length,
                itemBuilder: (context, index) {
                  return Card(
                    elevation: 0.5,
                    margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 0),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    child: RadioListTile<int>(
                      title: Text(
                        detailQuestion['selects'][index] as String,
                        style: TextStyle(
                          fontWeight: selectedOption == index ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      value: index,
                      groupValue: selectedOption,
                      activeColor: Theme.of(context).primaryColor,
                      onChanged: (int? value) {
                        setState(() {
                          selectedOption = value;
                        });
                      },
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 55),
                  backgroundColor: selectedOption == null
                      ? Colors.grey.shade400
                      : Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                  textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                onPressed: selectedOption == null
                    ? null
                    : () async {
                  try {
                    await FirebaseAnalytics.instance.logEvent(
                      name: "personal_select",
                      parameters: {
                        "test_name": title,
                        "select": selectedOption ?? 0,
                      },
                    );
                    await Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => DetailPage(
                          answer: detailQuestion['answer'][selectedOption],
                          question: detailQuestion['question'],
                        ),
                      ),
                    );
                  } catch (e) {
                    print('Failed to log event: $e');
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
                },
                child: const Text('성격 보기'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}