import 'dart:typed_data';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_intro_project/firebase_options.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await SharedPrefsHelper().inti();
  await Supabase.initialize(url: Secrets.url, anonKey: Secrets.anonKey);

  runApp(BlocProvider(create: (_) => LoginCubit(), child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SharedPrefsHelper().getString('userEmail') == null
          ? LoginPage()
          : MainPage(),
    );
  }
}
//////////////Colors///////////

abstract class ColorsManager {
  // Base Colors
  static const Color background = Color(0xFF111827); // Background
  static const Color primary = Color(0xFF1F2937); // Primary
  static const Color lightPrimary = Color(0xFF7F8CF8); // Primary
  static const Color darkPrimary = Color(0xFF121F2F); // Darker variant

  // UI Colors
  static const Color headerText = Color(0xFF7F8CF8); // Header Text
  static const Color button = Color(0xFF4F46E5); // Button Color
  static const Color buttonText = Color(0xFFFFFFFF); // Text on buttons
  static const Color chipColor = Colors.amberAccent; // Text on buttons
  static Color greenWithShade = Colors.green.shade800; // Text on buttons
  static Color green = Colors.greenAccent; // Text on buttons
  static Color readWithShade = Colors.red.shade100; // Text on buttons

  // Common Colors
  static const Color white = Color(0xFFF5F5F5);
  static const Color black = Color(0xFF1A1A1A);
  static const Color transparent = Colors.transparent;
  static const Color shadow1 = Colors.black26;

  // Optional – you may keep grey variants if needed
  static const Color grey = Color(0xFF737477);
  static const Color darkGrey = Color(0xFF525252);
  static const Color lightGrey = Color(
    0x4D9E9E9E,
  ); // Colors.grey.withOpacity(.3)
  static const Color grey1 = Color(0xFF707070);
  static const Color grey2 = Color(0xFF797979);

  // Error Color
  static const Color red = Color(0xFFE61F34);
}

///////////////////SharedPrefsHelper//////////////////
class SharedPrefsHelper {
  static final SharedPrefsHelper _instance = SharedPrefsHelper.intrenal();
  late SharedPreferences _prefs;

  SharedPrefsHelper.intrenal();
  factory SharedPrefsHelper() => _instance;

  Future<void> inti() async {
    _prefs = await SharedPreferences.getInstance();
  }

  String? getString(String key) {
    return _prefs.getString(key);
  }

  Future<void> setString(String key, String value) =>
      _prefs.setString(key, value);

  Future<void> clear() => _prefs.clear();
}

//////////////LoginPage/////////////////
class LoginView extends StatelessWidget {
  const LoginView({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => LoginCubit(), child: const LoginPage());
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  void _login() {
    context.read<LoginCubit>().login(
      emailController.text.trim(),
      passwordController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<LoginCubit, LoginState>(
        listener: (context, state) {
          if (state is LoginLoading) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => Center(child: CircularProgressIndicator()),
            );
          } else {
            Navigator.of(context, rootNavigator: true).pop();

            if (state is LoginSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: Colors.green,
                  content: Text(
                    "Login successful",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              );
              Navigator.of(
                context,
              ).pushReplacement(MaterialPageRoute(builder: (_) => MainPage()));
            } else if (state is LoginFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: Colors.red,
                  content: Text(
                    state.failurMessage,
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              );
            }
          }
        },
        builder: (_, state) {
          return Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/plants_background.jpg'),
                fit: BoxFit.cover,
                // ignore: deprecated_member_use
                colorFilter: ColorFilter.mode(
                  Colors.white.withOpacity(0.60),
                  BlendMode.lighten,
                ),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(15),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.eco, color: Colors.green[700], size: 50),
                  SizedBox(width: 8),
                  Text(
                    'Wellcome To Plants',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[800],
                    ),
                  ),
                  SizedBox(height: 20),
                  TextField(
                    controller: emailController,
                    decoration: InputDecoration(
                      labelText: 'email',
                      hintText: 'Enter user name',
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 15),
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.green),
                      ),
                      filled: true,
                      fillColor: Colors.green[50],
                    ),
                  ),
                  SizedBox(height: 20),
                  TextField(
                    obscureText: true,
                    controller: passwordController,
                    decoration: InputDecoration(
                      labelText: 'password',
                      hintText: 'Enter your password',
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 15),
                      prefixIcon: Icon(Icons.lock_outline_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.green),
                      ),
                      filled: true,
                      fillColor: Colors.green[50],
                    ),
                  ),
                  SizedBox(height: 25),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[700],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadiusGeometry.circular(20),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 50),
                    ),
                    onPressed: () {
                      _login();
                    },
                    child: Text(
                      'Login',
                      style: TextStyle(fontSize: 15, color: Colors.white),
                    ),
                  ),
                  SizedBox(height: 25),
                  TextButton(
                    onPressed: () {
                      Navigator.of(
                        context,
                      ).push(MaterialPageRoute(builder: (_) => SignupView()));
                    },
                    child: Text(
                      'Do not have an account? ',
                      style: TextStyle(
                        color: ColorsManager.primary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class LoginCubit extends Cubit<LoginState> {
  LoginCubit() : super(LoginInitial());

  Future<void> login(String email, String password) async {
    emit(LoginLoading());
    try {
      final response = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      await SharedPrefsHelper().setString('userEmail', email);

      emit(LoginSuccess('Login In SuccessFully'));
    } on FirebaseAuthException catch (e) {
      emit(LoginFailure(e.message ?? "An unknown error occurred"));
    }
  }
}

class LoginState {}

class LoginInitial extends LoginState {}

class LoginLoading extends LoginState {}

class LoginSuccess extends LoginState {
  String successMessage;
  LoginSuccess(this.successMessage);
}

class LoginFailure extends LoginState {
  String failurMessage;
  LoginFailure(this.failurMessage);
}

/////////////SignupPage/////////////

class SignupView extends StatelessWidget {
  const SignupView({super.key});
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SignupCubit(),
      child: const SignupPage(),
    );
  }
}

class SignupPage extends StatefulWidget {
  const SignupPage({super.key});

  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  void _login() {
    context.read<SignupCubit>().loginWithEmailAndPassword(
      emailController.text.trim(),
      passwordController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<SignupCubit, SignupState>(
        listener: (context, state) {
          if (state is SignupLoading) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => Center(child: CircularProgressIndicator()),
            );
          } else {
            Navigator.of(context, rootNavigator: true).pop();

            if (state is SignupSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: Colors.green,
                  content: Text(
                    "Singup successful",
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              );
              Navigator.of(
                context,
              ).pushReplacement(MaterialPageRoute(builder: (_) => MainPage()));
            } else if (state is SignupFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: Colors.red,
                  content: Text(
                    state.failurMessage,
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              );
            }
          }
        },
        builder: (_, state) {
          return Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/plants_background.jpg'),
                fit: BoxFit.cover,
                // ignore: deprecated_member_use
                colorFilter: ColorFilter.mode(
                  Colors.white.withOpacity(0.60),
                  BlendMode.lighten,
                ),
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(15),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.eco, color: Colors.green[700], size: 50),
                  SizedBox(width: 8),
                  Text(
                    'Wellcome To Plants',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[800],
                    ),
                  ),
                  SizedBox(height: 20),
                  TextField(
                    controller: emailController,
                    decoration: InputDecoration(
                      labelText: 'email',
                      hintText: 'Enter user name',
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 15),
                      prefixIcon: Icon(Icons.email_outlined),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.green),
                      ),
                      filled: true,
                      fillColor: Colors.green[50],
                    ),
                  ),
                  SizedBox(height: 20),
                  TextField(
                    obscureText: true,
                    controller: passwordController,
                    decoration: InputDecoration(
                      labelText: 'password',
                      hintText: 'Enter your password',
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 15),
                      prefixIcon: Icon(Icons.lock_outline_rounded),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide(color: Colors.green),
                      ),
                      filled: true,
                      fillColor: Colors.green[50],
                    ),
                  ),
                  SizedBox(height: 25),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green[700],
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadiusGeometry.circular(20),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 50),
                    ),
                    onPressed: () {
                      _login();
                    },
                    child: Text(
                      'Sinup',
                      style: TextStyle(fontSize: 15, color: Colors.white),
                    ),
                  ),
                  SizedBox(height: 25),
                  TextButton(
                    onPressed: () {
                      Navigator.of(
                        context,
                      ).push(MaterialPageRoute(builder: (_) => LoginPage()));
                    },
                    child: Text(
                      'Already have an account? ',
                      style: TextStyle(
                        color: ColorsManager.primary,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

abstract class SignupState {}

class SignupInitial extends SignupState {}

class SignupLoading extends SignupState {}

class SignupSuccess extends SignupState {}

class SignupFailure extends SignupState {
  final String failurMessage;
  SignupFailure(this.failurMessage);
}

class SignupCubit extends Cubit<SignupState> {
  SignupCubit() : super(SignupInitial());

  Future<void> loginWithEmailAndPassword(String email, String password) async {
    emit(SignupLoading());

    try {
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await SharedPrefsHelper().setString('userEmail', email);

      emit(SignupSuccess());
    } on FirebaseAuthException catch (e) {
      emit(SignupFailure(e.message ?? "An unknown error occurred"));
    }
  }
}

///////////////MainPge//////////////////

class MainPage extends StatelessWidget {
  const MainPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Center(
          child: Text("Main Menu", style: TextStyle(color: Colors.green[800])),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => BlocProvider(
                    create: (_) => HomeCubit()..fetchPosts(),
                    child: const HomePage(), // نلفها مباشرة عشان نمنع المشكلة
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/plants_background.jpg'),
            fit: BoxFit.cover,
            // ignore: deprecated_member_use
            colorFilter: ColorFilter.mode(
              // ignore: deprecated_member_use
              Colors.white.withOpacity(0.60),
              BlendMode.lighten,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.post_add),
                label: const Text(
                  "Posts",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                onPressed: () {
                  Navigator.of(
                    context,
                  ).push(MaterialPageRoute(builder: (_) => const HomeView()));
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 117, 193, 120),
                  minimumSize: const Size(double.infinity, 60),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.local_florist),
                label: const Text(
                  "Plant Suggestions",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const ClimateSelectorPage(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 117, 193, 120),
                  minimumSize: const Size(double.infinity, 60),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                icon: const Icon(Icons.smart_toy),
                label: const Text(
                  "Smart Assistant",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Smart Assistant will be available soon!"),
                      duration: Duration(seconds: 2),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 117, 193, 120),
                  minimumSize: const Size(double.infinity, 60),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

//////////////HomePage//////////////
class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeCubit()..fetchPosts(),
      child: const HomePage(),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Posts"),
        actions: [
          IconButton(
            onPressed: () {
              SharedPrefsHelper().clear();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => LoginPage()),
                (_) => false,
              );
            },
            icon: Icon(Icons.logout),
          ),
        ],
      ),

      body: BlocBuilder<HomeCubit, HomeState>(
        builder: (_, state) {
          if (state is HomeLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is HomeSuccess) {
            final posts = state.posts;
            if (posts.isEmpty) {
              return const Center(child: Text("No posts found"));
            }
            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: posts.length,
              itemBuilder: (_, index) {
                final post = posts[index];
                return PostCard(
                  post: post,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => PostDetails(post)),
                    );
                  },
                );
              },
            );
          } else if (state is HomeFailure) {
            return Center(child: Text(state.errorMessage));
          }
          return const SizedBox();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final cubit = context.read<HomeCubit>();
          Navigator.of(context)
              .push(MaterialPageRoute(builder: (_) => const CreatePostView()))
              .then((_) {
                cubit.fetchPosts();
              });
        },
        child: const Icon(Icons.add_circle),
      ),
    );
  }
}

class HomeCubit extends Cubit<HomeState> {
  HomeCubit() : super(HomeInitial());

  Future<void> fetchPosts() async {
    emit(HomeLoading());
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('posts')
          .orderBy('timestamp')
          .get();

      final posts = snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();

      emit(HomeSuccess(posts));
    } catch (e) {
      emit(HomeFailure("Failed to load posts"));
    }
  }
}

class HomeState {}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeSuccess extends HomeState {
  final List<Map<String, dynamic>> posts;
  HomeSuccess(this.posts);
}

class HomeFailure extends HomeState {
  final String errorMessage;
  HomeFailure(this.errorMessage);
}

////////////////////CreatePostPage///////////////////

class CreatePostView extends StatelessWidget {
  const CreatePostView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CreatePostCubit(),
      child: const CreatePostPage(),
    );
  }
}

class CreatePostPage extends StatefulWidget {
  const CreatePostPage({super.key});

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  final titleController = TextEditingController();
  final contentController = TextEditingController();
  String? uploadedImageUrl;

  Uint8List? _imageData;
  Future<void> _pickAndUploadImage() async {
    final pickedImage = await pickImage();

    if (pickedImage != null) {
      try {
        //final file = File(pickedImage.path); //قال شي متقدم وبس للامان نحطها
        final bytes = await pickedImage.readAsBytes();
        final fileName = pickedImage.name;

        setState(() {
          _imageData = bytes;
        });
        final imagePath = await uploadImageFromBytes(bytes, fileName);
        setState(() {
          uploadedImageUrl = imagePath;
        });
      } catch (e) {
        print('Failed to upload image:n$e');
      }
    }
  }

  void _submitPost() {
    context.read<CreatePostCubit>().submitPost(
      titleController.text.trim(),
      contentController.text.trim(),
      uploadedImageUrl,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Post")),
      body: BlocConsumer<CreatePostCubit, CreatePostState>(
        listener: (_, state) {
          if (state is CreatePostLoading) {
            showDialog(
              context: context,
              barrierDismissible: false,
              builder: (_) => const Center(child: CircularProgressIndicator()),
            );
          } else {
            Navigator.of(context, rootNavigator: true).pop();

            if (state is CreatePostSuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  backgroundColor: Colors.green,
                  content: Text("Post added successfully"),
                ),
              );
              Navigator.of(context).pop();
            } else if (state is CreatePostFailure) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: Colors.red,
                  content: Text(state.errorMessage),
                ),
              );
            }
          }
        },
        builder: (_, state) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: "Title",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: contentController,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: "Content",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 24),
                GestureDetector(
                  onTap: _pickAndUploadImage,
                  child: DottedBorder(
                    color: Colors.grey,
                    strokeWidth: 2,
                    dashPattern: const [6, 4],
                    borderType: BorderType.RRect,
                    radius: const Radius.circular(12),
                    child: Container(
                      width: double.infinity,
                      height: 150,
                      alignment: Alignment.center,
                      child: _imageData == null
                          ? const Icon(
                              Icons.image,
                              size: 40,
                              color: Colors.grey,
                            )
                          : Image.memory(
                              _imageData!,
                              width: double.infinity,
                              height: 150,
                              fit: BoxFit.fill,
                            ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 20),
                    ),
                    onPressed: _submitPost,
                    child: const Text("Submit Post"),
                  ),
                ),
                SizedBox(height: 50),
              ],
            ),
          );
        },
      ),
    );
  }
}

class CreatePostCubit extends Cubit<CreatePostState> {
  CreatePostCubit() : super(CreatePostInitial());

  Future<void> submitPost(
    String title,
    String content,
    String? imageUrl,
  ) async {
    if (title.isEmpty || content.isEmpty) {
      emit(CreatePostFailure("All fields are required"));
      return;
    }

    emit(CreatePostLoading());

    try {
      final author = SharedPrefsHelper().getString("userEmail") ?? "Unknown";

      await FirebaseFirestore.instance.collection("posts").add({
        'title': title,
        'content': content,
        'author': author,
        'imageUrl': imageUrl ?? '',
        'timestamp': Timestamp.now(),
      });

      emit(CreatePostSuccess());
    } catch (e) {
      emit(CreatePostFailure("Failed to create post"));
    }
  }
}

class CreatePostState {}

class CreatePostInitial extends CreatePostState {}

class CreatePostLoading extends CreatePostState {}

class CreatePostSuccess extends CreatePostState {}

class CreatePostFailure extends CreatePostState {
  final String errorMessage;
  CreatePostFailure(this.errorMessage);
}

//////////////////PostDetails//////////////
class PostDetails extends StatelessWidget {
  const PostDetails(this.data);
  final Map<String, dynamic> data;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: EdgeInsets.all(12),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'By | ${data['author']}',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              SizedBox(height: 20),
              Text(
                data['title'],
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 20),
              Container(
                width: double.infinity,
                height: 250,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.grey, width: 2),
                ),
                child: Image.network(
                  data['imageUrl'],
                  width: double.infinity,
                  height: 150,
                  fit: BoxFit.fill,
                ),
              ),

              SizedBox(height: 20),
              Text(
                data['content'],
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/////////////////pickImage///////////
///
Future<XFile?> pickImage() async {
  try {
    final XFile? pickedImage = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 20, //ممكن اشيلها تقلل من جودة الصورة عشان المساحة
    );
    if (pickedImage == null) {
      return null;
    }
    return pickedImage;
  } catch (e) {
    return null;
  }
}

Future<String> uploadImageFromBytes(Uint8List data, String originalName) async {
  final supabase = Supabase.instance.client;

  final String uniqueId = const Uuid().v4();

  final String fileName = '$uniqueId.png';

  await supabase.storage
      .from('images')
      .uploadBinary(
        fileName,
        data,
        fileOptions: const FileOptions(upsert: true),
      );

  final path = supabase.storage.from('images').getPublicUrl(fileName);
  return path;
}

/////////////////Secrets////////////////
class Secrets {
  static String url = 'https://ifleuihsmastpbbcibxs.supabase.co';
  static String anonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImlmbGV1aWhzbWFzdHBiYmNpYnhzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTI4NDIyNTEsImV4cCI6MjA2ODQxODI1MX0.DryNV3ZsrESoJsqL4ZgmbT5j-1Y9d6WzuyLCClcCagE';
}

///////////////PostCard/////////////////

class PostCard extends StatelessWidget {
  final Map<String, dynamic> post;
  final VoidCallback? onTap;

  const PostCard({required this.post, this.onTap});

  String _formatTimestamp(dynamic timestamp) {
    if (timestamp is Timestamp) {
      timestamp = timestamp.toDate();
    }

    if (timestamp is DateTime) {
      final now = DateTime.now();
      final diff = now.difference(timestamp);
      if (diff.inMinutes < 1) return 'Just now';
      if (diff.inMinutes < 60) return '${diff.inMinutes} min';
      if (diff.inHours < 24) return '${diff.inHours} h';
      return DateFormat('dd MMM').format(timestamp);
    }
    return 'Invalid date';
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        decoration: BoxDecoration(
          color: const Color.fromARGB(255, 117, 193, 120),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: ColorsManager.shadow1,
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: Image.network(
                post['imageUrl'] ?? '',
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                loadingBuilder: (_, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const Center(
                    child: CircularProgressIndicator(
                      color: ColorsManager.headerText,
                    ),
                  );
                },
                errorBuilder: (_, __, ___) {
                  return const Center(
                    child: Icon(Icons.broken_image, color: ColorsManager.grey),
                  );
                },
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    maxLines: 2,
                    post['title'] ?? 'No Title',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: ColorsManager.white,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.access_time,
                        size: 16,
                        color: ColorsManager.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatTimestamp(post['timestamp']),
                        style: const TextStyle(
                          fontSize: 13,
                          color: ColorsManager.grey,
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Icon(
                        Icons.remove_red_eye,
                        size: 16,
                        color: ColorsManager.grey,
                      ),
                      const SizedBox(width: 4),
                     
                      const Spacer(),
                     
                      LikeButton(postId: post['id']),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class LikeButton extends StatefulWidget {
  final String postId; 

  const LikeButton({super.key, required this.postId});

  @override
  State<LikeButton> createState() => _LikeButtonState();
}

class _LikeButtonState extends State<LikeButton> {
  bool isLiked = false;
  final userId = FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    _loadLikeStatus();
  }

  Future<void> _loadLikeStatus() async {
    final likeDoc = await FirebaseFirestore.instance
        .collection('posts')
        .doc(widget.postId)
        .collection('likes')
        .doc(userId)
        .get();

    setState(() {
      isLiked = likeDoc.exists;
    });
  }

  Future<void> _toggleLike() async {
    final likesRef = FirebaseFirestore.instance
        .collection('posts')
        .doc(widget.postId)
        .collection('likes')
        .doc(userId);

    if (isLiked) {
      await likesRef.delete();
    } else {
      await likesRef.set({'likedAt': Timestamp.now()});
    }

    setState(() {
      isLiked = !isLiked;
    });
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: _toggleLike,
      icon: Icon(Icons.favorite, color: isLiked ? Colors.red : Colors.grey),
    );
  }
}

//plant suggestion page////

class PlantSuggestionPage extends StatefulWidget {
  final String climate; // hot, mild, cold
  const PlantSuggestionPage({super.key, required this.climate});

  @override
  State<PlantSuggestionPage> createState() => _PlantSuggestionPageState();
}

class _PlantSuggestionPageState extends State<PlantSuggestionPage> {
  List<dynamic> filteredPlants = [];

  Future<void> loadPlants() async {
    try {
      final jsonString = await rootBundle.loadString(
        'assetss/data/plants.json',
      );
      final data = json.decode(jsonString);

      final results = data.where((plant) {
        final climates = List<String>.from(plant['suitableClimates']);
        return climates.contains(widget.climate);
      }).toList();

      setState(() {
        filteredPlants = results;
      });
    } catch (e) {
      print('Error loading plants: $e');
      setState(() {
        filteredPlants = [];
      });
    }
  }

  @override
  void initState() {
    super.initState();
    loadPlants();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("plants for ${widget.climate} climate")),
      body: filteredPlants.isEmpty
          ? Center(child: Text("no suitable plants"))
          : ListView.builder(
              itemCount: filteredPlants.length,
              itemBuilder: (context, index) {
                final plant = filteredPlants[index];
                return Card(
                  margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: ListTile(
                    leading: Icon(Icons.local_florist, color: Colors.green),
                    title: Text(
                      plant['name'],
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text("press to view tips"),
                    trailing: Icon(Icons.info_outline),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: Text(plant['name']),
                          content: Text(plant['careTips']),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: Text("close"),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                );
              },
            ),
    );
  }
}

//////services.dart//////

class WeatherService {
  static Future<String> fetchClimateFromAPI() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever ||
        permission == LocationPermission.denied) {
      throw Exception('Location permission denied');
    }

    final Position position = await Geolocator.getCurrentPosition(
      // ignore: deprecated_member_use
      desiredAccuracy: LocationAccuracy.high,
    );

    final apiKey = '5a8d983315230763dbb22fe4f87621e9';
    final url =
        'https://api.openweathermap.org/data/2.5/weather?lat=${position.latitude}&lon=${position.longitude}&appid=$apiKey&units=metric';

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final double temp = data['main']['temp'];

      if (temp >= 30) {
        return 'hot';
      } else if (temp >= 20) {
        return 'mild';
      } else {
        return 'cold';
      }
    } else {
      throw Exception('Failed to fetch weather data');
    }
  }
}


//////////////Climate Selecter Page////////////

class ClimateSelectorPage extends StatelessWidget {
  const ClimateSelectorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Choose type of climate")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            buildClimateButton(context, "Hot", "hot"),
            const SizedBox(height: 20),
            buildClimateButton(context, "Mild", "mild"),
            const SizedBox(height: 20),
            buildClimateButton(context, "Cold", "cold"),
            const SizedBox(height: 40),
            ElevatedButton.icon(
              icon: const Icon(Icons.cloud),
              label: const Text(
                "Detect Climate Automatically",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              onPressed: () async {
                try {
                  final climate = await WeatherService.fetchClimateFromAPI();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PlantSuggestionPage(climate: climate),
                    ),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Failed to detect climate: $e")),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 117, 193, 120),
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildClimateButton(
    BuildContext context,
    String label,
    String climateValue,
  ) {
    return ElevatedButton.icon(
      icon: const Icon(Icons.thermostat),
      label: Text(
        label,
        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
      ),
      onPressed: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PlantSuggestionPage(climate: climateValue),
          ),
        );
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color.fromARGB(255, 117, 193, 120),
        minimumSize: const Size(double.infinity, 60),
      ),
    );
  }
}