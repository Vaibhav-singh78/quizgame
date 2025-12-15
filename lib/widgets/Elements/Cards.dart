import 'package:flutter/material.dart';

class CategoryCard extends StatelessWidget {
  CategoryCard({super.key, required this.image_, required this.categoryName});
  Image image_;
  String categoryName;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 150,
      height: 200,
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.blueAccent,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Container(
            child: Image(image:image_.image ),
          ),
          SizedBox(height: 10),
          Text(
            'Category Name',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}