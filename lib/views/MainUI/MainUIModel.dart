import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../HomePage/HomePageView.dart';

class MainUIModel {
  Rx<Container> _currentPage = Container(child: HomePageView()).obs;
  var _currentIndex = 0.obs;

  Container get currentPage => _currentPage.value;

  int get currentIndex => _currentIndex.value;

  void setCurrentPage(Container page) {
    _currentPage.value = page;
  }

  void setCurrentIndex(int index) {
    _currentIndex.value = index;
  }
}
