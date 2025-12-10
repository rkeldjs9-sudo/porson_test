import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';

class DetailPage extends StatefulWidget {
  final String question;
  final String answer;

  const DetailPage({
    super.key,
    required this.answer,
    required this.question,
  });

  @override
  State<StatefulWidget> createState() {
    return _DetailPage();
  }
}

class _DetailPage extends State<DetailPage> {
  // 🚨 GlobalKey: RepaintBoundary를 식별하는 키 (커스텀 로직용)
  final GlobalKey _globalKey = GlobalKey();

  void _onShare() async {
    final String text =
        "💬 질문: ${widget.question}\n\n"
        "👉 나의 결과는:\n"
        "\"${widget.answer}\"\n\n"
        "나의 성향은 무엇일까요? 지금 바로 테스트해보세요!";
    await Share.shareWithResult(text);
  }

  // 🚨 이미지 저장 함수 (Flutter 기본 RepaintBoundary 로직 사용)
  void _saveImage() async {
    // 1. 저장소 권한 확인 및 요청
    if (await Permission.storage.request().isGranted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('결과 이미지를 저장하는 중...')),
      );

      try {
        // 2. RepaintBoundary에서 RenderRepaintBoundary 객체 획득
        RenderRepaintBoundary boundary = _globalKey.currentContext!.findRenderObject() as RenderRepaintBoundary;

        // 3. RenderRepaintBoundary를 ui.Image로 변환
        ui.Image image = await boundary.toImage(pixelRatio: 3.0); // 3.0: 고화질 캡처

        // 4. ui.Image를 ByteData로 변환
        ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);

        // 5. ByteData를 Uint8List로 변환
        if (byteData != null) {
          Uint8List pngBytes = byteData.buffer.asUint8List();

          // 6. 파일 저장 경로 설정 및 파일 쓰기
          final directory = await getApplicationDocumentsDirectory(); // 외부 저장소 대신 앱 내부 문서 경로 사용 (권한 문제 회피)
          final fileName = 'result_${DateTime.now().millisecondsSinceEpoch}.png';
          final path = '${directory.path}/$fileName';
          final file = File(path);

          await file.writeAsBytes(pngBytes);

          // 7. 사용자에게 알림
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('결과 이미지가 성공적으로 저장되었습니다!')),
          );

        } else {
          throw Exception("ByteData 변환 실패");
        }
      } catch (e) {
        print("Image capture failed: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('이미지 저장 중 오류 발생: $e')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('이미지 저장을 위해 저장소 권한이 필요합니다.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // 🚨 캡처할 위젯을 RepaintBoundary로 감싸고 GlobalKey 연결
              RepaintBoundary(
                key: _globalKey, // 🚨 GlobalKey 연결
                child: Container(
                  color: Colors.white, // 캡처 배경색 설정 (필수!)
                  padding: const EdgeInsets.all(10),
                  child: Column(
                    children: [
                      Text(
                        '질문: ${widget.question}',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16, color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 30),
                      Container(
                        padding: const EdgeInsets.all(30),
                        decoration: BoxDecoration(
                            color: Colors.teal.shade50,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.teal.shade300, width: 2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 10,
                                offset: const Offset(0, 5),
                              )
                            ]
                        ),
                        child: Text(
                          widget.answer,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: Colors.teal.shade900,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 50),

              // 이미지 저장 버튼
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(200, 50),
                  backgroundColor: Colors.blueGrey.shade700,
                  foregroundColor: Colors.white,
                  elevation: 5,
                ),
                onPressed: _saveImage,
                icon: const Icon(Icons.download),
                label: const Text('결과 이미지 저장', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 15),

              // 공유하기 버튼 (기존 유지)
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(200, 50),
                  backgroundColor: const Color(0xFFFAE100),
                  foregroundColor: Colors.black87,
                  elevation: 5,
                ),
                onPressed: _onShare,
                icon: const Icon(Icons.share),
                label: const Text('결과 카카오톡 공유하기', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 15),

              // 돌아가기 버튼 (기존 유지)
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(200, 50),
                  backgroundColor: Colors.teal.shade700,
                  foregroundColor: Colors.white,
                  elevation: 5,
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: const Text('돌아가기', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}