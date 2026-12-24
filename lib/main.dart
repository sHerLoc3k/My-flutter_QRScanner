import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:image/image.dart' as img;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart' as mobscan;
import 'package:zxing2/qrcode.dart';

//Initialize the camera module.
ImagePicker _picker = ImagePicker();

//Initialize qr code scanner

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: _MyHomePageState.theme,
      builder: (context, currentMode, _) {
        return MaterialApp(
          title: 'Flutter Demo',
          theme: ThemeData.light(useMaterial3: true),
          darkTheme: ThemeData.dark(useMaterial3: true),
          themeMode: currentMode,
          home: MyHomePage(title: "Flutter QR code"),
        );
      },
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  // This widget is the home page of your application. It is stateful, meaning
  // that it has a State object (defined below) that contains fields that affect
  // how it looks.

  // This class is the configuration for the state. It holds the values (in this
  // case the title) provided by the parent (in this case the App widget) and
  // used by the build method of the State. Fields in a Widget subclass are
  // always marked "final".

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  //initalize variables
  bool _clicked = false;
  bool hasfile = false;
  String _resultstr = "nothiung";
  late TextEditingController _textfieldctrl = TextEditingController();
  mobscan.MobileScannerController _scanner = mobscan.MobileScannerController(
    detectionSpeed: mobscan.DetectionSpeed.noDuplicates,
  );
  Uint8List? _imgbytes;
  Uint8List? _Cimgbytes;

  static final ValueNotifier<ThemeMode> theme = ValueNotifier(ThemeMode.light);

  //Used to scan qr code

  Future<void> MobileFileScanQR() async {
    //String used to store value.
    String? result_to_string = "NOTHIUNG";
    //Load the file via Camera.
    XFile? android_img_file = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1024,
      imageQuality: 85,
    );
    //Exit if nothings scans.
    if (android_img_file == null) return;
    //COnvert the image to bytes to be used on Image.memory().
    _Cimgbytes = await android_img_file!.readAsBytes();
    //Use mobile_scanner to analyze the photo.

    try {
      mobscan.BarcodeCapture? scanner_result = await _scanner.analyzeImage(
        android_img_file.path,
        formats: const [mobscan.BarcodeFormat.qrCode],
      );
      result_to_string = scanner_result?.barcodes.firstOrNull?.rawValue;
      setState(() {
        _imgbytes = _Cimgbytes;
        _textfieldctrl.text = result_to_string.toString();
      });
      hasfile = true;
    } catch (e) {
      result_to_string = "Scan error!";
      hasfile = false;
      setState(() {
        _textfieldctrl.text = result_to_string.toString();
      });
    }

    //Store the result and convert it to string

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(result_to_string.toString())));
  }

  Future<void> FileScanQR() async {
    //Load the image file by importing
    XFile? img_file = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      imageQuality: 85,
    );

    // we will import and decode the image so it can be analyze
    //The method that will be used here is, first we turn the importend picture
    //into bytes, and then converted those bytes into readable png format.

    try {
      //Convert the loaded image into bytes.
      Uint8List? bytes = await img_file!.readAsBytes();

      _imgbytes = bytes;
      //Decode the bytes into image.
      img.Image? decodedimg = img.decodeImage(bytes);

      //Convert the decoded image back into Readable image.
      LuminanceSource final_image = RGBLuminanceSource(
        decodedimg!.width,
        decodedimg.height,
        decodedimg
            .convert(numChannels: 4)
            .getBytes(order: img.ChannelOrder.argb)
            .buffer
            .asInt32List(),
      );

      //Get the image bitmap
      BinaryBitmap img_bitmap = BinaryBitmap(HybridBinarizer(final_image));
      Result result = QRCodeReader().decode(img_bitmap);

      //Get pure image and display it on a widget.

      //Apply the information to the Text widget.
      _resultstr = result.text;

      setState(() {
        _imgbytes = bytes;
        _textfieldctrl.text = _resultstr;
        hasfile = true;
      });
    } catch (_) {
      setState(() {
        _textfieldctrl.text = "ERROR! Invalid file!";
        hasfile = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    // This method is rerun every time setState is called, for instance as done
    // by the _incrementCounter method above.
    //
    // The Flutter framework has been optimized to make rerunning build methods
    // fast, so that you can just rebuild anything that needs updating rather
    // than having to individually change instances of widgets.
    return Scaffold(
      appBar: AppBar(
        // TRY THIS: Try changing the color here to a specific color (to
        // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
        // change color while the other colors stay the same.
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        // Here we take the value from the MyHomePage object that was created by
        // the App.build method, and use it to set our appbar title.
        title: Text(widget.title),
      ),
      drawer: Drawer(
        elevation: 5.2,
        child: ListView(
          children: [
            ListTile(
              title: ElevatedButton(
                child: Text("Settings"),
                onPressed: () {
                  setState(() {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) {
                          return SettingsPage();
                        },
                      ),
                    );
                  });
                },
              ),
            ),
            ListTile(
              title: ElevatedButton(
                child: Text("Exit here"),
                onPressed: () {
                  setState(() {
                    theme.value = ThemeMode.dark;
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text("Dark mode on")));
                  });
                },
              ),
            ),
          ],
        ),
      ),
      body: Center(
        child: Column(
          spacing: 50.5,
          mainAxisAlignment: .center,
          children: [
            SizedBox(
              width: 250,
              height: 250,
              child: hasfile == true
                  ? Image.memory(_imgbytes!, fit: BoxFit.fill, scale: 50.5)
                  : Icon(Icons.image_not_supported),
            ),

            TextField(controller: _textfieldctrl, readOnly: true),
            ListTile(
              title: Text("Scan QR Code"),
              leading: Icon(Icons.camera),
              subtitle: ElevatedButton(
                onPressed: () {
                  setState(() {
                    MobileFileScanQR();
                  });
                },
                child: Icon(Icons.qr_code_outlined),
              ),
              trailing: Text("Scan the image via Camera"),
            ),
            ListTile(
              title: Text("Import Image"),
              leading: Icon(Icons.image),
              subtitle: ElevatedButton(
                onPressed: () {
                  setState(() {
                    FileScanQR();
                  });
                },
                child: Icon(Icons.image_search),
              ),
              trailing: Text("Import image to scan."),
            ),
          ],
        ),
      ),
    );
  }
}

//Sample

class Qrcodescan extends StatefulWidget {
  const Qrcodescan({super.key});

  @override
  State<Qrcodescan> createState() => _QrcodescanState();
}

//state

class _QrcodescanState extends State<Qrcodescan> {
  @override
  Widget build(BuildContext context) {
    return Text("hi");
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingspageState();
}

class _SettingspageState extends State<SettingsPage> {
  int? current_state = 1;
  bool? state = _MyHomePageState.theme.value == ThemeMode.dark ? true : false;
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: _MyHomePageState.theme,
      builder: (context, mode, _) {
        return Scaffold(
          floatingActionButton: FloatingActionButton(
            onPressed: () {
              setState(() {
                Navigator.of(context).pop();
              });
            },
            child: Text("Click here"),
          ),
          body: SafeArea(
            child: Column(
              children: [
                ListTile(
                  leading: Checkbox(
                    value: state,
                    onChanged: (current_state) {
                      setState(() {
                        if (state == true) {
                          state = false;
                          _MyHomePageState.theme.value = ThemeMode.light;
                        } else if (state == false) {
                          state = true;
                          _MyHomePageState.theme.value = ThemeMode.dark;
                        }
                      });
                    },
                  ),
                  title: Text("Dark mode"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

void main() {
  runApp(const MyApp());
}
