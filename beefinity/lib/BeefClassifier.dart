// import 'package:flutter/material.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:http/http.dart' as http;
// import 'dart:io';
// import 'dart:convert';

// class BeefClassifier extends StatefulWidget {
//   @override
//   _BeefClassifierState createState() => _BeefClassifierState();
// }

// class _BeefClassifierState extends State<BeefClassifier> {
//   File? _image;
//   String _result = "";
//   bool _loading = false;

//   final String apiUrl =
//       "http://192.168.18.186:5000/predict"; // Ganti IP sesuai server

//   Future<void> pickImage(ImageSource source) async {
//     final picker = ImagePicker();
//     final pickedFile = await picker.pickImage(source: source);
//     if (pickedFile != null) {
//       setState(() {
//         _image = File(pickedFile.path);
//         _result = "";
//       });
//     }
//   }

//   Future<void> uploadImage() async {
//     if (_image == null) return;
//     setState(() {
//       _loading = true;
//     });

//     try {
//       var request = http.MultipartRequest('POST', Uri.parse(apiUrl));
//       request.files
//           .add(await http.MultipartFile.fromPath('file', _image!.path));
//       var response = await request.send();

//       if (response.statusCode == 200) {
//         var respStr = await response.stream.bytesToString();
//         var data = json.decode(respStr);

//         setState(() {
//           if (data.containsKey('kelas')) {
//             _result = "${data['kelas']} ";
//           } else if (data.containsKey('error')) {
//             _result = "Error: ${data['error']}";
//           } else {
//             _result = "Tidak ada hasil prediksi!";
//           }
//         });
//       } else {
//         setState(() {
//           _result = "Gagal melakukan prediksi! (${response.statusCode})";
//         });
//       }

//     } catch (e) {
//       setState(() {
//         _result = "Terjadi kesalahan: $e";
//       });
//     }

//     setState(() {
//       _loading = false;
//     });
//   }

//   Color getResultColor(String result) {
//     switch (result.toLowerCase()) {
//       case "prime":
//         return Colors.green;
//       case "choice":
//         return Colors.orange;
//       case "select":
//         return Colors.red;
//       default:
//         return Colors.grey;
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text("Klasifikasi Kualitas Daging"),
//         centerTitle: true,
//         backgroundColor: Colors.red,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             // Preview Gambar
//             _image != null
//                 ? ClipRRect(
//                     borderRadius: BorderRadius.circular(12),
//                     child: Image.file(_image!, height: 250, fit: BoxFit.cover),
//                   )
//                 : Container(
//                     height: 250,
//                     decoration: BoxDecoration(
//                       color: Colors.grey[300],
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child:
//                         Icon(Icons.image, size: 100, color: Colors.grey[600]),
//                   ),
//             const SizedBox(height: 20),

//             // Tombol Pilih Gambar
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//               children: [
//                 ElevatedButton.icon(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.red,
//                     padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//                   ),
//                   onPressed: () => pickImage(ImageSource.gallery),
//                   icon: Icon(Icons.photo),
//                   label: Text("Galeri"),
//                 ),
//                 ElevatedButton.icon(
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: Colors.red,
//                     padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//                   ),
//                   onPressed: () => pickImage(ImageSource.camera),
//                   icon: Icon(Icons.camera_alt),
//                   label: Text("Kamera"),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 20),

//             // Tombol Prediksi
//             ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.red[800],
//                 padding: EdgeInsets.symmetric(horizontal: 40, vertical: 14),
//               ),
//               onPressed: uploadImage,
//               child: _loading
//                   ? CircularProgressIndicator(color: Colors.white)
//                   : Text("Klasifikasikan", style: TextStyle(fontSize: 18)),
//             ),
//             const SizedBox(height: 30),

//             // Hasil Prediksi
//             if (_result.isNotEmpty)
//               Card(
//                 color: getResultColor(_result).withOpacity(0.2),
//                 shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12)),
//                 child: Padding(
//                   padding: const EdgeInsets.all(16.0),
//                   child: Text(
//                     "Hasil: $_result",
//                     style: TextStyle(
//                       fontSize: 22,
//                       fontWeight: FontWeight.bold,
//                       color: getResultColor(_result),
//                     ),
//                   ),
//                 ),
//               ),
//           ],
//         ),
//       ),
//     );
//   }
// }
