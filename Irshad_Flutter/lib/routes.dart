import 'package:flutter/material.dart';
import 'package:my_irsad_template_last/models/Kampaniya.dart';
import 'package:my_irsad_template_last/models/Product.dart';
import 'package:my_irsad_template_last/models/Tienda.dart';
import 'package:my_irsad_template_last/views/answers/AnswerList.dart';
import 'package:my_irsad_template_last/views/authProfiles/AccountPage.dart';
import 'package:my_irsad_template_last/views/authProfiles/MyProfie.dart';
import 'package:my_irsad_template_last/views/authProfiles/singing.dart';
import 'package:my_irsad_template_last/views/contact/contact.dart';
import 'package:my_irsad_template_last/views/home/homepage.dart';
import 'package:my_irsad_template_last/views/kampaniya/KampaniyaDetail.dart';
import 'package:my_irsad_template_last/views/kampaniya/kampaniyaList.dart';
import 'package:my_irsad_template_last/views/outlets/outletView.dart';
import 'package:my_irsad_template_last/views/products/productDetail.dart';
import 'package:my_irsad_template_last/views/stories/TiendaDetail.dart';
import 'package:my_irsad_template_last/views/stories/storyList.dart';
import 'package:my_irsad_template_last/views/youtubeVideos/youtubeList.dart';

class RouteGenerator {
  static Route<dynamic> routeGenerator(RouteSettings settins) {
    switch (settins.name) {
      case '/':
        return MaterialPageRoute(builder: (context) => HomePage());
      case '/Magazalar':
        return MaterialPageRoute(builder: (context) => StoryList());
      case '/MagazalarDetail':
        final tiendaItem = settins.arguments as Tienda;

        return MaterialPageRoute(
          builder: (context) => Tiendadetail(tienda: tiendaItem),
        );
      case '/Order':
        return MaterialPageRoute(builder: (context) => OrderPage());
      case '/Kampaniyalar':
        return MaterialPageRoute(builder: (context) => Kampaniyalist());
      case '/kampaniyaDetail':
        final kampaniyaItem = settins.arguments as Kampaniya;
        return MaterialPageRoute(
          builder: (context) => Kampaniyaitem(kampaniya: kampaniyaItem),
        );
      case '/login':
        return MaterialPageRoute(builder: (context) => SingIn());
      case '/hesab':
        return MaterialPageRoute(builder: (context) => Accountpage());
      case '/myprofile':
        return MaterialPageRoute(builder: (context) => MyProfile());
      case '/videos':
        return MaterialPageRoute(builder: (context) => YoutubelistVideos());
      case '/sual-cavab':
        return MaterialPageRoute(builder: (context) => Answerlist());
      case '/productDetail':
        final product = settins.arguments as Product;
        return MaterialPageRoute(
          builder: (context) => Productdetail(product: product),
        );
      case '/outlet':
        return MaterialPageRoute(builder: (context) => Outletview());
      default:
        return MaterialPageRoute(builder: (context) => HomePage());
    }
  }
}
