import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'User App',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const LoginScreen(),
    );
  }
}

// ================= LOGIN SCREEN =================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final String baseUrl = 'http://10.0.2.2:3000/users';

  String loginMessage = ''; // Biến hiển thị thông báo

  Future<void> login() async {
    final username = usernameController.text;
    final password = passwordController.text;

    setState(() {
      loginMessage = 'Đang login...\nUsername: $username\nPassword: $password';
    });

    try {
      final res = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'username': username, 'password': password}),
      );
        if (res.statusCode == 200) {
          final user = jsonDecode(res.body);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => UserScreen(loggedInUser: user)),
          );

      // if (res.statusCode == 200) {
      //   final user = jsonDecode(res.body);
      //   Navigator.pushReplacement(
      //     context,
      //     MaterialPageRoute(builder: (_) => UserScreen(loggedInUser: user)),
      //   );
      } else {
        final error = jsonDecode(res.body)['error'] ?? 'Sai username hoặc password';
        setState(() {
          loginMessage = error;
        });
      }
    } catch (e) {
      setState(() {
        loginMessage = 'Lỗi kết nối: $e';
      });
    }
  }
@override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          SizedBox.expand(
  child: Image.network(
    'https://i.pinimg.com/736x/25/28/b8/2528b89932286c93465b9b80e0322294.jpg', 
    fit: BoxFit.cover,
  ),
),
          Container(
            color: Colors.black.withOpacity(0.3),
          ),
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Card(
                    color: Colors.white.withOpacity(0.8), 
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 8,
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Đăng nhập',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                             // color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: usernameController,
                          decoration: const InputDecoration(labelText: 'Username'),
                        ),
                        TextField(
                          controller: passwordController,
                          decoration: const InputDecoration(labelText: 'Password'),
                          obscureText: true,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: login,
                          child: const Text('Đăng nhập'),
                        ),
                        const SizedBox(height: 10),
                        TextButton(
                          child: const Text('Chưa có tài khoản? Đăng ký'),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const RegisterScreen()),
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        // Text(
                        //   loginMessage,
                        //   style: const TextStyle(
                        //     color: Colors.red,
                        //     fontWeight: FontWeight.bold,
                        //   ),
                        //   textAlign: TextAlign.center,
                        // ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text('Đăng nhập')),
//       body: Padding(
        
//         padding: const EdgeInsets.all(12),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             TextField(controller: usernameController, decoration: const InputDecoration(labelText: 'Username')),
//             TextField(controller: passwordController, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
//             const SizedBox(height: 20),
//             ElevatedButton(onPressed: login, child: const Text('Đăng nhập')),
//             const SizedBox(height: 20),
//             TextButton(
//               child: const Text('Chưa có tài khoản? Đăng ký'),
//               onPressed: () {
//                 Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen()));
//               },
//             ),
//             const SizedBox(height: 20),
//             Text(
//               loginMessage,
//               style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }


// ================= REGISTER SCREEN =================
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});
  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  XFile? imageFile;
  final picker = ImagePicker();
  final String baseUrl = 'http://10.0.2.2:3000/users';

  Future<void> pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => imageFile = picked);
  }

  Future<void> register() async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse(baseUrl));
      request.fields['username'] = usernameController.text;
      request.fields['email'] = emailController.text;
      request.fields['password'] = passwordController.text;
      if (imageFile != null) {
        request.files.add(await http.MultipartFile.fromPath('image', imageFile!.path));
      }

      var res = await request.send();
      if (res.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đăng ký thành công')),
        );
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Đăng ký thất bại')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Lỗi kết nối: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      body: Stack(
        children: [
          // Background image
          SizedBox.expand(
            child: Image.network(
              'https://i.pinimg.com/736x/25/28/b8/2528b89932286c93465b9b80e0322294.jpg',
              fit: BoxFit.cover,
            ),
          ),
          // Overlay màu đen mờ để chữ dễ nhìn
          Container(
            color: Colors.black.withOpacity(0.5),
          ),
          // Form chính
          Center(
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Đăng ký',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 20),
                      TextField(
                        controller: usernameController,
                        decoration: const InputDecoration(labelText: 'Username'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: emailController,
                        decoration: const InputDecoration(labelText: 'Email'),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: passwordController,
                        decoration: const InputDecoration(labelText: 'Password'),
                        obscureText: true,
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          ElevatedButton(onPressed: pickImage, child: const Text('Chọn ảnh')),
                          const SizedBox(width: 10),
                          Expanded(
                            child: imageFile != null ? Text(imageFile!.name) : const Text('Chưa chọn ảnh'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: register,
                          child: const Text('Đăng ký'),
                          
                        ),
                        
                      ),
                      const SizedBox(height: 10),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context); // Trở về LoginScreen
                        },
                        child: const Text(
                          'Đã có tài khoản? Đăng nhập',
                          style: TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

//
// ================= USER SCREEN =================
class UserScreen extends StatefulWidget {
  final Map loggedInUser;
  const UserScreen({super.key, required this.loggedInUser});
  @override
  State<UserScreen> createState() => _UserScreenState();
}

class _UserScreenState extends State<UserScreen> {
  final String baseUrl = 'http://10.0.2.2:3000/users';
  List users = [];
  XFile? imageFile;
  final picker = ImagePicker();

  final TextEditingController usernameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  String? editingUserId; // Biến lưu user đang edit

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }
  // lấy danh sách user
  Future<void> fetchUsers() async {
    try {
      final res = await http.get(Uri.parse(baseUrl));
      if (res.statusCode == 200) {
        setState(() => users = jsonDecode(res.body));
      }
    } catch (e) {
      print('Lỗi fetchUsers: $e');
    }
  }
// thêm user
  Future<void> addUser() async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse(baseUrl));
      request.fields['username'] = usernameController.text;
      request.fields['email'] = emailController.text;
      request.fields['password'] = passwordController.text;
      if (imageFile != null) {
        request.files.add(await http.MultipartFile.fromPath('image', imageFile!.path));
      }

      var res = await request.send();
      if (res.statusCode == 201) {
        resetForm();
        fetchUsers();
      }
    } catch (e) {
      print('Lỗi addUser: $e');
    }
  }
// cập nhật user
  Future<void> updateUser(String id) async {
    try {
      var request = http.MultipartRequest('PUT', Uri.parse('$baseUrl/$id'));
      request.fields['username'] = usernameController.text;
      request.fields['email'] = emailController.text;
      request.fields['password'] = passwordController.text;
      if (imageFile != null) {
        request.files.add(await http.MultipartFile.fromPath('image', imageFile!.path));
      }

      var res = await request.send();
      if (res.statusCode == 200) {
        resetForm();
        fetchUsers();
      } else {
        print('Update thất bại với status: ${res.statusCode}');
      }
    } catch (e) {
      print('Lỗi updateUser: $e');
    }
  }
// xóa user
  Future<void> deleteUser(String id) async {
    try {
      final res = await http.delete(Uri.parse('$baseUrl/$id'));
      if (res.statusCode == 200) fetchUsers();
    } catch (e) {
      print('Lỗi deleteUser: $e');
    }
  }
  // chọn ảnh
  Future<void> pickImage() async {
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => imageFile = picked);
  }

  void startEditing(Map user) {
    setState(() {
      editingUserId = user['_id'];
      usernameController.text = user['username'];
      emailController.text = user['email'];
      passwordController.text = user['password'];
      imageFile = null; // Xóa ảnh tạm, nếu muốn có thể tải ảnh hiện tại
    });
  }

  void resetForm() {
    setState(() {
      editingUserId = null;
      usernameController.clear();
      emailController.clear();
      passwordController.clear();
      imageFile = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context); // Trở về màn hình trước
          },),
            title: Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundImage: widget.loggedInUser['image'] != null
                      ? NetworkImage('http://10.0.2.2:3000/uploads/${widget.loggedInUser['image']}')
                      : null,
                  child: widget.loggedInUser['image'] == null
                      ? const Icon(Icons.person, size: 40)
                      : null,
                ),
                const SizedBox(width: 10), // khoảng cách giữa avatar và text
                Text(
                    '${widget.loggedInUser['username']}',
                    style: const TextStyle(
                      fontSize: 15, 
                      fontWeight: FontWeight.w400,
                      color: Color.fromARGB(255, 29, 28, 28), 
                    ),
                  ),
              ],
            ),
        // actions: [
        //   Padding(
        //     padding: const EdgeInsets.only(right: 12),
        //     child: CircleAvatar(
        //       radius: 18,
        //       backgroundImage: widget.loggedInUser['image'] != null
        //           ? NetworkImage('http://10.0.2.2:3000/uploads/${widget.loggedInUser['image']}')
        //           : null,
        //       child: widget.loggedInUser['image'] == null
        //           ? const Icon(Icons.person, size: 20)
        //           : null,
        //     ),
        //   ),
        // ],
        //  title: Text('Xin chào ${widget.loggedInUser['username']}'),
      ),
      
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(controller: usernameController, decoration: const InputDecoration(labelText: 'Username')),
            TextField(controller: emailController, decoration: const InputDecoration(labelText: 'Email')),
            TextField(controller: passwordController, decoration: const InputDecoration(labelText: 'Password'), obscureText: true),
            Row(
              children: [
                ElevatedButton(onPressed: pickImage, child: const Text('Chọn ảnh')),
                const SizedBox(width: 10),
                imageFile != null ? Text(imageFile!.name) : const Text('Chưa chọn ảnh')
              ],
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                if (editingUserId != null) {
                  updateUser(editingUserId!);
                } else {
                  addUser();
                }
              },
              child: Text(editingUserId != null ? 'Cập nhật User' : 'Thêm User'),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: ListView.builder(
                itemCount: users.length,
                itemBuilder: (context, index) {
                  final user = users[index];
                  return Card(
                    child: ListTile(
                      leading: user['image'] != null
                          ? Image.network('http://10.0.2.2:3000/uploads/${user['image']}', width: 50, height: 50, fit: BoxFit.cover)
                          : const Icon(Icons.person),
                      title: Text(user['username']),
                      subtitle: Text(user['email']),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // TextButton(
                          //     onPressed: () => startEditing(user),
                          //     child: const Text(
                          //       'Sửa',
                          //       style: TextStyle(color: Colors.blue),
                          //     ),
                          //   ),
                          //   TextButton(
                          //     onPressed: () => deleteUser(user['_id']),
                          //     child: const Text(
                          //       'Xóa',
                          //       style: TextStyle(color: Colors.red),
                          //     ),
                          //   ),
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => startEditing(user),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => deleteUser(user['_id']),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
