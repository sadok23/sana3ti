import 'package:flutter/material.dart';
import 'package:sana3ti/models/demande.dart';
import 'package:sana3ti/demande_details.dart';
import 'package:sana3ti/services/api_service.dart';
import 'package:sana3ti/providers/auth_provider.dart';
import 'package:provider/provider.dart';
import 'dart:convert';

class DemandePage extends StatefulWidget {
  const DemandePage({super.key});

  @override
  State<DemandePage> createState() => _DemandePageState();
}

class _DemandePageState extends State<DemandePage> {
  late Future<List<Demande>> _demandes;

  @override
  void initState() {
    super.initState();
    _demandes = _fetchDemandes();
  }

  Future<List<Demande>> _fetchDemandes() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final accessToken = authProvider.accessToken;
    final ouvrier = authProvider.ouvrier;

    if (accessToken == null || ouvrier == null) {
      throw Exception('User not authenticated');
    }

    final apiService = ApiService(context: context); // Pass context to ApiService
    final response = await apiService.get(
      '/api/demandes/?categorie=${ouvrier.categorie}',
      token: accessToken,
    );

    if (response.statusCode == 200) {
      final List<dynamic> demandesJson = json.decode(response.body);
      return demandesJson.map((json) => Demande.fromJson(json)).toList();
    } else {
      throw Exception('Failed to load demandes');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Demandes'),
      ),
      body: FutureBuilder<List<Demande>>(
        future: _demandes,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No demandes found.'));
          } else {
            return ListView.builder(
              itemCount: snapshot.data!.length,
              itemBuilder: (context, index) {
                final demande = snapshot.data![index];
                return Card(
                  margin: const EdgeInsets.all(8.0),
                  child: ListTile(
                    title: Text(demande.categorie),
                    subtitle: Text(demande.description),
                    trailing: Text('${demande.prix} DH'),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DemandeDetailsPage(demande: demande),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          }
        },
      ),
    );
  }
}
