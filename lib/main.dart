import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
    runApp(const BookMeApp());
  } catch (e) {
    runApp(
      MaterialApp(
        home: Scaffold(
          backgroundColor: dark,
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                'Firebase error:\n$e',
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
const green = Color(0xFF20C878);
const dark = Color(0xFF101310);
const panel = Color(0xFF1A211C);

class BookMeApp extends StatelessWidget {
  const BookMeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BOOK ME',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: green,
          brightness: Brightness.dark,
          surface: panel,
        ),
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF202720),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int tab = 0;
  String selectedRide = 'Comfort';
  String city = 'Lagos';
  final pickup = TextEditingController();
  final destination = TextEditingController();
  final name = TextEditingController();
  final phone = TextEditingController();
  final vehicle = TextEditingController();
  final plate = TextEditingController();
  bool bookingSent = false;
  bool driverSent = false;
  double registrationFee = 5000;
  double commission = 10;

  @override
  void dispose() {
    pickup.dispose();
    destination.dispose();
    name.dispose();
    phone.dispose();
    vehicle.dispose();
    plate.dispose();
    super.dispose();
  }

  String get fare {
    switch (selectedRide) {
      case 'Mini':
        return '₦2,500 – ₦4,000';
      case 'XL':
        return '₦6,500 – ₦9,000';
      default:
        return '₦4,000 – ₦6,500';
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      passengerPage(),
      driverPage(),
      adminPage(),
    ];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: dark,
        titleSpacing: 20,
        title: RichText(
          text: const TextSpan(
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900),
            children: [
              TextSpan(text: 'BOOK ', style: TextStyle(color: Colors.white)),
              TextSpan(text: 'ME', style: TextStyle(color: green)),
            ],
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Text(city.toUpperCase(),
                  style: const TextStyle(color: green, fontSize: 11,
                      fontWeight: FontWeight.bold)),
            ),
          )
        ],
      ),
      body: SafeArea(child: pages[tab]),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color(0xFF171D18),
        indicatorColor: green.withOpacity(.18),
        selectedIndex: tab,
        onDestinationSelected: (value) => setState(() => tab = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.local_taxi_outlined),
              selectedIcon: Icon(Icons.local_taxi, color: green), label: 'Ride'),
          NavigationDestination(icon: Icon(Icons.drive_eta_outlined),
              selectedIcon: Icon(Icons.drive_eta, color: green), label: 'Driver'),
          NavigationDestination(icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard, color: green), label: 'Admin'),
        ],
      ),
    );
  }

  Widget passengerPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text('Where are you going?',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text('Book a ride around your city.',
            style: TextStyle(color: Colors.white60)),
        const SizedBox(height: 20),
        _field('Pickup location', pickup, Icons.my_location),
        const SizedBox(height: 12),
        _field('Destination', destination, Icons.location_on_outlined),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: city,
          decoration: const InputDecoration(
            labelText: 'Operating city',
            prefixIcon: Icon(Icons.location_city),
          ),
          items: ['Lagos', 'Abuja', 'Port Harcourt', 'Ibadan', 'Kano', 'Enugu']
              .map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
          onChanged: (v) => setState(() => city = v ?? city),
        ),
        const SizedBox(height: 24),
        const Text('Choose your ride',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        ...[
          ('Mini', 'Affordable everyday rides', Icons.directions_car),
          ('Comfort', 'Extra comfort for your journey', Icons.airline_seat_recline_extra),
          ('XL', 'More room for groups and luggage', Icons.airport_shuttle),
        ].map((item) => _rideOption(item.$1, item.$2, item.$3)),
        const SizedBox(height: 14),
        Card(
          color: panel,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('ESTIMATED FARE',
                  style: TextStyle(color: Colors.white60, fontSize: 11)),
              const SizedBox(height: 5),
              Text(fare, style: const TextStyle(color: green,
                  fontSize: 25, fontWeight: FontWeight.bold)),
              const Text('Illustrative estimate only; not a live quote.',
                  style: TextStyle(color: Colors.white54, fontSize: 11)),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: () {
            if (pickup.text.trim().isEmpty || destination.text.trim().isEmpty) {
              _message('Enter both pickup and destination.');
              return;
            }
            setState(() => bookingSent = true);
            _message('Demo booking created. No driver has been contacted.');
          },
          icon: const Icon(Icons.local_taxi),
          label: const Text('Request a ride'),
          style: _buttonStyle(),
        ),
        if (bookingSent)
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text('Your demo request is saved on this screen only.',
                style: TextStyle(color: green)),
          ),
        const SizedBox(height: 24),
        const Text('BOOK ME • YOUR RIDE. YOUR TIME.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white38, fontSize: 11)),
      ],
    );
  }

  Widget _rideOption(String title, String subtitle, IconData icon) {
    final active = selectedRide == title;
    return Card(
      color: active ? const Color(0xFF203B2B) : panel,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: active ? green : Colors.white10),
      ),
      child: ListTile(
        onTap: () => setState(() => selectedRide = title),
        leading: Icon(icon, color: green, size: 30),
        title: Text('BOOK ME $title',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle,
            style: const TextStyle(color: Colors.white60, fontSize: 12)),
        trailing: Icon(active ? Icons.check_circle : Icons.circle_outlined,
            color: active ? green : Colors.white38),
      ),
    );
  }

  Widget driverPage() {
    if (driverSent) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.check_circle, color: green, size: 58),
            const SizedBox(height: 14),
            const Text('Application received',
                style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Demo status: Pending review. No payment was collected.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60)),
            const SizedBox(height: 18),
            OutlinedButton(
              onPressed: () => setState(() => driverSent = false),
              child: const Text('Back to driver form'),
            ),
          ]),
        ),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text('Become a driver',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text('Register your vehicle and apply to join BOOK ME.',
            style: TextStyle(color: Colors.white60)),
        const SizedBox(height: 20),
        _field('Full name', name, Icons.person_outline),
        const SizedBox(height: 12),
        _field('Phone number', phone, Icons.phone_outlined,
            keyboard: TextInputType.phone),
        const SizedBox(height: 12),
        _field('Vehicle model and year', vehicle, Icons.directions_car_outlined),
        const SizedBox(height: 12),
        _field('Vehicle plate number', plate, Icons.confirmation_number_outlined),
        const SizedBox(height: 18),
        Card(
          color: panel,
          child: ListTile(
            leading: const Icon(Icons.payments_outlined, color: green),
            title: const Text('Proposed registration fee'),
            subtitle: Text('₦${registrationFee.toStringAsFixed(0)} • Not payable in this demo'),
          ),
        ),
        const SizedBox(height: 12),
        const Text('Document uploads and identity checks will be added with the secure backend.',
            style: TextStyle(color: Colors.white54, fontSize: 12)),
        const SizedBox(height: 16),
        FilledButton(
          style: _buttonStyle(),
          onPressed: () {
            if ([name, phone, vehicle, plate].any((c) => c.text.trim().isEmpty)) {
              _message('Please complete all fields.');
              return;
            }
            setState(() => driverSent = true);
          },
          child: const Text('Submit driver application'),
        ),
      ],
    );
  }

  Widget adminPage() {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text('Admin dashboard',
            style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text('Demo controls for the BOOK ME platform.',
            style: TextStyle(color: Colors.white60)),
        const SizedBox(height: 18),
        Row(children: [
          Expanded(child: _statCard('Drivers', '0', Icons.people_outline)),
          const SizedBox(width: 10),
          Expanded(child: _statCard('Ride requests', '0', Icons.local_taxi)),
        ]),
        const SizedBox(height: 18),
        Card(
          color: panel,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Driver registration fee',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Text('₦${registrationFee.toStringAsFixed(0)}',
                  style: const TextStyle(color: green, fontSize: 24,
                      fontWeight: FontWeight.bold)),
              Slider(
                value: registrationFee,
                min: 0,
                max: 30000,
                divisions: 30,
                activeColor: green,
                label: '₦${registrationFee.toStringAsFixed(0)}',
                onChanged: (v) => setState(() => registrationFee = v),
              ),
              const Text('Demo setting only. No real fee is charged.',
                  style: TextStyle(color: Colors.white54, fontSize: 11)),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          color: panel,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('Ride commission',
                  style: TextStyle(fontWeight: FontWeight.bold)),
              Text('${commission.toStringAsFixed(0)}%',
                  style: const TextStyle(color: green, fontSize: 24,
                      fontWeight: FontWeight.bold)),
              Slider(
                value: commission,
                min: 0,
                max: 30,
                divisions: 30,
                activeColor: green,
                label: '${commission.toStringAsFixed(0)}%',
                onChanged: (v) => setState(() => commission = v),
              ),
              const Text('Adjustable demo setting; no real earnings are calculated.',
                  style: TextStyle(color: Colors.white54, fontSize: 11)),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        const Card(
          color: panel,
          child: ListTile(
            leading: Icon(Icons.verified_user_outlined, color: green),
            title: Text('Driver verification queue'),
            subtitle: Text('No live applications. Connect the backend to review submitted documents.'),
          ),
        ),
        const Card(
          color: panel,
          child: ListTile(
            leading: Icon(Icons.settings_outlined, color: green),
            title: Text('Platform settings'),
            subtitle: Text('Payment gateway, service areas, support and safety settings are future integrations.'),
          ),
        ),
      ],
    );
  }

  Widget _statCard(String label, String value, IconData icon) {
    return Card(
      color: panel,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Icon(icon, color: green),
          const SizedBox(height: 12),
          Text(value, style: const TextStyle(fontSize: 25,
              fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: Colors.white60)),
        ]),
      ),
    );
  }

  Widget _field(String label, TextEditingController controller, IconData icon,
      {TextInputType keyboard = TextInputType.text}) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: green),
      ),
    );
  }

  ButtonStyle _buttonStyle() => FilledButton.styleFrom(
        backgroundColor: green,
        foregroundColor: dark,
        minimumSize: const Size.fromHeight(52),
        textStyle: const TextStyle(fontWeight: FontWeight.bold),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      );

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
