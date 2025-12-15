
import 'package:flutter/material.dart';

class HomePage extends StatelessWidget{


}

class HP_Fg_layer extends StatelessWidget {
  HP_Fg_layer({super.key});
  double top_bar = 15;
  
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      
      height:MediaQuery.of(context).size.width * 1.0 ,
      width: MediaQuery.of(context).size.height * 1.0,
      child: Column(
        
        children: [
          // top bar area
          Container(
            height:MediaQuery.of(context).size.width *1.0 ,
            width: top_bar,
            color:Color.fromARGB(255, 200, 200, 200),
            child: Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                Container(
                  child:Center(
                    child:Row(
                      
                      children: [
                        Icon(Icons.sports_cricket),
                        
                        Text(lifes_available)
                      ],
                    )
                  ),
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children:[
                    Container(
                      height: top_bar*0.5,
                      child: Text("Image"),
                    ),
                    Container(
                      height: top_bar*0.4,
                      child: Text("Username"),
                    )
                  ]
                ),
               ],
              
            ),
          ),


          // middle body area
          SizedBox(
            height: (MediaQuery.of(context).size.width - top_bar) * 0.75, 
            child:Center(
              child:FloatingActionButton(
              onPressed: () {},
              child: Text("PLAY"),)
            )
          ),


          // lower navigation bar
          SizedBox(
            height: (MediaQuery.of(context).size.width - top_bar) * 0.25, 
            child:Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                
                IconButton(
                  icon: Icon(Icons.settings),
                  onPressed: () {},
                ),
                
              ],
            )
          )
        ],
      ),
    );
  }
}