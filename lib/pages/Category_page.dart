import 'package:flutter/material.dart';
import '../widgets/Elements/Cards.dart';

class CategoryPage extends StatelessWidget{
 CategoryPage({super.key});

  


  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height,
      child: Placeholder(),
    );
  }


}

class CP_Fg_layer extends StatelessWidget {
  CP_Fg_layer({super.key});
  
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: GridView.builder
              (
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  ),
                  itemCount: images.length,
                  itemBuilder: (context, index) {
                        return CategoryCard();
                      },
               ),
        
      ),
    );
  }
}