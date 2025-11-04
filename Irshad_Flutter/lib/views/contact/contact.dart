import 'package:flutter/material.dart';
import '../../contant.dart';
import '../../services/ApiServices.dart';

class OrderPage extends StatefulWidget {
  const OrderPage({super.key});

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  TextEditingController _orderController = TextEditingController();
  bool isActive = false;
  bool isSending = false;
  void sendMessage() async {
    bool success = await Apiservice.sendContact(message: _orderController.text);

    if (success) {
      _orderController.clear();
      setState(() {
        isSending = true;
      });
    }
  }

  @override
  void initState() {
    super.initState();

    _orderController.addListener(() {
      setState(() {
        isActive = _orderController.text.trim().length > 4;
      });
    });
  }

  @override
  void dispose() {
    _orderController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        body: Column(
          children: [
            Container(
              child: Column(
                children: [
                  Padding(
                    padding: EdgeInsets.all(10),
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color.fromARGB(255, 218, 232, 239),
                            ),
                            child: Icon(Icons.arrow_back_ios_new, size: 17),
                          ),
                        ),
                        Container(
                          margin: EdgeInsets.only(left: 110),
                          child: Text(
                            'Təklif bildir',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 20),
                  isSending == false
                      ? (Container(
                          child: Column(
                            children: [
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                width: MediaQuery.of(context).size.width,
                                height: 150,
                                child: TextFormField(
                                  controller: _orderController,
                                  maxLines: 5,

                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(
                                      borderSide: BorderSide.none,
                                      borderRadius: BorderRadius.circular(10),
                                    ),

                                    filled: true,
                                    hintText: 'Təklifinizi qeyd edin',
                                    hintStyle: TextStyle(fontSize: 13),
                                    fillColor: ConstantData.baseColor,
                                  ),

                                  onChanged: (value) {},
                                  validator: (value) {
                                    if (value == null || value == '') {
                                      return 'Bos qala bilmez';
                                    } else
                                      return null;
                                  },
                                ),
                              ),
                              SizedBox(height: 20),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 12),
                                width: MediaQuery.of(context).size.width,
                                child: ElevatedButton(
                                  onPressed: () => {
                                    isActive ? sendMessage() : null,
                                  },
                                  child: Text(
                                    'Göndər',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                    ),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: isActive == false
                                        ? Colors.green.shade100
                                        : Colors.green,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ))
                      : SingleChildScrollView(
                          child: (Column(
                            children: [
                              Container(
                                width: MediaQuery.of(context).size.width - 150,
                                height: 300,

                                decoration: BoxDecoration(
                                  image: DecorationImage(
                                    image: AssetImage(
                                      'assets/images/succesMesage.jpg',
                                    ),
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                              SizedBox(height: 30),
                              Text(
                                'Müraciətininz qeydə alındı',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Container(
                                width: MediaQuery.of(context).size.width,
                                height: 350,
                                child: Align(
                                  alignment: Alignment.bottomCenter,
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    width: MediaQuery.of(context).size.width,

                                    child: ElevatedButton(
                                      onPressed: () {
                                        Navigator.pop(context);
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.green,
                                      ),
                                      child: Text(
                                        'Geri qayıt',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
