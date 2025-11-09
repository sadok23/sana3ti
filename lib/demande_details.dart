import 'package:flutter/material.dart';
import 'package:sana3ti/theme.dart'; // Import AppTheme from sana3ti
import 'package:sana3ti/models/demande.dart'; // Import Demande model
import 'package:intl/intl.dart'; // For date formatting
import 'package:flutter/material.dart';
import 'package:sana3ti/theme.dart'; // Import AppTheme from sana3ti
import 'package:sana3ti/models/demande.dart'; // Import Demande model
import 'package:intl/intl.dart'; // For date formatting
import 'package:intl/date_symbol_data_local.dart'; // For locale data initialization
import 'package:provider/provider.dart'; // For AuthProvider
import 'package:sana3ti/providers/auth_provider.dart'; // For AuthProvider
import 'package:sana3ti/services/api_service.dart'; // For ApiService

class DemandeDetailsPage extends StatefulWidget {
  final Demande demande;

  const DemandeDetailsPage({super.key, required this.demande});

  @override
  State<DemandeDetailsPage> createState() => _DemandeDetailsPageState();
}

class _DemandeDetailsPageState extends State<DemandeDetailsPage> {
  late TextEditingController _counterOfferPriceController;
  late TextEditingController _messageController;
  late ApiService _apiService; // Declare ApiService

  @override
  void initState() {
    super.initState();
    initializeDateFormatting('fr_FR', null);
    _counterOfferPriceController = TextEditingController(text: widget.demande.prix.toStringAsFixed(0));
    _messageController = TextEditingController();
    _apiService = ApiService(context: context); // Initialize ApiService
  }

  @override
  void dispose() {
    _counterOfferPriceController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _repondreDemande(String reponse, {double? prixNegocie}) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final apiService = ApiService(context: context);
    final accessToken = authProvider.accessToken;
    final ouvrier = authProvider.ouvrier;

    if (accessToken == null || ouvrier == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vous devez être connecté pour répondre à une demande.')),
      );
      return;
    }

    try {
      final Map<String, dynamic> data = {
        'demande_id': widget.demande.id,
        'reponse': reponse,
      };

      if (reponse == 'enNegociation') {
        data['prix_negocie'] = prixNegocie;
      }

      final response = await apiService.post(
        '/api/ouvriers/${ouvrier.id}/repondre_demande/',
        data,
        token: accessToken,
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Réponse envoyée: $reponse')),
        );
        Navigator.pop(context); // Go back to the previous page (e.g., DemandePage)
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur lors de l\'envoi de la réponse: ${response.body}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Une erreur est survenue: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final demande = widget.demande;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails de la demande'),
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.gradientStart,
              AppTheme.gradientEnd,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            Text(
              'Détails de la demande',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 10),
            _buildInfoCard(
              context,
              'Client',
              Row(
                children: [
                  CircleAvatar(
                    radius: 25,
                    backgroundImage: demande.client.user.photo != null
                        ? NetworkImage(demande.client.user.photo!)
                        : const AssetImage('assets/images/testimonial-1.jpg') as ImageProvider,
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${demande.client.user.prenom} ${demande.client.user.nom}',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.star, color: AppTheme.accentColor, size: 16),
                          const SizedBox(width: 4),
                          Text(
                            '${demande.client.rating ?? 'N/A'} (${demande.client.reviewCount ?? 0})',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            if (demande.photos.isNotEmpty)
              _buildInfoCard(
                context,
                'Photo de la demande',
                ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: Image.network(
                    demande.photos.first.image,
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: 200, // Adjust height as needed
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 200,
                      color: Colors.grey[300],
                      child: const Center(
                        child: Icon(Icons.broken_image, color: Colors.grey, size: 50),
                      ),
                    ),
                  ),
                ),
              ),
            if (demande.photos.isNotEmpty) const SizedBox(height: 16),
            _buildInfoCard(
              context,
              'Description',
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    demande.description,
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  _buildDetailRow(Icons.location_on, demande.adresse),
                  _buildDetailRow(Icons.access_time, DateFormat('EEEE dd MMMM yyyy à HH:mm', 'fr_FR').format(demande.dateHeure)),
                  _buildDetailRow(Icons.attach_money, '${demande.prix.toStringAsFixed(0)} DH - ${demande.modePaiement}'),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoCard(
              context,
              'Tarification',
              Column(
                children: [
                  _buildPricingRow('Prix proposé:', '${demande.prix.toStringAsFixed(0)} DH'),
                  _buildPricingRow('Commission (10%):', '-${(demande.prix * 0.1).toStringAsFixed(0)} DH'),
                  const Divider(color: Colors.white24),
                  _buildPricingRow('Vous recevez:', '${(demande.prix * 0.9).toStringAsFixed(0)} DH', isTotal: true),
                ],
              ),
            ),
            const SizedBox(height: 16),
            _buildInfoCard(
              context,
              'Faire une contre-offre',
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Votre prix (DH)', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 5),
                  _buildTextField(controller: _counterOfferPriceController, hintText: demande.prix.toStringAsFixed(0)),
                  const SizedBox(height: 10),
                  Text('Message (optionnel)', style: TextStyle(color: Colors.white70)),
                  const SizedBox(height: 5),
                  _buildTextField(controller: _messageController, hintText: 'Expliquez votre offre...', maxLines: 3),
                ],
              ),
            ),
            const SizedBox(height: 20),
            LayoutBuilder(builder: (context, constraints) {
              return Column(
                children: [
                  SizedBox(
                    width: constraints.maxWidth,
                    child: ElevatedButton(
                      onPressed: () => _repondreDemande('acceptee'),
                      child: FittedBox(
                        child: Text('Accepter au prix proposé (${demande.prix.toStringAsFixed(0)} DH)'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: constraints.maxWidth,
                    child: ElevatedButton(
                      onPressed: () {
                        final double? prix = double.tryParse(_counterOfferPriceController.text);
                        if (prix != null) {
                          _repondreDemande(
                            'enNegociation',
                            prixNegocie: prix,
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Veuillez entrer un prix valide pour la contre-offre.')),
                          );
                        }
                      },
                      child: const FittedBox(
                        child: Text('Envoyer une contre-offre'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: constraints.maxWidth,
                    child: OutlinedButton(
                      onPressed: () => _repondreDemande('refusee'),
                      child: const FittedBox(child: Text('Passer')),
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, String title, Widget content) {
    return Card(
      color: Colors.white.withOpacity(0.15),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 8),
            content,
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.white70),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: TextStyle(color: Colors.white70),
          ),
        ),
      ],
    );
  }

  Widget _buildPricingRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            color: Colors.white,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: isTotal ? AppTheme.accentColor : Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildTextField({TextEditingController? controller, required String hintText, int maxLines = 1}) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      style: TextStyle(color: Colors.white),
      keyboardType: TextInputType.numberWithOptions(decimal: true), // For price input
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.white.withOpacity(0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
