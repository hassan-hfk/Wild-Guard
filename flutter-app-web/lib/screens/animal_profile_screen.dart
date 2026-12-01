import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AnimalProfileScreen extends StatelessWidget {
  const AnimalProfileScreen({super.key});

  final Map<String, Map<String, String>> _animalDetails = const {
    'Leopard': {
      'category': 'Mammal',
      'threat': 'High',
      'behavior': 'Nocturnal and elusive',
      'range': '2-3 km roaming range',
      'precautions':
          '• Do not travel alone in leopard territory after dusk.\n• Make noise while hiking to avoid surprise encounters.\n• Keep children and pets close.\n• Avoid walking through dense bushes alone.',
    },
    'Himalayan_Black_Bear': {
      'category': 'Mammal',
      'threat': 'Moderate',
      'behavior': 'Nocturnal, defensive if startled',
      'range': '5 km',
      'precautions':
          '• Avoid surprising the bear, especially near food sources.\n• Do not run; slowly back away.\n• Store food properly.\n• Use bear spray if necessary.',
    },
    'Wolf': {
      'category': 'Mammal',
      'threat': 'Moderate',
      'behavior': 'Nocturnal, pack hunter',
      'range': 'Several kilometers',
      'precautions':
          '• Do not approach wolves, even if they appear calm.\n• Make noise and appear large.\n• Secure livestock and food sources.\n• Avoid dense forest paths alone at night.',
    },
    'Wild_Boar': {
      'category': 'Mammal',
      'threat': 'High if provoked',
      'behavior': 'Aggressive when startled',
      'range': 'Several hundred meters',
      'precautions':
          '• Stay alert in dense vegetation. Don\'t corner a boar.\n• Avoid provoking or feeding.\n• Climb to higher ground or retreat slowly if encountered.',
    },
    'Jackal': {
      'category': 'Mammal',
      'threat': 'Low',
      'behavior': 'Nocturnal scavenger',
      'range': 'Up to 2 km',
      'precautions':
          '• Do not feed jackals. Secure garbage. Keep a safe distance.\n• Avoid walking pets alone at night.',
    },
    'Red_Fox': {
      'category': 'Mammal',
      'threat': 'Low',
      'behavior': 'Solitary and nocturnal',
      'range': '1-2 km',
      'precautions':
          '• Do not attempt to touch or feed. Secure poultry and food.\n• Make noise to scare it off.',
    },
    'Porcupine': {
      'category': 'Rodent',
      'threat': 'Low',
      'behavior': 'Defensive',
      'range': 'Short-distance wanderer',
      'precautions':
          '• Do not approach them. Avoid pets encountering them.\n• Watch your path when walking in dense areas.',
    },
    'Jungle_Cat': {
      'category': 'Mammal',
      'threat': 'Low',
      'behavior': 'Nocturnal and shy',
      'range': 'Several hundred meters',
      'precautions':
          '• Avoid provoking them. Keep livestock protected.\n• Do not corner it if spotted.',
    },
    'Rhesus_Monkey': {
      'category': 'Primate',
      'threat': 'Low to moderate',
      'behavior': 'Diurnal and curious',
      'range': 'Urban and forest overlap',
      'precautions':
          '• Do not feed monkeys. Secure food and belongings.\n• Avoid eye contact.\n• Stay calm during encounters.',
    },
    'Snake': {
      'category': 'Reptile',
      'threat': 'High (some species)',
      'behavior': 'Shy but defensive',
      'range': 'Varies by species',
      'precautions':
          '• Wear boots and avoid tall grass. Do not attempt to touch.\n• Back away slowly.\n• Seek medical attention if bitten.',
    },
    'Cat': {
      'category': 'Domestic Mammal',
      'threat': 'None',
      'behavior': 'Friendly or aloof',
      'range': 'Household area',
      'precautions':
          '• Handle gently. Provide food and shelter. Vaccinate if stray.',
    },
    'Dog': {
      'category': 'Domestic Mammal',
      'threat': 'None to moderate',
      'behavior': 'Loyal and alert',
      'range': 'Residential zones',
      'precautions':
          '• Avoid unknown aggressive dogs. Don\'t provoke them.\n• Provide food if stray.\n• Seek help if dog is injured.',
    },
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF9A5525),
      appBar: AppBar(
        backgroundColor: const Color(0xFF9A5525),
        title: const Text("Animal Profiles"),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('detections').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final uniqueAnimals = <String>{};
          for (var doc in snapshot.data!.docs) {
            final name = doc['animal'].toString().trim();
            uniqueAnimals.add(name);
          }

          final profiles = uniqueAnimals
              .where((name) => _animalDetails.containsKey(name))
              .toList();

          return ListView.builder(
            itemCount: profiles.length,
            itemBuilder: (context, index) {
              final animal = profiles[index];
              final details = _animalDetails[animal]!;

              return Card(
                margin: const EdgeInsets.all(12),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15)),
                elevation: 6,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          width: double.infinity,
                          height: 180,
                          color: Colors.grey[200],
                          child: Image.asset(
                            'assets/images/${animal.toLowerCase().replaceAll(" ", "_")}.jpeg',
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) => Center(
                              child: Icon(Icons.image_not_supported,
                                  size: 40, color: Colors.grey[600]),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text("Name: $animal",
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text("Category: ${details['category']}"),
                      Text("Threat: ${details['threat']}"),
                      Text("Behavior: ${details['behavior']}"),
                      Text("Range: ${details['range']}"),
                      const SizedBox(height: 8),
                      ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 140),
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF9A5525),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          padding: const EdgeInsets.all(8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Precautions:",
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white),
                              ),
                              const SizedBox(height: 4),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: details['precautions']!
                                    .split('\n')
                                    .map((p) => Padding(
                                          padding: const EdgeInsets.only(
                                              left: 4, top: 2),
                                          child: Text(
                                            p,
                                            style: const TextStyle(
                                                fontSize: 14,
                                                color: Colors.white),
                                          ),
                                        ))
                                    .toList(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
