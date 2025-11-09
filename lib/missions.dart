import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:sana3ti/providers/auth_provider.dart';
import 'package:sana3ti/services/api_service.dart';
import 'package:sana3ti/models/commande.dart';
import 'package:sana3ti/theme.dart';
import 'package:url_launcher/url_launcher.dart';

class MissionsPage extends StatefulWidget {
  const MissionsPage({super.key});

  @override
  State<MissionsPage> createState() => _MissionsPageState();
}

class _MissionsPageState extends State<MissionsPage> {
  List<Commande> _missions = [];
  bool _isLoadingMissions = true;
  String? _errorMessage;

  int _confirmedCount = 0;
  int _enRouteCount = 0;
  int _enCoursCount = 0;

  @override
  void initState() {
    super.initState();
    _fetchMissions();
  }

  Future<void> _fetchMissions() async {
    print('[_MissionsPageState] _fetchMissions started.');
    setState(() {
      _isLoadingMissions = true;
      _errorMessage = null;
    });

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final apiService = ApiService(context: context);

    if (!authProvider.isAuthenticated || authProvider.ouvrier == null) {
      print(
        '[_MissionsPageState] Ouvrier not authenticated or ouvrier object is null.',
      );
      setState(() {
        _errorMessage = 'Ouvrier not authenticated.';
        _isLoadingMissions = false;
      });
      return;
    }
    print(
      '[_MissionsPageState] Authenticated ouvrier ID: ${authProvider.ouvrier!.id}',
    );

    try {
      final response = await apiService.getOuvrierMissions(
        int.parse(authProvider.ouvrier!.id),
        authProvider.accessToken!,
      );

      print(
        '[_MissionsPageState] API Response Status Code: ${response.statusCode}',
      );
      print('[_MissionsPageState] API Response Body: ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        final missions = data.map((json) => Commande.fromJson(json)).toList();

        setState(() {
          _missions = missions
              .where(
                (cmd) =>
                    cmd.demande.statut == 'confirmee' ||
                    cmd.demande.statut == 'enRoute' ||
                    cmd.demande.statut == 'enCours',
              )
              .toList();
          _confirmedCount = _missions
              .where((cmd) => cmd.demande.statut == 'confirmee')
              .length;
          _enRouteCount = _missions
              .where((cmd) => cmd.demande.statut == 'enRoute')
              .length;
          _enCoursCount = _missions
              .where((cmd) => cmd.demande.statut == 'enCours')
              .length;
          _isLoadingMissions = false;
          print(
            '[_MissionsPageState] Fetched ${_missions.length} active missions.',
          );
        });
      } else {
        setState(() {
          _errorMessage =
              'Failed to load missions: ${response.statusCode} ${response.body}';
          _isLoadingMissions = false;
          print('[_MissionsPageState] Error loading missions: $_errorMessage');
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error fetching missions: $e';
        _isLoadingMissions = false;
        print('[_MissionsPageState] Exception fetching missions: $e');
      });
    }
  }

  Future<void> _updateDemandeStatus(Commande commande, String newStatus) async {
    print(
      '[_MissionsPageState] _updateDemandeStatus called for Demande ID: ${commande.demande.id}, new status: $newStatus',
    );
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final apiService = ApiService(context: context);

    if (!authProvider.isAuthenticated || authProvider.ouvrier == null) {
      print(
        '[_MissionsPageState] _updateDemandeStatus: Ouvrier not authenticated.',
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ouvrier not authenticated.')),
      );
      return;
    }

    try {
      final response = await apiService.updateDemandeStatus(
        int.parse(authProvider.ouvrier!.id),
        commande.demande.id,
        newStatus,
        authProvider.accessToken!,
      );

      print(
        '[_MissionsPageState] Update Demande Status API Response Status Code: ${response.statusCode}',
      );
      print(
        '[_MissionsPageState] Update Demande Status API Response Body: ${response.body}',
      );

      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Demande status updated to $newStatus')),
        );
        _fetchMissions(); // Refresh missions after update
        print(
          '[_MissionsPageState] Demande status updated successfully. Refreshing missions.',
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to update status: ${response.body}')),
        );
        print('[_MissionsPageState] Failed to update status: ${response.body}');
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error updating status: $e')));
      print('[_MissionsPageState] Exception updating status: $e');
    }
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    print(
      '[_MissionsPageState] Attempting to make phone call to: $phoneNumber',
    );
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    bool canLaunch = await canLaunchUrl(launchUri);
    print('[_MissionsPageState] canLaunchUrl result: $canLaunch');

    if (canLaunch) {
      await launchUrl(launchUri);
      print('[_MissionsPageState] Launched phone call to $phoneNumber');
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not launch $phoneNumber')));
      print('[_MissionsPageState] Failed to launch phone call to $phoneNumber');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.gradientStart,
              AppTheme.gradientMid,
              AppTheme.gradientEnd,
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: const [0.0, 0.5, 1.0],
          ),
        ),
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              title: Text(
                'Interface Prestataire',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(color: Colors.white),
              ),
              centerTitle: true,
              floating: true,
              pinned: true,
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Mes Missions',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_missions.length} missions actives',
                      style: Theme.of(
                        context,
                      ).textTheme.titleSmall?.copyWith(color: Colors.white70),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildInfoCard(
                          context,
                          _confirmedCount.toString(),
                          'Confirmées',
                          AppTheme.primaryColor,
                        ),
                        _buildInfoCard(
                          context,
                          _enRouteCount.toString(),
                          'En route',
                          AppTheme.warningColor,
                        ),
                        _buildInfoCard(
                          context,
                          _enCoursCount.toString(),
                          'En cours',
                          AppTheme.successColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
            _isLoadingMissions
                ? const SliverFillRemaining(
                    child: Center(child: CircularProgressIndicator()),
                  )
                : _errorMessage != null
                ? SliverFillRemaining(
                    child: Center(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  )
                : _missions.isEmpty
                ? const SliverFillRemaining(
                    child: Center(
                      child: Text(
                        'No active missions found.',
                        style: TextStyle(color: Colors.white70),
                      ),
                    ),
                  )
                : SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    sliver: SliverList(
                      delegate: SliverChildBuilderDelegate((context, index) {
                        final commande = _missions[index];
                        return _buildMissionCard(context, commande);
                      }, childCount: _missions.length),
                    ),
                  ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const SizedBox(height: 20),
                    _buildEmergencySupportCard(context),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(
    BuildContext context,
    String value,
    String label,
    Color color,
  ) {
    return Card(
      color: AppTheme.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: Container(
        width: MediaQuery.of(context).size.width / 3 - 32,
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        child: Column(
          children: [
            Text(
              value,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: AppTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMissionCard(BuildContext context, Commande commande) {
    final demande = commande.demande;
    final client = demande.client;
    final user = client.user;

    Color statusColor;
    String buttonText;
    Color buttonColor;
    VoidCallback onButtonPressed;
    String confirmationMessage;
    String newStatus;

    switch (demande.statut) {
      case 'confirmee':
        statusColor = AppTheme.primaryColor;
        buttonText = 'Marquer "En route"';
        buttonColor = AppTheme.warningColor;
        newStatus = 'enRoute';
        confirmationMessage = 'Voulez-vous vraiment marquer cette mission "En route" ?';
        break;
      case 'enRoute':
        statusColor = AppTheme.warningColor;
        buttonText = 'Commencer la mission';
        buttonColor = AppTheme.successColor;
        newStatus = 'enCours';
        confirmationMessage = 'Voulez-vous vraiment commencer cette mission ?';
        break;
      case 'enCours':
        statusColor = AppTheme.successColor;
        buttonText = 'Terminer la mission';
        buttonColor = AppTheme.primaryColor;
        newStatus = 'terminee';
        confirmationMessage = 'Voulez-vous vraiment terminer cette mission ?';
        break;
      default:
        statusColor = Colors.grey;
        buttonText = 'Action non disponible';
        buttonColor = Colors.grey;
        newStatus = '';
        confirmationMessage = '';
    }

    onButtonPressed = () {
      if (newStatus.isNotEmpty) {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Confirmation'),
              content: Text(confirmationMessage),
              actions: <Widget>[
                TextButton(
                  child: const Text('Annuler'),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
                TextButton(
                  child: const Text('Confirmer'),
                  onPressed: () {
                    Navigator.of(context).pop();
                    _updateDemandeStatus(commande, newStatus);
                  },
                ),
              ],
            );
          },
        );
      }
    };

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: AppTheme.cardColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    _buildTag(demande.statut, statusColor),
                    const SizedBox(width: 8),
                    Text(
                      '#${demande.id}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Text(
                      '${demande.prix.toStringAsFixed(2)} DH',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: AppTheme.successColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 4),
                    if (demande.statut == 'confirmee')
                      Icon(
                        Icons.check_circle,
                        color: AppTheme.successColor,
                        size: 18,
                      ),
                    if (demande.statut == 'enRoute' ||
                        demande.statut == 'enCours')
                      Icon(
                        Icons.access_time,
                        color: AppTheme.warningColor,
                        size: 18,
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              demande.description,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Client: ${user.nom} ${user.prenom}',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(
                  Icons.location_on,
                  size: 16,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    demande.adresse,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 16),
                Icon(
                  Icons.access_time,
                  size: 16,
                  color: AppTheme.textSecondary,
                ),
                const SizedBox(width: 4),
                Text(
                  '${demande.dateHeure.hour}:${demande.dateHeure.minute.toString().padLeft(2, '0')}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _makePhoneCall(user.tel),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.successColor,
                      side: BorderSide(color: AppTheme.successColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: Icon(Icons.call),
                    label: const Text('Appeler'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      // Handle "Navigation"
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.textSecondary,
                      side: BorderSide(color: AppTheme.textSecondary),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    icon: Icon(Icons.navigation),
                    label: const Text('Navigation'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onButtonPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: buttonColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(buttonText),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildEmergencySupportCard(BuildContext context) {
    return Card(
      color: AppTheme.errorColor.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Support d\'urgence',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: AppTheme.errorColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'En cas de problème pendant une mission',
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  // Handle contact support
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.errorColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text('Contacter le support'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
