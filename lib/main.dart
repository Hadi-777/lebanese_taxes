import 'package:flutter/material.dart';

void main() {
  runApp(const TrafficFineApp());
}

class TrafficFineApp extends StatelessWidget {
  const TrafficFineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const PlateLoginPage(),
    );
  }
}

class PlateLoginPage extends StatefulWidget {
  const PlateLoginPage({super.key});

  @override
  State<PlateLoginPage> createState() => _PlateLoginPageState();
}

class _PlateLoginPageState extends State<PlateLoginPage>
    with SingleTickerProviderStateMixin {
  final TextEditingController plateController = TextEditingController();
  bool isLoggedIn = false;
  String? plateNumber;

  final Map<String, Map<String, int>> violationRules = {
    "A": {"Speeding": 1500000, "No Seatbelt": 600000},
    "B": {"Using Mobile While Driving": 2000000, "Wrong Parking": 750000},
    "C": {"Red Light Violation": 3000000, "Expired Driving License": 1000000},
    "D": {"Wrong Way Driving": 5000000, "Illegal U-Turn": 1500000},
  };

  Map<String, int>? detectedFines;

  @override
  void dispose() {
    plateController.dispose();
    super.dispose();
  }

  void login() {
    String input = plateController.text.trim().toUpperCase();
    if (input.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter a plate number")),
      );
      return;
    }

    String firstLetter = input[0];

    if (!violationRules.containsKey(firstLetter)) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(
                "No fines available for plates starting with '$firstLetter'")),
      );
      return;
    }

    setState(() {
      plateNumber = input;
      detectedFines = violationRules[firstLetter];
      isLoggedIn = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(

        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/background.jpg"),
            fit: BoxFit.cover,
          ),
        ),

        child: Padding(
          padding: const EdgeInsets.all(20),
          child: isLoggedIn ? _loggedInView() : _loginView(),
        ),
      ),
    );
  }


  Widget _loginView() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [

        Hero(
          tag: "appLogo",
          child: Image.asset(
            "assets/logo.png",
            height: 180, // bigger than before
          ),
        ),

        const SizedBox(height: 80),

        const Text(
          "Enter Car Plate Number",
          style: TextStyle(
              fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
        ),

        const SizedBox(height: 25),

        TextField(
          controller: plateController,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            filled: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
            labelText: "Plate Number",
            fillColor: Colors.white.withOpacity(0.95),
          ),
        ),

        const SizedBox(height: 25),


        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          child: SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orangeAccent,
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
              ),
              onPressed: login,
              child: const Text(
                "Check Fines",
                style: TextStyle(fontSize: 20, color: Colors.white),
              ),
            ),
          ),
        ),
      ],
    );
  }


  Widget _loggedInView() {
    final v = detectedFines!;
    int total = v.values.reduce((a, b) => a + b);

    return Column(
      children: [
        const SizedBox(height: 30),


        Hero(
          tag: "appLogo",
          child: Image.asset(
            "assets/logo.png",
            height: 150,
          ),
        ),

        const SizedBox(height: 80),

        Text(
          "Your Plate Number: $plateNumber",
          style: const TextStyle(
              fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white),
        ),

        const SizedBox(height: 15),

        const Text(
          "Detected Violations",
          style: TextStyle(
              fontSize: 28, fontWeight: FontWeight.bold, color: Colors.yellow),
        ),

        const SizedBox(height: 20),

        Expanded(
          child: ListView.builder(
            itemCount: v.length,
            itemBuilder: (context, index) {
              final key = v.keys.elementAt(index);
              final value = v[key];

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Card(
                  color: Colors.white.withOpacity(0.9),
                  elevation: 5,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                  child: ListTile(
                    leading: CircleAvatar(
                      radius: 25,
                      backgroundColor: Colors.red.withOpacity(0.1),
                      child: Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.red,
                        size: 30,
                      ),
                    ),
                    title: Text(
                      key,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                    trailing: Text(
                      "$value L.L",
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              );
            },
          ),
        ),


        Card(
          color: Colors.orange.withOpacity(0.85),
          elevation: 6,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: ListTile(
              leading: const Icon(Icons.summarize,
                  color: Colors.white, size: 35),
              title: const Text(
                "Total Fine",
                style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
              trailing: Text(
                "$total L.L",
                style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.white),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}
