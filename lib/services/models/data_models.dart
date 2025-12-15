import 'dart:ffi';
import 'dart:typed_data';
import '../functions/critical_functionalies.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/services.dart' show rootBundle;

const CATEGORY_IMAGE_FLAG = 0;
const  QUESTION_IMAGE_FLAG = 1;
const Pta_nahi_IMAGE_FLAG = 2;



class Category {
  final String categoryName;
  late Image? categoryImage;
  late int noOfQuestions;
  late int questionsAnswered;
  final int id;

  Category({
    required this.categoryName,
    required this.categoryImage,
    required this.noOfQuestions,
    required this.questionsAnswered,
    required this.id,
  });

  
}

class Questions {
  final String questionText;
  late Image? questionImage;
  final int categoryId;
  final int questionId;
  final String answer;
  

  Questions({
    required this.questionText,
    required this.questionImage, 
    required this.categoryId,
    required this.questionId,
    required this.answer,
    });

  
}



class Game_handler{
  late PersistentStates persistentStates; 
  late FS_manager fs_manager;
  late DB_manager db_manager; 
  
  Game_handler();

    void initialization() async {
      persistentStates = PersistentStates();
      persistentStates.initialization();
      db_manager = DB_manager();
      db_manager.initialization(persistentStates.isfirstRun);
      db_manager.get_list_states(persistentStates);
      fs_manager = FS_manager();
      fs_manager.initialization(persistentStates.isfirstRun);
    }  

  
    Questions get_question(int category, int q_id){

      // also make the required changes in database creator
      Questions? ques = db_manager.provide_question(category, q_id);
        if(ques == null){
          throw Exception("Question not found in database");
        }

        else if(ques.questionImage == null){
          ques.questionImage = fs_manager.get_image("${category}_${q_id}.png", QUESTION_IMAGE_FLAG);
          if(ques.questionImage == null){
            ques.questionImage = fs_manager.get_image("pta_nahi.png", Pta_nahi_IMAGE_FLAG);
            return ques;
          }
          else{
            return ques;
          }
        }
        else{
          ques.questionImage = fs_manager.get_image("${category}_${q_id}.png", QUESTION_IMAGE_FLAG);
          return ques;
        }
      

      }

          Category get_Category(int category){
          if(category < persistentStates.noOfCategories && category > 0){
            return Category(
              categoryName: persistentStates.categoryNames[category - 1],
              id: category,
              noOfQuestions: persistentStates.category_members_count[category - 1],
              questionsAnswered: persistentStates.category_progress[category - 1],
              categoryImage: fs_manager.get_image("${category}.png", CATEGORY_IMAGE_FLAG)
            );
          }
          else{
            throw Exception("Category index out of range");  
          }
        }

 }

class PersistentStates{
   late int     totalLives;
   late int     timePerQuestion = 60;
   late int     rankPoints;
   late bool    isfirstRun;
   late bool    musicOn;
   late bool    soundEffectsOn;
   late String  userName;
   int noOfCategories = 0;
   List<String> categoryNames = [];
   List<int> category_progress = [];
   List<int> category_members_count = [];
   
   void initialization() async {
    
   final prefs = await SharedPreferences.getInstance();
   isfirstRun = firstRun(prefs);
   if(isfirstRun){
    // logic to run only on first run
    totalLives = 5;  
    rankPoints = 0; 
    musicOn = true;
    soundEffectsOn = true;  
    userName = "Guest";
   }
   else{
   totalLives = prefs.getInt('total_lives') ?? 0;  
   rankPoints = prefs.getInt('rank_points') ?? 0;
   musicOn = prefs.getBool('music_on') ?? true;
   soundEffectsOn = prefs.getBool('sound_efx_on') ?? true;
   userName = prefs.getString('user_name') ?? "Guest";
   categoryNames = prefs.getStringList('category_names')?? [];
   }

  }

  bool firstRun(sharedPreferences) {
  bool? isFirstRun = sharedPreferences.getBool('is_first_run');
  if(isFirstRun == null || isFirstRun == true) {
    sharedPreferences.setBool('is_first_run', false);
    return true;
  }
  return false;
}
  
  void save_states() async {
   final prefs = await SharedPreferences.getInstance();
   prefs.setInt('total_lives', totalLives);
   prefs.setInt('rank_points', rankPoints);
   prefs.setBool('music_on', musicOn);
   prefs.setBool('sound_efx_on', soundEffectsOn);
   prefs.setString('user_name', userName);
  }

}


class FS_manager{
 late Directory appDocDir;
 late String appDocPath;

 void initialization(bool firstRun) async {
    appDocDir = await getApplicationDocumentsDirectory();
    appDocPath = appDocDir.path;
    
    if(firstRun){
      // logic to run only on first run
      Directory categoryImageDir = Directory("${appDocDir.path}/category_images");
      if(!categoryImageDir.existsSync()){
        categoryImageDir.createSync();
      }

      Directory questionImageDir = Directory("${appDocDir.path}/question_images");
      if(!questionImageDir.existsSync()){
        questionImageDir.createSync();
      }
    }

  }
  
 

  Image? get_image(String file_name, int flag){

          late Directory? imagedir ;
          if(flag == 0){
            imagedir = Directory("${appDocDir.path}/category_images");
          }
          else if(flag == 1){
            imagedir = Directory("${appDocDir.path}/question_images");
          }
          else if(flag == 2){
            imagedir = Directory("assets/dontKnow_what_to_put");
          }
          else{
            return null; 
          }
          
          
          String image_path = "${imagedir.path}/$file_name";
          File img_file = File(image_path);
          if(img_file.existsSync()){
            return Image.file(img_file);
          }
          return null;

  }

  void copyAssetToAppDir() async {
  final byteData = await rootBundle.load('assets/data/file.txt');

  final appDir = await getApplicationDocumentsDirectory();
  final file = File('${appDir.path}/file.txt');

  await file.writeAsBytes(
    byteData.buffer.asUint8List(byteData.offsetInBytes, byteData.lengthInBytes),
  );

  print("File copied to: ${file.path}");
}

  
}

class DB_manager{
  late Realm realm;

  void initialization(bool firstRun) {
    var config = Configuration.local([PlayCard.schema, GameConfig.schema]);
    realm = Realm(config);
  }

    void get_list_states(PersistentStates states){ {
        // Implement logic to set list states in the database
        var gameConfig = realm.all<GameConfig>().firstOrNull;
        if(gameConfig == null) {
          print("No game config found in database {get_list_states}");
          states.category_progress = [];
          states.category_members_count = [];
          states.categoryNames = [];
          states.noOfCategories = 0;
        }
        else{
          states.category_progress = gameConfig.categoryProgress;
          states.category_members_count = gameConfig.category_question_count;
          states.categoryNames = gameConfig.categoryNames;
          states.noOfCategories = gameConfig.noOfCategories;
        }

    }
    }
    Questions? provide_question(int category, int q_id){
      String prim_key  = "${category}_${q_id}";
      // also make the required changes in database creator
      final result = realm.query<PlayCard>("cardId == ${prim_key}");
      if(result == null ){
        return null;
      }
      else if(result.isEmpty || result.first.cardId != prim_key){
        return null;
      }
      else{
        Questions ques = Questions(
        questionText: result.first.question,
        questionImage: null,
        categoryId: category,
        questionId: q_id,
        answer: result.first.answer,
        );
        return ques;
      }
    }

  
    }