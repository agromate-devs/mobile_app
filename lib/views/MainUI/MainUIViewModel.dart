import 'package:agromate_mobile_app/views/MainUI/MainUIModel.dart';
import 'package:agromate_mobile_app/views/SearchPage/SearchPageView.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../HomePage/HomePageView.dart';

class MainUIViewModel extends GetxController {
  MainUIModel mainUIModel = MainUIModel();
  final List<Container> _pages = <Container>[
    .new(child: HomePageView()),
    .new(child: SearchPageView()),
  ];

  void setCurrentIndex(int index) {
    print("Setting current index to $index");
    if (index < 0 || index >= _pages.length) {
      print("Index $index is out of bounds for pages list");
      return;
    }
    mainUIModel.setCurrentIndex(index);
    mainUIModel.setCurrentPage(_pages[index]);
  }

  Container get currentPage => mainUIModel.currentPage;

  int get currentIndex => mainUIModel.currentIndex;
}
