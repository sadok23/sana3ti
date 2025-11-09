import 'package:flutter/material.dart';
// ...existing code... (flutter_animate import removed as it's unused in this file)
import 'package:sana3ti/bottom_nav_bar.dart'; // Import the BottomNavBar
import 'package:sana3ti/theme.dart';
import 'package:sana3ti/demande.dart';
import 'package:sana3ti/demande_details.dart';
import 'package:sana3ti/missions.dart';
import 'package:sana3ti/portefeuille.dart';
import 'package:sana3ti/profil.dart';
import 'package:sana3ti/posts/posts_screen.dart';
import 'package:provider/provider.dart';
import 'package:sana3ti/providers/auth_provider.dart';
import 'package:sana3ti/providers/demande_provider.dart'; // Import the DemandeProvider
import 'package:sana3ti/models/demande.dart'; // Import the Demande model
import 'package:audioplayers/audioplayers.dart'; // Import for audio playback
import 'package:sana3ti/main.dart'; // Import main.dart to access initNotifications
import 'package:sana3ti/services/api_service.dart'; // Import ApiService

class AcceuilPage extends StatefulWidget {
  const AcceuilPage({super.key});

  @override
  State<AcceuilPage> createState() => _AcceuilPageState();
}

class _AcceuilPageState extends State<AcceuilPage> {
  int _currentIndex = 0;
  late PageController _pageController;
  // WebSocket and related state variables have been removed to rely solely on FCM.

  final List<Widget> _pages = [
    const DemandePage(),
    const MissionsPage(),
    const PortefeuillePage(),
    PostsScreen(),
    const ProfilPage(),
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _currentIndex);
    _callUpdateExpiredDemandes(); // Call the new function
  }

  Future<void> _callUpdateExpiredDemandes() async {
    final apiService = ApiService();
    try {
      final response = await apiService.updateExpiredDemandes();
      if (response.statusCode == 200) {
        print('Successfully updated expired demandes in Django (Sana3ti).');
      } else {
        print('Failed to update expired demandes (Sana3ti): ${response.statusCode}');
      }
    } catch (e) {
      print('Error calling updateExpiredDemandes (Sana3ti): $e');
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final authProvider = Provider.of<AuthProvider>(context);
    final demandeProvider = Provider.of<DemandeProvider>(
      context,
      listen: false,
    );

    // Fetch initial demands if not already loaded
    if (demandeProvider.demandes.isEmpty &&
        !demandeProvider.isLoading &&
        authProvider.isAuthenticated) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        demandeProvider.fetchInitialDemands(authProvider.accessToken);
      });
    }

    // Initialize NotificationService if authenticated.
    // This is the single point of entry for notification setup.
    if (authProvider.isAuthenticated) {
      initNotifications(context);
    }
  }

  // The _connectWebSocket and _showSnackBar methods have been removed as they are no longer needed.

  @override
  void dispose() {
    _pageController.dispose();
    // WebSocket and AudioPlayer resources are removed as they are no longer used.
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
      _pageController.jumpToPage(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final demandeProvider = Provider.of<DemandeProvider>(context);
    final List<Demande> demands = demandeProvider.demandes
        .where((demande) => demande.statut == 'enAttente' && !demande.hasCurrentOuvrierCommande)
        .toList();

    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        children: [
          // The original content of AcceuilPage
          Container(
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Demandes',
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineMedium
                                      ?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.location_on,
                                      color: Colors.white70,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      'Rayon: 5 km',
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleSmall
                                          ?.copyWith(color: Colors.white70),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                // The in-app notification badge has been removed.
                                // FCM notifications will appear as standard system notifications.
                                const Icon(
                                  Icons.notifications_none,
                                  color: Colors.white,
                                  size: 24,
                                ),
                                const SizedBox(width: 8),
                                Switch(
                                  value:
                                      true, // This should be a state variable
                                  onChanged: (value) {},
                                  activeColor: AppTheme.accentColor,
                                ),
                                Text(
                                  'En ligne',
                                  style: Theme.of(context).textTheme.bodyMedium
                                      ?.copyWith(color: Colors.white),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildInfoCard(
                              context,
                              demandeProvider.isLoading
                                  ? '...'
                                  : '${demands.length}', // Display current number of demands from provider
                              'Nouvelles',
                              AppTheme.primaryColor,
                            ),
                            _buildInfoCard(
                              context,
                              '3',
                              'En cours',
                              AppTheme.warningColor,
                            ),
                            _buildInfoCard(
                              context,
                              '1,240',
                              'DH aujourd\'hui',
                              AppTheme.successColor,
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.cardColor.withOpacity(0.95),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    value:
                                        '5 km', // This should be a state variable
                                    icon: const Icon(
                                      Icons.arrow_drop_down,
                                      color: AppTheme.textSecondary,
                                    ),
                                    style: Theme.of(context).textTheme.bodyLarge
                                        ?.copyWith(color: AppTheme.textPrimary),
                                    onChanged: (String? newValue) {
                                      // Handle dropdown change
                                    },
                                    items:
                                        <String>[
                                          '5 km',
                                          '10 km',
                                          '20 km',
                                          '50 km',
                                        ].map<DropdownMenuItem<String>>((
                                          String value,
                                        ) {
                                          return DropdownMenuItem<String>(
                                            value: value,
                                            child: Text(value),
                                          );
                                        }).toList(),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Container(
                              decoration: BoxDecoration(
                                color: AppTheme.cardColor.withOpacity(0.95),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: IconButton(
                                icon: const Icon(
                                  Icons.filter_list,
                                  color: AppTheme.textPrimary,
                                ),
                                onPressed: () {
                                  // Handle filter button press
                                },
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 30),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate((context, index) {
                      return _buildDemandCard(context, demands[index]);
                    }, childCount: demands.length),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.check_circle,
                              color: const Color.fromARGB(255, 72, 224, 42),
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Mise à jour en temps réel',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton(
                          onPressed: () {
                            showTestNotification();
                          },
                          child: const Text('Show Test Notification'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const MissionsPage(),
          const PortefeuillePage(),
          PostsScreen(),
          const ProfilPage(),
        ],
      ),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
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
        width:
            MediaQuery.of(context).size.width / 3 -
            32, // Adjust width based on screen size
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

  Widget _buildDemandCard(BuildContext context, Demande demand) {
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
                    _buildTag(demand.categorie, AppTheme.primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      '${(DateTime.now().difference(demand.dateHeure).inMinutes)} min', // Calculate time difference
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                _buildPriceAndDistance(
                  context,
                  '${demand.prix} DT',
                  '${_formatDate(demand.dateHeure)}', // Display date de demande
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              demand.description,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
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
                Text(
                  demand.adresse,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(width: 16),
                Icon(Icons.work, size: 16, color: AppTheme.textSecondary),
                const SizedBox(width: 4),
                Text(
                  '${demand.commandeCount}', // Display the number of commands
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
                  child: OutlinedButton(
                    onPressed: () {
                      // Navigate to DemandeDetailsPage, passing the demand object
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DemandeDetailsPage(demande: demand),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppTheme.primaryColor,
                      side: BorderSide(color: AppTheme.primaryColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                    child: const Text('Voir détails'),
                  ),
                ),
              ],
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

  Widget _buildPriceAndDistance(
    BuildContext context,
    String price,
    String dateDeDemande,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          price,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppTheme.successColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          dateDeDemande,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppTheme.textSecondary),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }
}
