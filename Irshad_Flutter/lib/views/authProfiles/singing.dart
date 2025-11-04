import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:my_irsad_template_last/contant.dart';
import 'package:my_irsad_template_last/services/ApiServices.dart';
import 'package:my_irsad_template_last/views/authProfiles/Otp.dart';

class SingIn extends StatefulWidget {
  const SingIn({super.key});

  @override
  State<SingIn> createState() => _SingInState();
}

class _SingInState extends State<SingIn> with SingleTickerProviderStateMixin {
  TextEditingController phoneController = TextEditingController();
  String selectedCountryCode = '10'; // default
  String verificationId = "";
  final List<String> countryCodes = ['10', '55', '77', '90', '99', '51'];
  var maskFormatter = MaskTextInputFormatter(
    mask: '###-##-##',
    filter: {"#": RegExp(r'[0-9]')},
    type: MaskAutoCompletionType.lazy,
  );
  var _formKey = GlobalKey<FormState>();
  late String erorCode = '';
  late AnimationController _controller;
  late Animation<Offset> _offsetAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 400),
    );

    _offsetAnimation = Tween<Offset>(
      begin: Offset(0, -4),
      end: Offset(0, 1),
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    phoneController.dispose();
    super.dispose();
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
              child: Padding(
                padding: const EdgeInsets.only(left: 15, right: 15),
                child: Form(
                  key: _formKey,
                  child: Stack(
                    children: [
                      if (erorCode.isNotEmpty)
                        Positioned(
                          top: 0,
                          right: 0,
                          left: 0,
                          child: SlideTransition(
                            position: _offsetAnimation,
                            child: Center(
                              child: Padding(
                                padding: EdgeInsetsGeometry.only(bottom: 50),
                                child: Container(
                                  padding: EdgeInsets.all(12),
                                  margin: EdgeInsets.symmetric(horizontal: 20),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    "Nömrəni düzgün daxil edin",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 150),
                          Text(
                            'Daxil ol',
                            style: TextStyle(
                              fontSize: 35,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 15),
                          Container(
                            height: 55,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              border: BoxBorder.all(
                                width: 1,
                                color: ConstantData.baseColor,
                              ),
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: EdgeInsets.only(top: 7, left: 15),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: selectedCountryCode,
                                      items: countryCodes
                                          .map<DropdownMenuItem<String>>((
                                            String value,
                                          ) {
                                            return DropdownMenuItem<String>(
                                              value: value,
                                              child: Text(value),
                                            );
                                          })
                                          .toList(),
                                      onChanged: (value) {
                                        setState(() {
                                          selectedCountryCode = value
                                              .toString();
                                        });
                                      },
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: 3,
                                  child: TextFormField(
                                    decoration: InputDecoration(
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: ConstantData
                                              .baseColor, // border rəngi sabit
                                          width: 1,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: ConstantData
                                              .baseColor, // eyni rəng
                                          width: 1,
                                        ),
                                      ),
                                      focusColor: ConstantData.baseColor,
                                    ),
                                    controller: phoneController,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [maskFormatter],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 20),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              color: Colors.green,
                            ),
                            height: 50,
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                elevation: 0,
                              ),

                              onPressed: () async {
                                singIn();
                              },
                              child: Text(
                                'Hesaba daxil ol',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> loginWithPhoneNumber(String phoneNumber) async {}

  void singIn() async {
    if (_formKey.currentState!.validate()) {
      var phoneNumber =
          '+994' +
          selectedCountryCode +
          phoneController.text.replaceAll('-', '');

      print('Phone: $phoneNumber');
      if (phoneNumber.length != 13) {
        setState(() {
          erorCode = 'Nömrəni düzgün daxil edin';
        });
        _controller.forward();
        Future.delayed(Duration(seconds: 2), () {
          _controller.reverse(); // 2 saniyə sonra geri qalxır
        });
        return null;
      } else {
        var succesRegister = await Apiservice.registerUser(phoneNumber);
        if (succesRegister != '') {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) =>
                  OtpScreen(phoneNumber: phoneNumber, otpCode: succesRegister),
            ),
          );
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text("Xəta baş verdi")));
        }
      }
    }
  }
}
