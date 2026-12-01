import 'package:flutter/material.dart';

class RatingStars extends StatelessWidget {
  final double? rating;
  const RatingStars({super.key, required this.rating});

  @override
  Widget build(BuildContext context) {

    final r = rating;
    if (r==null){
      return Text("Pas encore noté");
    }
    return Row(
      children: [
        for(var i=1;i<=5; i++)
        Icon(i<=r.round()?Icons.star:Icons.star_border,
        size: 16,
        color: Colors.amber,
        ) ,
        SizedBox(width: 4,),
        Text(r.toStringAsFixed(1))
      ],
    );
  }
}

