import 'package:flutter/material.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:my_irsad_template_last/main.dart';
import 'package:my_irsad_template_last/services/ApiServices.dart';

class OtpScreen extends StatefulWidget {
  final String phoneNumber;
  final String otpCode;
  const OtpScreen({
    required this.phoneNumber,
    required this.otpCode,
    super.key,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  final List<TextEditingController> controllers = List.generate(
    4,
    (index) => TextEditingController(),
  );
  bool isWarning = false;

  void checkOtp() async {
    String code = controllers.map((c) => c.text).join();
    if (code.length == 4) {
      if (code == widget.otpCode) {
        var token = await Apiservice.getTokenFromApi(
          widget.phoneNumber,
          widget.otpCode,
        );
        if (token != null) {
          Future.delayed(const Duration(seconds: 1), () {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const MyApp()),
              (Route<dynamic> route) => false,
            );
            print(token);
          });
        } else {
          setState(() {
            isWarning = true;
          });
          for (var c in controllers) {
            c.clear();
          }
          Future.delayed(const Duration(seconds: 2), () {
            if (mounted) {
              setState(() {
                isWarning = false;
              });
            }
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: Color(0xFF323744),
              leading: Padding(
                padding: const EdgeInsets.only(
                  top: 17.0,
                  left: 8.0,
                ), // yuxarı və soldan aralıq
                child: GestureDetector(
                  onTap: () {
                    Navigator.pop(context);
                  },
                  child: Container(
                    width: 40, // ikonun eni
                    height: 40, // ikonun hündürlüyü
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                    ),
                    child: Icon(
                      Icons.clear,
                      size: 24, // ikonun ölçüsü
                    ),
                  ),
                ),
              ),
              expandedHeight: 80,
              flexibleSpace: FlexibleSpaceBar(
                background: Image.asset(
                  'assets/images/irsadcover.jpg',
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Center(
                child: Column(
                  children: [
                    SizedBox(height: 100),
                    Text(
                      'Nömrəyə göndərilən kodu daxil edin',
                      style: TextStyle(fontSize: 16),
                    ),
                    Text(
                      '${widget.phoneNumber}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 40),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(4, (index) => buildOtpBox(index)),
                    ),
                    SizedBox(height: 30),
                    GestureDetector(
                      onTap: () {
                        Apiservice.registerUser(widget.phoneNumber);
                      },
                      child: RichText(
                        text: TextSpan(
                          text: 'Kod gəlmədi? ',
                          style: TextStyle(fontSize: 16, color: Colors.black),
                          children: [
                            TextSpan(
                              text: ' Yenidən göndər',
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildOtpBox(int index) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: SizedBox(
        width: 50,
        child: TextField(
          controller: controllers[index],
          maxLength: 1,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            counterText: "",
            filled: true, // arxa fonu aktiv et
            fillColor: isWarning
                ? Colors.red.shade100
                : Colors.grey.shade200, // 🔥
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide.none,
            ),
          ),
          onChanged: (value) {
            if (value.isNotEmpty && index < 3) {
              FocusScope.of(context).nextFocus();
            }
            if (index == 3) {
              checkOtp();
            }
          },
        ),
      ),
    );
  }
}
