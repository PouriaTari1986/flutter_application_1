import 'package:flutter/material.dart';
import 'package:flutter_application_1/styles/dimens.dart';

// ignore: must_be_immutable
class MyBackButton extends StatelessWidget {

  Function() onPressed;
    MyBackButton({
    super.key,
   required this.onPressed
    
  });

  @override
  Widget build(BuildContext context) {
    
    return Positioned(
      top: Dimens.medium,
      left: Dimens.medium,
      
      child: Container(
        height: 50,
        width: 50,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black26,
              offset: Offset(2, 3),
              blurRadius: 18
          )]
        ),
        child: IconButton(
          onPressed: onPressed, 
          icon: Icon(Icons.arrow_back),color: Colors.black,),
      ));
  }
}