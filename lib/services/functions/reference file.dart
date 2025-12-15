// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:realm/realm.dart';
import 'app.dart';
import 'package:file_picker/file_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';





void main() {
 Myinterface myinterface  = const Myinterface();
 runApp(myinterface);

}


class Myinterface extends StatelessWidget {
  const Myinterface({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Database filler',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: MyHomePage(),
    );
  }
}

class MyHomePage extends StatelessWidget {
  
  MyHomePage({super.key});
 
  final GlobalKey<_noticeBoardState> notice_state_Key = GlobalKey<_noticeBoardState>();

  TextEditingController _categoryController = TextEditingController();
  TextEditingController _questionsController = TextEditingController();
  TextEditingController _answersController = TextEditingController();
  

  

  int no_of_categories = 0;
  int current_category_index = 0;
  List<int> no_of_questions_per_category = [];
  late Directory imagedir;
  late Directory appDocDir;
  late Realm realm;

  void storage_initialization() async {
        
       final prefs = await SharedPreferences.getInstance();
       int? no_of_cats = prefs.getInt('no_of_cats');
       int? current_cat = prefs.getInt('current_cat');
       List<String>? catList = prefs.getStringList('cat_list');
  
        if(no_of_cats != null){
          no_of_categories = no_of_cats;
        }
        if(current_cat != null){
          current_category_index = current_cat;
        }
        if(catList != null){
          no_of_questions_per_category = catList.map(int.parse).toList();
        }

       
  
        appDocDir = await getApplicationDocumentsDirectory();
        String appDocPath = appDocDir.path;
        print("Documents path: $appDocPath");

         imagedir = Directory('${appDocDir.path}/Hint_images'); 
        if (!(await imagedir.exists())) {
          final Directory newDir = await imagedir.create(recursive: true);
          print("Created directory: ${newDir.path}");
        } else {
          print("Directory already exists: ${imagedir.path}");    
        }

        var config = Configuration.local([PlayCard.schema, GameConfig.schema]);
        realm = Realm(config);
    
      }

  void category_selection(){
    int temp = int.parse(_categoryController.text);
    if(temp <= no_of_categories){
      no_of_categories = temp;
      current_category_index = temp;


    }
    else if(temp == no_of_categories + 1){
      no_of_categories = temp; 
      no_of_questions_per_category.add(0); 
      current_category_index = temp;
    }
    else{
      print("Invalid categories");
    }

    
  }

  void _submitcard() async{
    
    String question = _questionsController.text;
    String answer = _answersController.text;
   
    if(question.isEmpty || answer.isEmpty){
      print("Question or Answer cannot be empty");
      notice_state_Key.currentState?.change_info(message: "Question or Answer cannot be empty");
      return;
    }
  
    int index_within_category = no_of_questions_per_category[current_category_index-1]+1;
    final ImagePicker picker = await ImagePicker();
    // optimization is possible here by directly picking and saving to desired path
    final XFile? image = await picker.pickImage(source: ImageSource.gallery);
    
    if(image == null){
      print("No image selected");
      notice_state_Key.currentState?.change_info(message: "No image selected");
      return;
    }

    String imageId = "C${current_category_index}S${index_within_category}";
    print("Image ID: ${imageId}");
    final file = File('${imagedir.path}/${imageId}.jpg');
     
    await image.saveTo(file.path);
    print("Image saved to ${file.path}");
    
    realm.write(() {
      realm.add(PlayCard(
        "${current_category_index}_${index_within_category}", question, answer
      ));});

      notice_state_Key.currentState?.change_info(message: "✅ Card added successfully!",);
    }
    
    // Here you can handle the form submission, e.g., save to database or print
    
  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Database filler'),
      ),
      body: Container(
        child :Padding(padding:EdgeInsets.all(16.0),
          child: Column(
            children: [
              SizedBox(height: 1000, child:Container(color: Colors.green)),
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.blueAccent),
                  borderRadius: BorderRadius.circular(8),)
                  ,
                child: noticeBoard(key: notice_state_Key)
              ),
              SizedBox(height: 10),
              Container(child:Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _categoryController,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(),
                      
                        labelText: 'Enter Category Number',
                      ),
                    ),
                  ),
                  SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: category_selection,
                    child: Text('Select Category'),
                  ),
                ]),
                
              ),
              SizedBox(height: 10),
              Row(children: [
              TextField(
                controller: _questionsController,
               decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Enter Question',
               ),
               
             ),             
             TextField(
                controller: _answersController,
               decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Enter Answer',
               ),
               
             ),
              TextField(
                decoration: InputDecoration(
                  border: OutlineInputBorder(),
                  labelText: 'Category',
                ))
                ,

              ElevatedButton(
                  onPressed: _submitcard,
                  child: Text('Submit'),
                ),
              ]),
              SizedBox(height: 10),
              ElevatedButton(
                
                onPressed: ()async{
                 
                            final sourceDir = Directory(appDocDir.path);

                            // Step 2: Let user pick a folder via SAF
                            final targetPath = await FilePicker.platform.getDirectoryPath();

                            if (targetPath == null) {
                              print("No destination folder selected.");
                              return;
                            }

                            // Step 3: Copy files to selected directory
                            for (var file in sourceDir.listSync()) {
                              if (file is File) {
                                final fileName = file.uri.pathSegments.last;
                                final newFile = File('$targetPath/$fileName');
                                await newFile.writeAsBytes(await file.readAsBytes());
                                print("Copied ${file.path} → $targetPath/$fileName");
                              }
                            }

                            print("✅ All files transferred successfully!");
                            notice_state_Key.currentState?.change_info(message: "✅ All files exported successfully!");

              }, child: Text("Export images")),

              SizedBox(height: 10),
              ElevatedButton(onPressed: ()async{

                final prefs =  await SharedPreferences.getInstance();
                await prefs.setInt('no_of_cats', no_of_categories);
                await prefs.setInt('current_cat', current_category_index);
                List<String> stringList = no_of_questions_per_category.map((e) => e.toString()).toList();
                await prefs.setStringList('cat_list', stringList);
                notice_state_Key.currentState?.change_info(message: "✅ Config/progress saved successfully!");
              }, child: Text("Save Config/progress")),

              ElevatedButton(
                onPressed: ()async{

                  stdout.write('Did you really want to clear the database and images? (y/n): ');  // Prompt user
                  String? name = stdin.readLineSync();  // Reads a line from console
                  if (name == null || name.toLowerCase() != 'y') {
                    print('Operation cancelled by user.');
                    return;  // Exit if user did not confirm
                  }
                   realm.write(() {
                        realm.deleteAll<PlayCard>();  // 👈 deletes all objects of this type
                      });

                  final hintImageDir =  Directory('${appDocDir.path}/Hint_images');
                  if (await hintImageDir.exists()) {
                    await hintImageDir.delete(recursive: true);
                    notice_state_Key.currentState?.change_info(message: "✅ All images are deleted successfully!");
                    print("Hint_images directory and its contents have been deleted.");

                  } else {
                    notice_state_Key.currentState?.change_info(message: " hint images directory cannot be found!");
                    print("Hint_images directory does not exist.");   
                  }

                }, 
              
                child: Text("clear database and images")),
                SizedBox(height: 100, child:Container(color: Colors.green)),
          ],),
        )
      ),
    );
  }
  
}






class noticeBoard extends StatefulWidget {
  const noticeBoard({super.key});

  @override
  State<noticeBoard> createState() => _noticeBoardState();
}

class _noticeBoardState extends State<noticeBoard>{
  String message = "";
  int total_categories = 0;
  int current_category = 0;
  int category_members = 0;
  
  void change_info( {String? message, int? current_category, int? category_members, int? total_categories}){
    setState(() {
      if(message != null){
      this.message = message;
      }
      if(current_category != null){
       this.current_category = current_category;
      }
      if(category_members != null){
      this.category_members = category_members;
      }
      if(total_categories != null){
      this.total_categories = total_categories;
      }

    });
   
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsetsDirectional.all(10),
      child: Row(
        children: [
          Container(
            child: Text(message),
          ),
          Column(
            children: [
              Container(child: Text("Category  $current_category/$total_categories")),
              SizedBox(height: 3),
              Container(child: Text("Cat_T_Qs: $category_members")),
            ],
          )


        ]
      )
    );
  }

}